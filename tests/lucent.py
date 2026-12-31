"""Offline checks for the generated Dolphin profile and 0.5.1 rollback."""
from pathlib import Path
import sys
import tempfile
import xml.etree.ElementTree as ET
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import frost

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    frost.root = root
    frost.previous = root/'previous.txt'
    frost.read = lambda key: '50,139,255'
    old = 'NothingLucent052-d71920'
    new = 'NothingLucent053-328bff'
    (root/old).mkdir()
    for ext in ('.kvconfig','.svg'):
        (root/old/(old+ext)).write_text('original')
    path = root/'kvantum.kvconfig'
    path.write_text(f'[Applications]\n{old}=dolphin,kate\n')
    changes = frost.profile()
    assert changes[str(path),'Applications',old] == 'kate'
    assert changes[str(path),'Applications',new] == 'dolphin'
    assert frost.profile() == changes
    profile = root/new
    svg = ET.parse(profile/(new+'.svg'))
    items = {el.get('id'):el for el in svg.iter() if el.get('id')}
    assert len(items) == 290
    assert items["lucenttoolbar-normal"].get("fill-opacity") == "0.23"
    assert items['lucenttab-toggled'].get('fill') == '#328bff'
    assert items['lucentwindow-normal'].get('fill') == '#040507'
    assert 'reduce_window_opacity=36' in (profile/(new+'.kvconfig')).read_text()
    path.write_text(f'[Applications]\n{old}=kate\n{new}=dolphin\n')
    back = frost.profile(True)
    assert back[str(path),'Applications',old] == 'kate,dolphin'
    assert back[str(path),'Applications',new] == frost.missing
    assert (root/old/(old+'.svg')).read_text() == 'original'
    assert frost.ink('#eeeeee') == '#000000' and frost.ink('#111111') == '#ffffff'
    frost.read = lambda key: 'invalid'
    assert frost.selection() == '#d71920'

    frost.read = lambda key: '50,139,255' if key[2]=='AccentColor' else '94,94,94'
    assert frost.selection() == '#328bff'
    frost.read = lambda key: '0,0,0,0' if key[2]=='AccentColor' else '94,94,94'
    assert frost.selection() == '#5e5e5e'
    assert items['lucenttab-normal'].get('fill-opacity') == '0'
