"""Local appearance overrides, independent of installed release manifests."""
import os
import json
import shutil
import subprocess as sp
import sys
import tempfile
import hashlib
import re
from pathlib import Path

home = Path.home()
config = Path(os.getenv('XDG_CONFIG_HOME') or home/'.config')
prefs = config/'nothing-inspired'/'appearance.json'
styles = Path(os.getenv('XDG_DATA_HOME') or home/'.local/share')/'plasma/desktoptheme'
limits = {'panel': (42, 0, 75), 'popup': (45, 0, 75), 'dolphin': (24, 0, 65), 'blur': (11, 1, 15)}


limits.update(radius=(24,8,28), spacing=(4,1,10), amoled=(0,0,1), motion=(1,0,1),
              autoHeight=(1,0,1), alerts=(1,0,1), gaming=(1,0,1), fit=(1,0,1), wallpaper=(0,0,1), fade=(10,0,25))
labels = ['Panel transparency %','Popup transparency %','Dolphin transparency %','Blur strength',
          'Corner radius','Task margin','AMOLED','Motion','Adaptive menu height',
          'Load warnings','Pause monitor in fullscreen','Fit panel to content','Wallpaper accent','Dolphin window fade %']


def accent_hex(value):
    if not isinstance(value,str) or not re.fullmatch(r'#[0-9a-fA-F]{6}',value):
        raise ValueError('Use a six-digit accent such as "#D71920".')
    return value.lower()


def validate(values):
    if not isinstance(values, dict):
        raise ValueError('Invalid appearance profile')
    for key, value in values.items():
        if key == 'accent':
            values[key] = accent_hex(value)
            continue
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
    radius, spacing, black = (values.get(k,limits[k][0]) for k in ('radius','spacing','amoled'))
    if black:
        pair = [0,0]
    if pair == [42,45] and (radius,spacing,black) == (24,4,0):
        return 'NothingInspired'
    base = styles/'NothingInspired'
    meta = json.loads((base/'metadata.json').read_text())
    name = 'NothingCustom' + hashlib.sha256(str((meta['KPlugin']['Version'],pair,radius,spacing,black)).encode()).hexdigest()[:12]
    dest = styles/name
    if not dest.exists():
        with tempfile.TemporaryDirectory(dir=styles) as tmp:
            stage = Path(tmp)/name
            shutil.copytree(base, stage)
            meta['KPlugin'].update(Id=name, Name=f'Nothing Glass {pair[0]} / {pair[1]}')
            (stage/'metadata.json').write_text(json.dumps(meta))
            for folder in (stage,stage/'translucent'):
                for file,old,percent in [('widgets/panel-background.svg','0.58',pair[0]),('dialogs/background.svg','0.55',pair[1]),
                                         ('widgets/notification.svg','0.55',pair[1]),('widgets/tooltip.svg','0.74',0 if black else 26),
                                         ('widgets/background.svg','0.56',0 if black else 44)]:
                    p = folder/file
                    s = p.read_text()
                    token = f'fill-opacity="{old}"'
                    if token not in s:
                        raise ValueError(f'Unsupported template {file}')
                    if black:
                        s = s.replace('#08090c','#000000').replace('#09090b','#000000')
                    if radius != 24:
                        # Scale only the nine-slice edge and corner elements, including masks.
                        base_radius = 28 if 'panel-' in file else 18 if 'tooltip' in file else 22
                        scale = min(radius,base_radius) / base_radius
                        def resize(match):
                            edge = match[2]
                            x = scale if 'left' in edge or 'right' in edge else 1
                            y = scale if 'top' in edge or 'bottom' in edge else 1
                            return f'<g id="{match[1]}" transform="scale({x} {y})">'
                        s = re.sub(r'<g id="((?:floating-)?(?:mask-)?(top|bottom|left|right|topleft|topright|bottomleft|bottomright))">',resize,s)
                    p.write_text(s.replace(token, f'fill-opacity="{1-percent/100:.2f}"'))
            tasks = stage/'widgets/tasks.svg'
            tasks.write_text(re.sub(r'width="4"( height="2" id="(?:north-)?[a-z]+-hint-(?:left|right)-margin")',
                                    lambda m: f'width="{spacing}"'+m[1], tasks.read_text()))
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


def write_widgets(values):
    lines = ['[General]','accentHex='+accent_hex(values.get('accent','#328bff'))]
    for key in ('amoled','motion','autoHeight','alerts','gaming','radius','wallpaper'):
        v = values.get(key,limits[key][0])
        lines.append(key+'='+(str(v) if key=='radius' else str(bool(v)).lower()))
    with tempfile.NamedTemporaryFile(mode='w',dir=prefs.parent,delete=False) as f:
        f.write('\n'.join(lines)+'\n')
    os.replace(f.name,prefs.with_name('widgets.ini'))


def refresh():
    service = ['systemctl','--user']
    unit = 'plasma-plasmashell.service'
    if sp.run(service+['is-active','--quiet',unit]).returncode:
        raise ValueError('Plasma user service inactive. Sign out and back in.')
    sp.run(service+['restart',unit],check=True)


