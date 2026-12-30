#!/usr/bin/env python3
"""Configure the launcher button and restore legacy application overrides."""
import ast
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

DATA = Path(os.environ.get("XDG_DATA_HOME") or Path.home()/".local/share")
STATE = Path(os.environ.get("XDG_STATE_HOME") or Path.home()/".local/state") / "nothing-inspired" / "icons"
APP = DATA/"applications"
ICONS = DATA/"icons/NothingMono/scalable/apps"
CLASSIC = "nothing-start-classic"
DOTS = "nothing-menu"
REC = STATE/"changes.json"
def run(argv):
    res = subprocess.run(argv, text=True, capture_output=True, timeout=30)
    if res.returncode:
        raise RuntimeError(f"{Path(argv[0]).name}: {res.stderr.strip()[:180]}")
    return res.stdout.strip()


def find_tool(*names):
    return next((shutil.which(n) for n in names if shutil.which(n)), None)


def atomic(path, content, mode=0o600):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as t:
        t.write(content)
    tmp = Path(t.name)
    try:
        tmp.chmod(mode)
        tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)


def save(changes):
    atomic(REC, (json.dumps(changes, indent=2, ensure_ascii=True)+"\n").encode())


def digest(data):
    return hashlib.sha256(data).hexdigest()


def script(js):
    dest = "org.kde.plasmashell"
    method = "org.kde.PlasmaShell.evaluateScript"
    cli = find_tool("qdbus6", "qdbus-qt6", "/usr/lib64/qt6/bin/qdbus",
                    "/usr/lib/qt6/bin/qdbus","qdbus")
    if cli:
        return run([cli, dest, "/PlasmaShell", method, js])
    if shutil.which("gdbus"):
        out = run(["gdbus", "call", "--session", "--dest", dest, "--object-path",
                   "/PlasmaShell", "--method", method, "--", js])
        return ast.literal_eval(out)[0].strip()
    raise RuntimeError("qdbus6 / gdbus unavailable")


def kickoff(replacements=None):
    # Only existing launchers. Never replace a panel, applet or list of favorites.
    js = """
    (function(){
        var changes=REPLACEMENTS, out={}, list=panels();
        for (var i=0; i<list.length; ++i) {
            var p=list[i], apps=p.widgets();
            if (String(p.location).toLowerCase() !== "bottom" && list.length > 1) continue;
            for(var j=0; j<apps.length; ++j) {
                var a=apps[j];
                if (a.type !== "org.kde.plasma.kickoff" && a.type !== "org.kde.plasma.kicker" && a.type !== "org.nothinginspired.start") continue;
                a.currentConfigGroup=["General"];
                var id=String(p.id)+"/"+String(a.id);
                var before=String(a.readConfig("icon",""));
                if (changes[id] && before === changes[id].from) {
                    a.writeConfig("icon",changes[id].to);
                    if (typeof a.reloadConfig === "function") a.reloadConfig();
                }
                out[id]=String(a.readConfig("icon",""));
            }
        }
        print(JSON.stringify(out));
    })();
    """
    result = json.loads(script(js.replace("REPLACEMENTS", json.dumps(replacements or {},ensure_ascii=True))))
    if not isinstance(result,dict) or not result:
        raise RuntimeError("No matching Kickoff/Kicker panel button")
    return result


def theme_name():
    if shutil.which("kreadconfig6"):
        return run(["kreadconfig6","--file","kdeglobals","--group","Icons","--key","Theme"])
    return None


def set_theme(name):
    if not re.fullmatch(r"[a-zA-Z0-9 ._+-]+", name):
        raise RuntimeError("Select your icon theme manually")
    tool = find_tool("plasma-changeicons","/usr/libexec/plasma-changeicons",
                     "/usr/lib64/libexec/plasma-changeicons","/usr/lib/plasma-changeicons",
                     "/usr/lib/x86_64-linux-gnu/libexec/plasma-changeicons")
    if tool:
        try:
            run([tool,name])
        except RuntimeError as err:
            print(err, file=sys.stderr)
    if not tool or theme_name() != name:
        if not shutil.which("kwriteconfig6"):
            raise RuntimeError("Missing kwriteconfig6")
        run(["kwriteconfig6","--file","kdeglobals","--group","Icons","--key","Theme",name])
    if theme_name() not in (None,name):
        raise RuntimeError("Icon theme selection could not be verified")


