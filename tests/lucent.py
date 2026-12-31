"""Offline smoke tests for the generated Dolphin profile."""
from pathlib import Path
import sys
import tempfile
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import frost

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    (root/'KvMojave.kvconfig').write_text('[%General]\n[Hacks]\n[GeneralColors]\n')
    (root/'KvMojave.svg').write_text('<svg id="blue" fill="#007aff" style="stroke:#ffffff"/>')
    frost.root = frost.source = root
    frost.read = lambda key: '215,25,32'
    (root/'kvantum.kvconfig').write_text('[Applications]\nNothingFrost=dolphin,kate\n')
    changes = frost.profile()
    assert list(v for k,v in changes.items() if k[2]=='NothingFrost') == ['kate']
    assert frost.profile() == changes
    profile = root/'NothingLucentd71920'
    assert 'fill="#d71920"' in next(profile.glob('*.svg')).read_text()
    assert 'reduce_window_opacity=25' in next(profile.glob('*.kvconfig')).read_text()
    assert frost.ink('#eeeeee') == '#000000' and frost.ink('#111111') == '#ffffff'
    frost.read = lambda key: 'invalid'
    assert frost.selection() == '#d71920'
