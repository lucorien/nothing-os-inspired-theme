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
    dolphin = 'NothingDolphin085-328bff-16'
    old = 'NothingLucent053-d71920'
    new = 'NothingLucent080-328bff'
    (root/old).mkdir()
    for ext in ('.kvconfig','.svg'):
        (root/old/(old+ext)).write_text('original')
    path = root/'kvantum.kvconfig'
    path.write_text(f'[Applications]\n{old}=dolphin,kate\n')
    changes = frost.profile()
    assert changes[str(path),'Applications',old] == 'kate'
    assert changes[str(path),'Applications',new] == 'plasmashell,systemsettings'
    assert changes[str(path),'Applications',dolphin] == 'dolphin'
    assert frost.profile() == changes
    glass = root/dolphin
    parts = {el.get('id'): el for el in ET.parse(glass/(dolphin+'.svg')).iter() if el.get('id')}
    assert parts['lucentwindow-normal-left'][1].get('width') == '1'
    assert parts['lucentwindow-normal-bottomright'][1].get('stroke-opacity') == '0.23'
    assert parts['lucentscrollbarslider-normal'].get('fill-opacity') == '0.42'
    assert parts['lucenttoolbar-normal'].get('fill-opacity') == '0.60'
    assert parts['lucenttab-toggled-bottom'][1].get('height') == '2'
    assert parts['lucenttab-toggled-bottom'][1].get('fill') == '#328bff'
    assert parts['lucenttab-toggled'].get('fill-opacity') == '0.22'
    assert parts['lucentitemview-pressed'].get('fill-opacity') == '0.58'
    assert parts['lucentpanelbuttontool-focused'].get('fill-opacity') == '0.28'
    assert 'animate_states=true' in (glass/(dolphin+'.kvconfig')).read_text()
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
    assert back[str(path),'Applications',new] == 'plasmashell'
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
    assert custom[str(path),'Applications',dolphin] == 'dolphin'
    assert (str(path),'Applications','Other') not in custom

    frost.read = lambda key: '140,140,140' if key[2]=='AccentColor' else '50,139,255'
    assert frost.selection() == '#328bff'
    path.write_text('[Applications]\nNothingLucent054-909090=dolphin,plasmashell\n')
    assert frost.profile()[str(path),'Applications',new] == 'plasmashell,systemsettings'

    # Upgrade a combined Lucent profile, then roll back only Dolphin.
    path.write_text(f'[Applications]\n{new}=dolphin,plasmashell,systemsettings\n')
    split = frost.profile()
    assert split[str(path),'Applications',new] == 'plasmashell,systemsettings'
    assert split[str(path),'Applications',dolphin] == 'dolphin'
    assert frost.previous.read_text() == new
    path.write_text(f'[Applications]\n{new}=plasmashell,systemsettings\n{dolphin}=dolphin\n')
    prior = frost.profile(True)
    assert prior[str(path),'Applications',new] == 'plasmashell,systemsettings,dolphin'
    assert prior[str(path),'Applications',dolphin] == frost.missing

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
    fade = ('kwinrc','Script-nothingglass','DolphinFade')
    assert config[fade] == '10'
    assert 'reduce_window_opacity=16' in (glass/(dolphin+'.kvconfig')).read_text()
    assert frost.dolphin_fade({'amoled':1}) == 0
    assert frost.dolphin_fade({'dolphin':5}) == 5
    frost.restore()
    assert config[key] == config[fade] == frost.missing
