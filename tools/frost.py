"""Generate a user-local Kvantum theme from the installed KvMojave assets."""
import configparser
import json
import subprocess
import sys
import os
from pathlib import Path
import re
import colorsys
import tempfile


def selection():
    raw = read(('kdeglobals', 'Colors:Selection', 'BackgroundNormal'))
    if re.fullmatch(r'\d{1,3},\d{1,3},\d{1,3}', raw):
        rgb = tuple(map(int, raw.split(',')))
        if max(rgb) <= 255:
            return '#%02x%02x%02x' % rgb
    return '#d71920'


def ink(accent):
    channels = [v / 255 for v in bytes.fromhex(accent[1:])]
    linear = [v / 12.92 if v <= .04045 else ((v + .055) / 1.055)**2.4 for v in channels]
    return '#000000' if sum(v*w for v,w in zip(linear, (.2126,.7152,.0722))) > .179 else '#ffffff'


def tint(svg, accent):
    # Only replace saturated blue paint in the local copy. Preserve IDs and references.
    def replace(match):
        h,s,v = colorsys.rgb_to_hsv(*(c/255 for c in bytes.fromhex(match[2])))
        if 190 <= h*360 <= 245 and s > .40 and v > .40:
            return match[1] + accent
        return match[0]
    return re.sub(r"""((?:fill|stroke|stop-color|color)\s*(?:=\s*["']|:)\s*)#([a-fA-F0-9]{6})\b""", replace, svg)


def generate(source, root, accent):
    name = 'NothingLucent' + accent[1:]
    dest = root / name
    cfg = configparser.ConfigParser(interpolation=None, delimiters=('=',))
    cfg.optionxform = str
    with (source / 'KvMojave.kvconfig').open() as f:
        cfg.read_file(f)
    cfg['%General'].update(dict(composite='true', translucent_windows='true',
                                blurring='true', popup_blurring='true',
                                reduce_window_opacity='25'))
    cfg['Hacks'].update(dict(transparent_dolphin_view='true', blur_translucent='true'))
    cfg['GeneralColors'].update({'window.color': '#09090b', 'window.text.color': '#fafafa',
                                 'base.color': '#08080a', 'text.color': '#fafafa',
                                 'highlight.color': accent, 'highlight.text.color': ink(accent),
                                 'focus.color': accent, 'hover.color': accent})
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        stage = Path(tmp) / name
        stage.mkdir()
        svg = tint((source / 'KvMojave.svg').read_text(), accent)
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
source = Path('/usr/share/Kvantum/KvMojave')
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


def profile():
    target = generate(source, root, selection()).name
    path = root/'kvantum.kvconfig'
    parser = configparser.ConfigParser(interpolation=None, delimiters=('=',))
    parser.optionxform = str
    parser.read(path)
    changes = {}
    apps = parser['Applications'] if 'Applications' in parser else {}
    for name in set(apps) | {target}:
        values = [v.strip() for v in apps.get(name,'').split(',') if v.strip()]
        if name != target and 'dolphin' not in values:
            continue
        values = [v for v in values if v != 'dolphin']
        if name == target:
            values.append('dolphin')
        changes[(str(path),'Applications',name)] = ','.join(values) or missing
    changes[style] = 'kvantum-dark'
    return changes


def enable(required=False):
    changes = {blur:'true'}
    available = any(Path('/usr').glob('lib*/qt6/plugins/styles/*kvantum*.so')) or any(
        Path('/usr/lib').glob('*/qt6/plugins/styles/*kvantum*.so'))
    if available and all((source/('KvMojave.'+ext)).is_file() for ext in ('svg','kvconfig')):
        changes.update(profile())
    elif required:
        raise SystemExit('Install host Qt 6 Kvantum with KvMojave first.')
    else:
        print('Missing Qt 6 Kvantum or KvMojave. Plasma blur + window opacity only.',file=sys.stderr)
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
        enable(sys.argv[1] == '--frost')
