"""Measure repeated Steam installs and verify cache invalidation without a desktop."""
import os
from pathlib import Path
import sys
import tempfile
from time import perf_counter
from unittest.mock import patch
import subprocess

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import game_art


def atomic(path, content):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(content)
    writes.append(path)


with tempfile.TemporaryDirectory() as tmp, patch.dict(os.environ, HOME=tmp):
    data = Path(tmp)/'data'
    folder = data/'icons/hicolor/128x128/apps'
    folder.mkdir(parents=True)
    tool = game_art.shutil.which('magick') or 'convert'
    image = subprocess.check_output([tool, '-size', '128x128', 'xc:blue', 'png:-'])
    for n in range(1, 33):
        (folder/f'steam_icon_{n}.png').write_bytes(image)
    writes = []
    for phase in ('first', 'repeat'):
        writes.clear()
        start = perf_counter()
        game_art.steam_icons(data, atomic)
        print(phase, round((perf_counter()-start)*1000, 2), 'ms')
        if phase == 'first':
            assert len([p for p in writes if p.suffix == '.png']) == 32
        else:
            assert not writes
    target = data/'icons/NothingGameArt/256x256/apps/steam_icon_2.png'
    for path in (folder/target.name, target):
        writes.clear()
        path.write_bytes(subprocess.check_output([tool, '-size', '128x128', 'xc:red', 'png:-']))
        game_art.steam_icons(data, atomic)
        assert [p for p in writes if p.suffix == '.png'] == [target]