def restore_shortcuts(changes):
    items=changes.setdefault("entries",{})
    if items:
        for name, rec in list(items.items()):
            if (Path(name).is_absolute() or ".." in Path(name).parts or
                    not name.endswith(".desktop") or not (APP/name).parent.resolve().is_relative_to(APP.resolve())):
                raise RuntimeError("Invalid backup record")
            dst=APP/name
            if dst.is_symlink() or (dst.exists() and digest(dst.read_bytes()) != rec["after"]):
                print("Keeping edited launcher:",name)
                continue
            if not dst.exists():
                # Do not recreate a launcher the user has since removed.
                del items[name]
                save(changes)
                continue
            if rec["local"]:
                old=(STATE/"originals"/name).read_bytes()
                if digest(old) != rec["before"]:
                    raise RuntimeError("Changed original: "+name)
                atomic(dst,old,rec["mode"])
            else:
                dst.unlink(missing_ok=True)
            del items[name]
            save(changes)


def main():
    if os.geteuid()==0 or not DATA.is_absolute() or not STATE.is_absolute():
        raise SystemExit("Use your regular account and absolute XDG paths.")
    if sys.argv[1:] not in (["migrate"],["apply"],["restore"],["start-classic"],["start-dots"]):
        raise SystemExit("Usage: integrate.py migrate|apply|restore|start-classic|start-dots")
    restore=sys.argv[1]=="restore"
    start_only=sys.argv[1].startswith("start-")
    icon = DOTS if sys.argv[1]=="start-dots" else CLASSIC
    icon_path = ICONS/(icon+".svg")
    # Use the absolute SVG path for a standalone switch: works with any icon theme.
    menu = str(icon_path)
    managed = {CLASSIC, DOTS, str(ICONS/(CLASSIC+".svg")), str(ICONS/(DOTS+".svg"))}
    if restore and not REC.exists():
        return
    changes=json.loads(REC.read_text()) if REC.exists() else {}
    if not restore and not icon_path.is_file():
        raise SystemExit("Install Nothing Mono first.")
    warnings=[]
    if sys.argv[1] == "migrate" or restore:
        if theme_name() == "NothingMono":
            set_theme(changes.get("previous") or "breeze-dark")
        changes.pop("previous", None)
        if changes.get("entries"):
            restore_shortcuts(changes)
            if shutil.which("kbuildsycoca6"):
                run(["kbuildsycoca6","--noincremental"])
        if REC.exists():
            save(changes)
        if changes.get("entries"):
            print("Edited overrides retained. See", REC, file=sys.stderr)
            return 2
        if not restore:
            print("Application colors restored. Use Nothing Start on the taskbar and sign back in.")
            return 0
    try:
        if not restore or changes.get("buttons"):
            before=kickoff()
            saved=changes.setdefault("buttons",{})
            requests={}
            for ident,value in before.items():
                if restore:
                    if value in managed and ident in saved:
                        requests[ident]={"from":value,"to":saved[ident]}
                elif value!=menu:
                    saved.setdefault(ident,value)
                    requests[ident]={"from":value,"to":menu}
            save(changes)
            if requests:
                kickoff(requests)
                after=kickoff()
                if any(after.get(i)!=v["to"] for i,v in requests.items()):
                    raise RuntimeError("Icon was not confirmed by Plasma")
            if restore:
                changes.pop("buttons",None)
                save(changes)
            print("Kickoff / Kicker: OK")
    except (ValueError, SyntaxError, RuntimeError, OSError, subprocess.SubprocessError) as err:
        warnings.append(f"{err}. Set launcher icon manually: "+str(icon_path))
    if start_only:
        for warning in warnings:
            print("WARNING:", warning,file=sys.stderr)
        if not warnings:
            print("Start icon:",icon_path)
        return 2 if warnings else 0
    for warning in warnings:
        print("WARNING:", warning,file=sys.stderr)
    if changes.get("entries") and restore:
        print("Edited overrides retained. See",REC,file=sys.stderr)
        return 2
    if restore and changes.get("buttons"):
        print("Restore the launcher from a running Plasma session.",file=sys.stderr)
        return 2
    print("Sign out of Plasma and back in to reload icons and panel graphics.")
    return 2 if warnings else 0


if __name__=="__main__":
    sys.exit(main())
