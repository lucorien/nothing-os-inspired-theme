from pathlib import Path
import tempfile
import sys
import shutil
import os

root = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'tools'))
with tempfile.TemporaryDirectory() as tmp:
    os.environ.update(XDG_DATA_HOME=tmp, XDG_CONFIG_HOME=tmp)
    import settings as s
    import frost
    base = s.styles/'NothingInspired'
    shutil.copytree(root/'share/plasma/desktoptheme/NothingInspired',base)
    assert s.style({}) == base.name
    s.save(dict(panel=50,popup=60,dolphin=44))
    variant = s.styles/s.style(s.read())
    assert variant != base and s.style(s.read()) == variant.name
    for folder in (variant,variant/'translucent'):
        assert 'fill-opacity="0.50"' in (folder/'widgets/panel-background.svg').read_text()
        assert 'fill-opacity="0.40"' in (folder/'dialogs/background.svg').read_text()
    assert 'fill-opacity="0.58"' in (base/'widgets/panel-background.svg').read_text()
    frost.generate(Path(tmp),'#328bff')
    assert 'reduce_window_opacity=44' in next(Path(tmp).glob('*/*.kvconfig')).read_text()
    original = s.read()
    s.save({'accent':'#D71920'})
    assert frost.selection() == '#d71920'
    s.write_widgets(s.read())
    assert 'accentHex=#d71920' in s.prefs.with_name('widgets.ini').read_text()
    profile = dict(amoled=1,spacing=2,radius=14,alerts=0)
    s.save(profile)
    s.write_widgets(profile)
    assert 'alerts=false' in s.prefs.with_name('widgets.ini').read_text()
    dark = s.styles/s.style(profile)
    panel = (dark/'widgets/panel-background.svg').read_text()
    assert 'fill="#000000" fill-opacity="1.00"' in panel and 'transform="scale(0.5 0.5)"' in panel
    assert 'width="2" height="2" id="normal-hint-left-margin"' in (dark/'widgets/tasks.svg').read_text()
    kv = frost.generate(Path(tmp),'#328bff',dolphin=True)
    assert 'window.color=#000000' in (kv/(kv.name+'.kvconfig')).read_text()
    s.save(original)
    for bad in [dict(accent='#123'),dict(accent='blue'),dict(accent=1),dict(spacing=0),dict(motion=2),dict(panel=-1),dict(popup=76),dict(blur=True),dict(dolphin=66)]:
        try:
            s.save(bad)
        except ValueError:
            continue
        raise AssertionError(bad)
    print('Appearance checks passed')

    import borders
    borders.backup = Path(tmp)/'borders.json'
    borders.refresh = lambda: None
    original = {borders.fields[0][0]:'true', borders.fields[1][0]:'Normal',
                ('kwinrc','org.kde.kdecoration2','ButtonsOnRight'):'IAX'}
    config = original.copy()
    borders.read = lambda k: config.get(k, frost.missing)
    def write(k,v):
        if v == frost.missing:
            config.pop(k,None)
        else:
            config[k] = v
    borders.write = write
    s.main(['frameless'])
    s.main(['frameless'])
    assert config == {**original, **dict(borders.fields)}
    s.main(['restore-borders'])
    assert config == original
    s.main(['frameless'])
    config[borders.fields[1][0]] = 'Tiny'
    s.main(['restore-borders'])
    assert config[borders.fields[1][0]] == 'Tiny'
    print('Border settings and restore passed')

    import re
    pattern = borders.DOLPHIN['ExceptionPattern']
    for name in ['Dolphin', 'dolphin org.kde.dolphin', 'org.kde.dolphin.desktop']:
        assert re.search(pattern,name)
    for name in ['dolphin-emu', 'org.kde.konsole', 'notdolphin']:
        assert not re.search(pattern,name)
    path = frost.config/'breezerc'
    path.write_text('[Windeco Exception 0]\n')
    config.clear()
    user = ('breezerc', 'Windeco Exception 0', 'Mask')
    config[user] = '16'
    s.main(['dolphin-frame'])
    path.write_text(path.read_text()+'[Windeco Exception 1]\n')
    enabled = ('breezerc','Windeco Exception 1','Enabled')
    snapshot = config.copy()
    s.main(['dolphin-frame'])
    assert config == snapshot and config[enabled] == 'true'
    path.write_text(path.read_text()+'[Windeco Exception 2]\n')
    s.main(['restore-dolphin-frame'])
    assert config[enabled] == 'false' and config[user] == '16'
    path.write_text('[Windeco Exception 0]\n[Windeco Exception 1]\n')
    s.main(['restore-dolphin-frame'])
    assert config == {user:'16'}
    print('Dolphin frame checks passed')
