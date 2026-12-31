"""Opt-in desktop layout. Keep a stable wallpaper path outside the checkout."""
from pathlib import Path
import subprocess
from integrate import DATA, atomic, script

here = Path(__file__).resolve().parent
wallpaper = DATA / 'nothing-inspired' / 'Midnight-3440x1440.jpg'
wallpaper.parent.mkdir(parents=True, exist_ok=True)
atomic(wallpaper, (here.parent/'docs/Midnight.jpg').read_bytes())
subprocess.run(['plasma-apply-wallpaperimage', str(wallpaper)], check=True)
result = script((here/'preview.js').read_text())
print(result)
if 'Lucent panel configured.' not in result:
    raise SystemExit('Panel was not configured. See README.md.')