def panel_mode(fit):
    from integrate import script
    result = script('var fit = '+json.dumps(bool(fit))+""";
    (function(){
        const list = panels().filter(p => String(p.location).toLowerCase() === 'bottom');
        if (list.length !== 1 || list[0].locked) throw Error('Unlock a single bottom panel.');
        const panel = list[0], w = screenGeometry(panel.screen).width;
        const length = Math.round(Math.min(w-32,1320,Math.max(860,w*0.57)));
        panel.minimumLength = 1;
        panel.maximumLength = fit ? w-32 : length;
        if (!fit) { panel.minimumLength = length; panel.length = length; }
        panel.lengthMode = fit ? 'fit' : 'custom';
        print('Panel width applied');
    })()""")
    if 'Panel width applied' not in result:
        raise ValueError('Check the panel width in Plasma edit mode.')


def placement():
    from integrate import script
    result = script((Path(__file__).with_name('arrange.js')).read_text())
    if 'Cards placed' not in result:
        raise ValueError('Add Monitor and Dot Clock first. '+result)
    print(result)


def preview(runner,old):
    data = [[k,label,old.get(k,d),lo,hi] for (k,(d,lo,hi)),label in zip(limits.items(),labels)]
    source = Path(__file__).with_name('Settings.qml').read_text()
    with tempfile.TemporaryDirectory() as temp:
        path = Path(temp)/'Settings.qml'
        path.write_text(source.replace('/*OPTIONS*/[]',json.dumps(data)).replace('/*ACCENT*/"#328bff"',json.dumps(old.get('accent','#328bff'))))
        result = sp.run([runner,str(path)],capture_output=True,text=True,check=True)
    for line in (result.stdout+'\n'+result.stderr).splitlines():
        if 'NOTHING_PROFILE=' in line:
            return main(['profile',line.split('NOTHING_PROFILE=',1)[1]])


def main(args):
    if args == ['style']:
        print(style(read()))
        return
    if args == ['check']:
        return check()
    old = read()
    previous = prefs.with_suffix('.previous.json')
    if args == ['fit-panel']:
        return panel_mode(read().get('fit',1))
    if args == ['refresh']:
        return refresh()
    if args == ['arrange']:
        return placement()
    if args == ['menu']:
        args = []
    elif not args:
        runner = next((shutil.which(x) for x in ('qml6','/usr/lib64/qt6/bin/qml','/usr/lib/qt6/bin/qml') if shutil.which(x)),None)
        if runner:
            return preview(runner,old)
    if not args:
        if not shutil.which('kdialog'):
            raise ValueError('KDialog unavailable. Use --settings panel 42, popup 45, dolphin 24 or blur 11.')
        options = [v for k,label in zip(limits,labels) for v in (k,f'{label}   ·   {old.get(k, limits[k][0])}')]
        key = dialog('--menu','Appearance','accent','Accent color · '+old.get('accent','#328bff'),*options,'dolphin-frame','Thin Dolphin frame (Breeze)','restore-dolphin-frame','Remove Dolphin frame exception','frameless','Hide window borders (keep title bars)','restore-borders','Restore window borders','colors','KDE accent and colors','reset','Use defaults','undo','Previous appearance','check','System check')
        if key == 'colors':
            sp.run(['kcmshell6','kcm_colors'],check=True)
            return
        if key == 'check':
            dialog('--msgbox',sp.check_output([sys.executable,__file__,'check'],text=True))
            return
        args = [key]
        if key == 'accent':
            args.append(dialog('--getcolor'))
        if key in limits:
            default,lo,hi = limits[key]
            args.append(dialog('--inputbox',f'{key} ({lo}–{hi})',str(old.get(key,default))))
    if args in (['dolphin-frame'], ['restore-dolphin-frame']):
        import borders
        return borders.dolphin_frame(args == ['restore-dolphin-frame'])
    if args in (['frameless'], ['restore-borders']):
        import borders
        return borders.apply(args == ['restore-borders'])
    if args == ['dolphin-glass']:
        new = {**old, 'dolphin':24, 'fade':10, 'blur':11}
    elif len(args)==2 and args[0]=='accent':
        new = {**old,'accent':accent_hex(args[1]),'wallpaper':0}
    elif len(args)==2 and args[0]=='profile':
        new = validate(json.loads(args[1]))
    elif args == ['reset']:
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
        write_widgets(new)
        sp.run(['bash','install.sh','--glass'],check=True)
    except BaseException:
        save(old)
        write_widgets(old)
        raise
    if new.get('fit',1) != old.get('fit',1) or args[0]=='fit':
        panel_mode(new.get('fit',1))
    if new.get('wallpaper',0) != old.get('wallpaper',0):
        sp.run(['kwriteconfig6','--file','kdeglobals','--group','General','--key',
                'accentColorFromWallpaper','--notify','true' if new.get('wallpaper') else 'false'],check=True)
    print('Settings saved. Reload widgets with bash install.sh --settings refresh.')


if __name__ == '__main__':
    try:
        main(sys.argv[1:])
    except (ValueError,OSError,sp.SubprocessError) as error:
        sys.exit(str(error))
