#!/usr/bin/env python3
"""Apply or undo the per-user Kickoff icon and selected launcher overrides."""
import ast
import game_art
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import stat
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
# Match exact normalized names only. A game or website with a similar name
# should never inherit its launcher's icon.
NAMES = {
    "bazzite-documentation": ["bazzite-documentation"], "bbrew": ["bbrew"],
    "discourse": ["discourse"], "kde-build": ["kde-build"],
    "firefox": ["Firefox", "Mozilla Firefox", "Firefox Web Browser"],
    "steam": ["Steam", "Steam (Native)", "Steam (Runtime)"],
    "lutris": ["Lutris"], "systemsettings": ["System Settings", "Ustawienia systemowe"],
    "io.github.kolunmi.Bazaar": ["Bazaar"], "bazzite-portal": ["Bazzite Portal"],
    "org.kde.konsole": ["Konsole","Konsola","Ptyxis"], "org.kde.dolphin": ["Dolphin"],
    "ignition": ["Ignition"], "8bitdo": ["8bitdo Ultimate Software Online","8bitdo Ultimate Software","8bitdo Ultimate Software V2",
        "8bitdo Ultimate Software 2","8bitdo Ultimate Software V2.0","8bitdo Ultimate Software 1","8bitdo Ultimate Software V2.exe","8bitdo Ultimate Software.exe"],
    "nadare": ["Nadare","Nadare Launcher"], "silver-palace": ["Silver Palace","Silver Palace (Nadare)"],
    "jellyfin": ["Jellyfin","Jellyfin Media Player","Jellyfin Desktop"],
    "discord": ["Discord","Vesktop"], "messenger": ["Messenger","Facebook Messenger","Caprine"],
    "krita": ["Krita"], "code": ["Code - OSS","Visual Studio Code","VSCodium","Code"],
    "youtube-music": ["YouTube Music","YouTube Music Desktop App","Pear Desktop"],
    "transmission": ["Transmission","Transmission Qt"], "org.kde.spectacle": ["Spectacle"],
    "antigravity": ["Antigravity","Google Antigravity","Antigravity IDE","Antigravity 2.0"],
    "audiotube": ["AudioTube"], "appimagelauncher": ["AppImageLauncher"],
}


def key(s):
    return re.sub(r"[^a-z0-9]", "", s.casefold())


FLATHUB = json.loads((Path(__file__).resolve().parents[1]/"share/icons/NothingMono/flathub.json").read_text())
BY_NAME = {key(v): n for n, aliases in NAMES.items() for v in aliases}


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


def entries():
    # Keep XDG precedence and local desktop IDs. No executable is launched.
    bases = [DATA, Path.home()/".local/share/flatpak/exports/share"]
    bases += [Path(i) for i in (os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":") if i.startswith("/")]
    bases.append(Path("/var/lib/flatpak/exports/share"))
    seen = set()
    for base in dict.fromkeys(bases):
        root = base/"applications"
        # Wine often places local launchers under wine/Programs/<app>/.
        files = root.rglob("*.desktop") if base == DATA else root.glob("*.desktop")
        for p in sorted(files):
            name = p.relative_to(root).as_posix()
            desktop_id = name.replace("/", "-")
            if desktop_id in seen:
                continue
            seen.add(desktop_id)
            if not p.is_file() or (p.is_symlink() and base == DATA):
                continue
            yield p, name


def mapping(raw, stem):
    content = raw.decode("utf-8")
    main = re.search(r"(?ms)^\[Desktop Entry\][ \t]*\r?\n(.*?)(?=^\[|\Z)",content)
    if not main:
        return
    block = main[1]
    if not re.search(r"(?m)^Type=Application\s*$",block) or re.search(r"(?mi)^(Hidden|NoDisplay)=true\s*$",block):
        return
    names = re.findall(r"(?m)^Name(?:\[pl\])?=([^\r\n]+)",block)
    names.append(stem)
    target = FLATHUB.get(stem) or next((BY_NAME[key(n)] for n in names if key(n) in BY_NAME),None)
    icon = re.search(r"(?m)^Icon=([^\r\n]*)",block)
    if not icon:
        return
    value = icon[1].strip()
    if re.fullmatch(r'steam_icon_[0-9]+',value):
        return
    if target=="silver-palace" or (not target and re.search(r"(?m)^Categories=(?:[^;\r\n]+;)*Game(?:;|$)",block)):
        art=game_art.render(value,DATA)
        if not art:
            return
        dest=STATE/"games"/(digest(value.encode())+".png")
        atomic(dest,art)
        target="game"
    elif target:
        dest=ICONS/(target+".svg")
        if not dest.is_file():
            raise RuntimeError("Missing "+str(dest))
    else:
        return
    def matches(value):
        alias = ICONS/(value+".svg")
        return value == str(dest) or ("/" not in value and alias.is_file()
                                      and alias.read_bytes() == dest.read_bytes())
    # Only update the main desktop entry. Preserve all actions and Exec lines.
    def replace(icon_line):
        if matches(icon_line[2].strip()):
            return icon_line[0]
        return icon_line[1]+str(dest)
    updated = re.sub(r"(?m)^(Icon(?:\[pl(?:_PL)?\])?=)([^\r\n]*)",replace,block)
    if updated == block:
        return target,None
    return target,(content[:main.start(1)]+updated+content[main.end(1):]).encode("utf-8")


