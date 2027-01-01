"""Apply the bottom panel layout, optionally setting Midnight after verification."""
from pathlib import Path
import subprocess
import sys
import time
from integrate import DATA, atomic, script

here = Path(__file__).resolve().parent
import settings
js = ('var fixedPanel = ' + ('false' if settings.read().get('fit',1) else 'true') +
      ';\n' + (here/'preview.js').read_text())
for delay in (0, 0.6, 1.2):
    time.sleep(delay)
    result = script(js)
    if 'Lucent order pending.' not in result:
        break
print(result)
if 'Lucent panel configured.' not in result:
    raise SystemExit('Panel order could not be verified. Wallpaper unchanged. See README.md.')
if '--preview' in sys.argv:
    wallpaper = DATA / 'nothing-inspired' / 'Midnight-3440x1440.jpg'
    atomic(wallpaper, (here.parent/'docs/Midnight.jpg').read_bytes())
    subprocess.run(['plasma-apply-wallpaperimage', str(wallpaper)], check=True)
