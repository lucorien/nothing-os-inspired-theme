"""Generate the active blue variants without changing the installed icon theme."""
from pathlib import Path
import re
import json

share = Path(__file__).resolve().parents[1]/'share'
base = share/'plasma/plasmoids/org.nothinginspired.start/contents'
out = base/'active'
out.mkdir(exist_ok=True)
keys = set(re.findall(r': "([a-z0-9-]+)"', (base/'ui/AppIcons.js').read_text()))
keys.update(json.loads((share/"icons/NothingMono/flathub.json").read_text()).values())
for name in sorted(keys | {'nothing-menu','nothing-start-classic'}):
    source = share/'icons/NothingMono/scalable/apps'/(name+'.svg')
    svg = source.read_text()
    rim, rest = svg.split('/>', 1)
    (out/source.name).write_text(rim.replace('#09090b', '#1765d0').replace('0.52','1') + '/>' + rest)
