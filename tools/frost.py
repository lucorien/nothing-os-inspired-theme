"""Generate a user-local Kvantum theme for Dolphin."""
import configparser
import json
import subprocess
import sys
import os
from pathlib import Path
import re
from lucent import paint
import settings
import tempfile


def selection():
    prefs = settings.read()
    if prefs.get('accent') and not prefs.get('wallpaper'):
        return prefs['accent']
    for section, key in [('General','AccentColor'), ('Colors:Selection','BackgroundNormal')]:
        raw = read(('kdeglobals', section, key)).strip()
        if re.fullmatch(r'#[a-fA-F0-9]{6}', raw):
            rgb = bytes.fromhex(raw[1:])
        elif re.fullmatch(r'\d{1,3}(?:,\s*\d{1,3}){2}(?:,255)?', raw):
            rgb = tuple(map(int, raw.split(',')[:3]))
        else:
            continue
        if max(rgb) > 255:
            continue
        if max(rgb) - min(rgb) < 0.16 * max(1, max(rgb)):
            continue
        return '#%02x%02x%02x' % tuple(rgb)
    return '#328bff'


def ink(accent):
    channels = [v / 255 for v in bytes.fromhex(accent[1:])]
    linear = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055)**2.4 for v in channels]
    return '#000000' if sum(v*w for v,w in zip(linear, (.2126,.7152,.0722))) > .179 else '#ffffff'


def dolphin_fade(opts):
    if opts.get('amoled'):
        return 0
    return min(opts.get('dolphin',24),opts.get('fade',10))


def generate(root, accent, *, dolphin=False):
    opts = settings.read()
    black = bool(opts.get('amoled'))
    name = ('NothingDolphin085-' if dolphin else 'NothingLucent080-') + accent[1:]
    reduction = 0 if black else opts.get('dolphin',24 if dolphin else 36)
    if dolphin:
        # The compositor multiplies client alpha by window alpha.
        fade = dolphin_fade(opts)
        reduction = round(100 * (reduction - fade) / (100 - fade))
    if black:
        name += '-black'
    if reduction != 36:
        name += '-' + str(reduction)
    dest = root / name
    cfg = configparser.ConfigParser(interpolation=None, delimiters=('=',))
    cfg.optionxform = str
    svg = paint(cfg, accent, ink(accent), dolphin=dolphin, black=black)
    cfg['%General']['reduce_window_opacity'] = str(reduction)
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        stage = Path(tmp) / name
        stage.mkdir()
        (stage / (name + '.svg')).write_text(svg)
        with (stage / (name + '.kvconfig')).open('w') as f:
            cfg.write(f, space_around_delimiters=False)
        if dest.exists() or dest.is_symlink():
            if all((dest / p.name).is_file() and (dest / p.name).read_bytes() == p.read_bytes()
                   for p in stage.iterdir()):
                return dest
            raise SystemExit(f'Existing profile differs. Back it up first: {dest}')
        stage.rename(dest)
    return dest



config = Path(os.getenv('XDG_CONFIG_HOME') or Path.home()/'.config')
root = config/'Kvantum'
previous = root/'nothing-lucent-previous.txt'
state = Path(os.getenv('XDG_STATE_HOME') or Path.home()/'.local/state')/'nothing-inspired/frost.json'
missing = '__nothing_absent__'
blur = ('kwinrc', 'Plugins', 'blurEnabled')
style = ('kdeglobals', 'KDE', 'widgetStyle')


def read(key):
    file, group, name = key
    return subprocess.check_output(['kreadconfig6','--file',file,'--group',group,
                                    '--key',name,'--default',missing], text=True).rstrip('\n')


def write(key, value):
    file, group, name = key
    subprocess.run(['kwriteconfig6','--file',file,'--group',group,'--key',name,
                    '--delete' if value == missing else value], check=True)


def restore():
    if not state.exists():
        return
    for key, old, applied in reversed(json.loads(state.read_text())):
        if read(key) == applied:
            write(key, old)
    state.unlink()


