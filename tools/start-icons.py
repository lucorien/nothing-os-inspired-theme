"""Export PNG resources for the self-contained QML launcher. Requires Inkscape."""
from pathlib import Path
import re
import subprocess

share = Path(__file__).resolve().parents[1]/'share'
apps = share/'icons/NothingMono/scalable/apps'
base = share/'plasma/plasmoids/org.nothinginspired.start/contents'
ui = base/'ui'
target = base/'images'
target.mkdir(exist_ok=True)
keys = set(re.findall(r': "([a-z0-9-]+)"', (ui/'AppIcons.js').read_text()))
for asset in sorted([apps/(name+'.svg') for name in keys]+list(ui.glob('*.svg'))):
    width = 192 if asset.parent==apps else 72
    subprocess.run(['inkscape',str(asset),'-w',str(width),'-o',str(target/(asset.stem+'.png'))],check=True)
