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
    old = 'NothingLucent053-d71920'
    new = 'NothingLucent073-328bff'
    (root/old).mkdir()
    for ext in ('.kvconfig','.svg'):
        (root/old/(old+ext)).write_text('original')
    path = root/'kvantum.kvconfig'
    path.write_text(f'[Applications]\n{old}=dolphin,kate\n')
    changes = frost.profile()
    assert changes[str(path),'Applications',old] == 'kate'
    assert changes[str(path),'Applications',new] == 'dolphin,plasmashell,systemsettings'
    assert frost.profile() == changes
    profile = root/new
    svg = ET.parse(profile/(new+'.svg'))
    items = {el.get('id'):el for el in svg.iter() if el.get('id')}
    assert 'inactive.highlight.color=#328bff' in (profile/(new+'.kvconfig')).read_text()
    assert items['lucentitemview-focused'].get('fill') == '#214677'
    assert items['lucentitemview-toggled'].get('fill') == '#328bff'
    assert len(items) == 380
    assert items['lucentmenu-normal-topright'].get('fill-opacity') == '0.76'
    assert items['lucentmenuitem-focused'].get('fill') == '#328bff'
    assert items['lucentmenuitem-normal'].get('fill-opacity') == '0'
    assert items["lucenttoolbar-normal"].get("fill-opacity") == "0.23"
    assert items['lucenttab-toggled'].get('fill') == '#328bff'
    assert items['lucentwindow-normal'].get('fill') == '#040507'
    assert 'reduce_window_opacity=36' in (profile/(new+'.kvconfig')).read_text()
    path.write_text(f'[Applications]\n{old}=kate\n{new}=dolphin,plasmashell\n')
    back = frost.profile(True)
    assert back[str(path),'Applications',old] == 'kate,dolphin'
    assert back[str(path),'Applications',new] == frost.missing
    assert (root/old/(old+'.svg')).read_text() == 'original'
    assert frost.ink('#eeeeee') == '#000000' and frost.ink('#111111') == '#ffffff'
    frost.read = lambda key: 'invalid'
    assert frost.selection() == '#328bff'

    frost.read = lambda key: '50,139,255' if key[2]=='AccentColor' else '94,94,94'
    assert frost.selection() == '#328bff'
    frost.read = lambda key: '0,0,0,0' if key[2]=='AccentColor' else '94,94,94'
    assert frost.selection() == '#328bff'
    frost.read = lambda key: '#4455ff'
    assert frost.selection() == '#4455ff'
    assert items['lucenttab-normal'].get('fill-opacity') == '0'

    path.write_text('[Applications]\nOther=plasmashell,kate,systemsettings\n')
    frost.read = lambda key: '50,139,255'
    custom = frost.profile()
    assert custom[str(path),'Applications',new] == 'dolphin'
    assert (str(path),'Applications','Other') not in custom

    frost.read = lambda key: '140,140,140' if key[2]=='AccentColor' else '50,139,255'
    assert frost.selection() == '#328bff'
    path.write_text('[Applications]\nNothingLucent054-909090=dolphin,plasmashell\n')
    assert frost.profile()[str(path),'Applications',new] == 'dolphin,plasmashell,systemsettings'

    # Simulate the Qt 6 style plugin without writing to a live KDE configuration.
    from unittest.mock import patch
    frost.state = root/'frost.json'
    config = {}
    frost.read = lambda k: config.get(tuple(k), frost.missing)
    frost.write = lambda k,v: config.update({tuple(k):v})
    with patch.object(Path, 'glob', return_value=[Path('kvantum.so')]):
        frost.enable()
    key = ('kwinrc', 'Script-nothingglass', 'WindowMode')
    assert config[key] == 'kvantum'
    frost.restore()
    assert config[key] == frost.missing