def profile(rollback=False):
    shared = None
    if rollback:
        target = previous.read_text().strip() if previous.is_file() else ''
        if not re.fullmatch(r'NothingLucent(?:0(?:5[123]|73|80)-)?[0-9a-fA-F]{6}(?:-[0-9]{1,2})?', target) or not all(
                (root/target/(target+ext)).is_file() for ext in ('.svg', '.kvconfig')):
            raise SystemExit('No saved earlier Dolphin profile.')
    else:
        accent = selection()
        shared = generate(root, accent).name
        target = generate(root, accent, dolphin=True).name
    path = root/'kvantum.kvconfig'
    parser = configparser.ConfigParser(interpolation=None, delimiters=('=',))
    parser.optionxform = str
    parser.read(path)
    changes = {}
    apps = parser['Applications'] if 'Applications' in parser else {}
    # Respect an existing explicit plasmashell style. Only manage our own assignment.
    shell_custom = any('plasmashell' in [v.strip() for v in group.split(',')]
                       and not name.startswith(('NothingLucent054-', 'NothingLucent073-', 'NothingLucent080-'))
                       for name, group in apps.items())
    settings_custom = any('systemsettings' in [v.strip() for v in group.split(',')]
                          and not name.startswith('NothingLucent')
                          for name, group in apps.items())
    managed = {'dolphin'}
    if not shell_custom and not rollback:
        managed.add('plasmashell')
    if not settings_custom and not rollback:
        managed.add('systemsettings')
    for name in set(apps) | {target} | ({shared} if shared else set()):
        values = [v.strip() for v in apps.get(name,'').split(',') if v.strip()]
        if name not in (target, shared) and managed.isdisjoint(values):
            continue
        if not rollback and 'dolphin' in values and re.fullmatch(r'NothingLucent(?:0(?:5[123]|73|80)-)?[0-9a-fA-F]{6}(?:-[0-9]{1,2})?', name):
            with tempfile.NamedTemporaryFile('w', dir=root, delete=False) as tmp:
                tmp.write(name)
            os.replace(tmp.name, previous)
        values = [v for v in values if v not in managed]
        if name == target:
            values.append('dolphin')
        if name == shared:
            if not shell_custom:
                values.append('plasmashell')
            if 'systemsettings' in managed:
                values.append('systemsettings')
        changes[(str(path),'Applications',name)] = ','.join(values) or missing
    changes[style] = 'kvantum-dark'
    return changes


def enable(required=False, rollback=False, splash=False):
    changes = {blur:'true'}
    if splash:
        strength = ('kwinrc', 'Effect-blur', 'BlurStrength')
        current = read(strength)
        custom = settings.read().get('blur')
        if settings.prefs.exists() or custom is not None or current == missing or (current.isdigit() and int(current) > 11):
            changes[strength] = str(custom or 11)
        changes[('ksplashrc','KSplash','Theme')] = 'None'
        changes[('ksplashrc','KSplash','Engine')] = 'None'
    available = any(Path('/usr').glob('lib*/qt6/plugins/styles/*kvantum*.so')) or any(
        Path('/usr/lib').glob('*/qt6/plugins/styles/*kvantum*.so'))
    if available:
        changes.update(profile(rollback))
    elif required or rollback:
        raise SystemExit('Install host Qt 6 Kvantum first.')
    else:
        print('Missing Qt 6 Kvantum. Plasma blur + window opacity only.',file=sys.stderr)
    changes[('kwinrc', 'Script-nothingglass', 'WindowMode')] = 'kvantum' if available else 'fallback'
    if available:
        changes[('kwinrc', 'Script-nothingglass', 'DolphinFade')] = str(
            dolphin_fade(settings.read()) if not rollback else 0)
    records = {tuple(k):(old, applied) for k,old,applied in json.loads(state.read_text())} if state.exists() else {}
    for k,v in changes.items():
        if k not in records:
            records[k] = (os.environ.get('NOTHING_PRIOR_STYLE', read(k)) if k == style else read(k),v)
        else:
            records[k] = (records[k][0],v)
    state.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.NamedTemporaryFile('w',dir=state.parent,delete=False) as tmp:
        json.dump([[k,*pair] for k,pair in records.items()],tmp)
    os.replace(tmp.name,state)
    for k,v in changes.items():
        write(k,v)
    print('frost' if style in changes else 'fallback')


if __name__ == '__main__':
    if sys.argv[1] == '--restore':
        restore()
    else:
        enable(sys.argv[1] == '--frost', sys.argv[1] == '--previous-glass', sys.argv[1] in ('--glass','--apply','--apply-16x9'))
