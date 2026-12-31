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
    for bad in [dict(panel=-1),dict(popup=76),dict(blur=True),dict(dolphin=66)]:
        try:
            s.save(bad)
        except ValueError:
            continue
        raise AssertionError(bad)
    print('Appearance checks passed')
