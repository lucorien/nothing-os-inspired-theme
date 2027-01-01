"""Local appearance overrides, independent of installed release manifests."""
import os
import json
import shutil
import subprocess as sp
import sys
import tempfile
import hashlib
from pathlib import Path

home = Path.home()
config = Path(os.getenv('XDG_CONFIG_HOME') or home/'.config')
prefs = config/'nothing-inspired'/'appearance.json'
styles = Path(os.getenv('XDG_DATA_HOME') or home/'.local/share')/'plasma/desktoptheme'
limits = {'panel': (42, 0, 75), 'popup': (45, 0, 75), 'dolphin': (36, 0, 65), 'blur': (8, 1, 15)}


def validate(values):
    if not isinstance(values, dict):
        raise ValueError('Invalid appearance profile')
    for key, value in values.items():
        if key not in limits or type(value) is not int or not limits[key][1] <= value <= limits[key][2]:
            raise ValueError(f'Invalid {key} value. Check the allowed range.')
    return values


def read(path=prefs):
    return validate(json.loads(path.read_text())) if path.exists() else {}


def save(values, path=prefs):
    validate(values)
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode='w', dir=path.parent, delete=False) as f:
        json.dump(values, f)
    os.replace(f.name, path)


def style(values):
    pair = [values.get(k, limits[k][0]) for k in ('panel','popup')]
    if pair == [42,45]:
        return 'NothingInspired'
    base = styles/'NothingInspired'
    meta = json.loads((base/'metadata.json').read_text())
    name = 'NothingCustom' + hashlib.sha256(str((meta['KPlugin']['Version'],pair)).encode()).hexdigest()[:12]
    dest = styles/name
    if not dest.exists():
        with tempfile.TemporaryDirectory(dir=styles) as tmp:
            stage = Path(tmp)/name
            shutil.copytree(base, stage)
            meta['KPlugin'].update(Id=name, Name=f'Nothing Glass {pair[0]} / {pair[1]}')
            (stage/'metadata.json').write_text(json.dumps(meta))
            for folder in (stage,stage/'translucent'):
                for file,old,percent in [('widgets/panel-background.svg','0.58',pair[0]),('dialogs/background.svg','0.55',pair[1])]:
                    p = folder/file
                    s = p.read_text()
                    token = f'fill-opacity="{old}"'
                    if token not in s:
                        raise ValueError(f'Unsupported template {file}')
                    p.write_text(s.replace(token, f'fill-opacity="{1-percent/100:.2f}"'))
            stage.rename(dest)
    return name


def check():
    print('Session',os.getenv('XDG_SESSION_TYPE','unknown'))
    for app in ('plasmashell','kwriteconfig6','kreadconfig6','plasma-apply-desktoptheme','kdialog','kcmshell6'):
        print(app, shutil.which(app) or 'missing')
    if shutil.which('plasmashell'):
        sp.run(['plasmashell','--version'],timeout=8)
    print('Qt 6 Kvantum',any(Path('/usr').glob('lib*/qt6/plugins/styles/*kvantum*.so')) or
          any(Path('/usr/lib').glob('*/qt6/plugins/styles/*kvantum*.so')))
    print('Profile',read())


def dialog(*args):
    r = sp.run(['kdialog','--title','Nothing Settings',*args],capture_output=True,text=True)
    if r.returncode:
        raise SystemExit(0)
    return r.stdout.strip()


def main(args):
    if args == ['style']:
        print(style(read()))
        return
    if args == ['check']:
        return check()
    old = read()
    previous = prefs.with_suffix('.previous.json')
    if not args:
        if not shutil.which('kdialog'):
            raise ValueError('KDialog unavailable. Use --settings panel 42, popup 45, dolphin 36 or blur 8.')
        labels = ['Panel transparency %','Plasma popup transparency %','Dolphin transparency %','Blur strength']
        options = [v for k,label in zip(limits,labels) for v in (k,f'{label}   ·   {old.get(k, limits[k][0])}')]
        key = dialog('--menu','Appearance',*options,'dolphin-frame','Thin Dolphin frame (Breeze)','restore-dolphin-frame','Remove Dolphin frame exception','frameless','Hide window borders (keep title bars)','restore-borders','Restore window borders','colors','KDE accent and colors','reset','Use defaults','undo','Previous appearance','check','System check')
        if key == 'colors':
            sp.run(['kcmshell6','kcm_colors'],check=True)
            return
        if key == 'check':
            dialog('--msgbox',sp.check_output([sys.executable,__file__,'check'],text=True))
            return
        args = [key]
        if key in limits:
            default,lo,hi = limits[key]
            args.append(dialog('--inputbox',f'{key} ({lo}–{hi})',str(old.get(key,default))))
    if args in (['dolphin-frame'], ['restore-dolphin-frame']):
        import borders
        return borders.dolphin_frame(args == ['restore-dolphin-frame'])
    if args in (['frameless'], ['restore-borders']):
        import borders
        return borders.apply(args == ['restore-borders'])
    if args == ['reset']:
        new = {}
    elif args == ['undo'] and previous.exists():
        new = read(previous)
    elif len(args)==2 and args[0] in limits:
        new = validate({**old,args[0]:int(args[1])})
    else:
        raise ValueError('Unknown setting or no previous appearance saved')
    sp.run(['bash','install.sh','--dry-run'],check=True,stdout=sp.DEVNULL)
    save(old,previous)
    save(new)
    try:
        sp.run(['bash','install.sh','--glass'],check=True)
    except BaseException:
        save(old)
        raise


if __name__ == '__main__':
    try:
        main(sys.argv[1:])
    except (ValueError,OSError,sp.SubprocessError) as error:
        sys.exit(str(error))