def shortcuts(changes, restore=False):
    items=changes.setdefault("entries",{})
    if restore or items:
        for name, rec in list(items.items()):
            if (Path(name).is_absolute() or ".." in Path(name).parts or
                    not name.endswith(".desktop") or not (APP/name).parent.resolve().is_relative_to(APP.resolve())):
                raise RuntimeError("Invalid backup record")
            dst=APP/name
            if not restore and not rec.get("game") and not (
                    dst.is_file() and not dst.is_symlink() and
                    str(ICONS/"silver-palace.svg").encode() in dst.read_bytes()):
                continue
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
        if restore:
            return
    game_art.steam_icons(DATA,atomic)
    for p, name in entries():
        try:
            raw=p.read_bytes()
            match=mapping(raw,p.stem)
        except (UnicodeError, OSError):
            continue
        if not match:
            continue
        target,new=match
        if new is None:
            print("Theme icon:",name,"->",target)
            continue
        dst=APP/name
        if (name in items or dst.is_symlink() or (dst.exists() and p!=dst) or
                not dst.parent.resolve().is_relative_to(APP.resolve())):
            print("Keeping changed launcher:",name)
            continue
        local=p==dst
        mode=stat.S_IMODE(p.stat().st_mode)&0o777 if local else 0o644
        if local:
            atomic(STATE/"originals"/name,raw)
        items[name]={"game":target=="game","local":local,"mode":mode,"after":digest(new),"before":digest(raw)}
        save(changes)
        atomic(dst,new,mode)
        print("Icon override:",name,"->",target)


def main():
    if os.geteuid()==0 or not DATA.is_absolute() or not STATE.is_absolute():
        raise SystemExit("Use your regular account and absolute XDG paths.")
    if sys.argv[1:] not in (["apply"],["restore"],["start-classic"],["start-dots"]):
        raise SystemExit("Usage: integrate.py apply|restore|start-classic|start-dots")
    restore=sys.argv[1]=="restore"
    start_only=sys.argv[1].startswith("start-")
    icon = DOTS if sys.argv[1]=="start-dots" else CLASSIC
    icon_path = ICONS/(icon+".svg")
    # Use the absolute SVG path for a standalone switch: works with any icon theme.
    menu = str(icon_path) if start_only else icon
    managed = {CLASSIC, DOTS, str(ICONS/(CLASSIC+".svg")), str(ICONS/(DOTS+".svg"))}
    if restore and not REC.exists():
        return
    changes=json.loads(REC.read_text()) if REC.exists() else {}
    if not restore and not icon_path.is_file():
        raise SystemExit("Install Nothing Mono first.")
    warnings=[]
    if not start_only:
        try:
            current=theme_name()
            if not restore:
                if current and current!="NothingMono":
                    changes.setdefault("previous",current)
                save(changes)
                set_theme("NothingMono")
            elif changes.get("previous") and current=="NothingMono":
                set_theme(changes["previous"])
            if restore:
                changes.pop("previous",None)
                save(changes)
        except (RuntimeError, OSError, subprocess.SubprocessError) as err:
            warnings.append(f"{err}. System Settings > Icons > Nothing Mono (or previous set on restore).")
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
    shortcuts(changes,restore)
    if shutil.which("kbuildsycoca6"):
        try:
            run(["kbuildsycoca6","--noincremental"])
        except (RuntimeError, OSError, subprocess.SubprocessError) as err:
            warnings.append(str(err))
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
