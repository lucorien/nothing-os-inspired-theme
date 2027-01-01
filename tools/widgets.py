"""Save Plasma's current configuration before an explicit desktop cleanup."""
import os
from pathlib import Path
import tempfile
from integrate import DATA, atomic, script

for name in ('monitor', 'clock'):
    path = DATA / 'plasma/plasmoids' / ('org.nothinginspired.' + name)
    if not (path / 'metadata.json').is_file():
        raise SystemExit('Install the theme first with bash install.sh --glass')

config = Path(os.getenv('XDG_CONFIG_HOME') or Path.home()/'.config')
state = Path(os.getenv('XDG_STATE_HOME') or Path.home()/'.local/state')
source = config / 'plasma-org.kde.plasma.desktop-appletsrc'
if not source.is_file() or not source.stat().st_size:
    raise SystemExit('Cannot back up the Plasma layout. Desktop unchanged.')
folder = state / 'nothing-inspired'
folder.mkdir(parents=True, exist_ok=True)
backup = Path(tempfile.mkdtemp(prefix='before-widgets-', dir=folder)) / source.name
atomic(backup, source.read_bytes())
print('Plasma layout backup:', backup, flush=True)
result = script(Path(__file__).with_suffix('.js').read_text())
print(result)
if 'Nothing desktop ready.' not in result:
    raise SystemExit('Could not confirm the layout. Check the primary desktop.')
