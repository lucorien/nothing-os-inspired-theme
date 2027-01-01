"""Toggle KWin frame margins and Breeze outlines without touching title bars."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from frost import read, write, state

backup = state.with_name('window-borders.json')
fields = [
    (('kwinrc', 'org.kde.kdecoration2', 'BorderSizeAuto'), 'false'),
    (('kwinrc', 'org.kde.kdecoration2', 'BorderSize'), 'None'),
    (('breezerc', 'Common', 'OutlineEnabled'), 'false'),
]


def refresh():
    for args in (['qdbus6', 'org.kde.KWin', '/KWin', 'org.kde.KWin.reconfigure'],
                 ['gdbus', 'call', '--session', '--dest', 'org.kde.KWin',
                  '--object-path', '/KWin', '--method', 'org.kde.KWin.reconfigure']):
        if shutil.which(args[0]) and subprocess.run(args, capture_output=True).returncode == 0:
            return
    print('Sign out and back in to refresh window decorations.')


def apply(restore):
    if restore and not backup.exists():
        raise ValueError('No saved window border settings.')
    current = [read(key) for key, _ in fields]
    if backup.exists():
        saved = json.loads(backup.read_text())
        if not isinstance(saved, list) or len(saved) != len(fields) or not all(isinstance(v,str) for v in saved):
            raise ValueError('Invalid window border backup.')
    else:
        saved = current
        backup.parent.mkdir(parents=True, exist_ok=True)
        with tempfile.NamedTemporaryFile('w', dir=backup.parent, delete=False) as f:
            json.dump(saved, f)
        os.replace(f.name, backup)
    for (key, target), old, actual in zip(fields, saved, current):
        if restore and actual != target:
            continue
        desired = old if restore else target
        if actual != desired:
            write(key, desired)
            if read(key) != desired:
                raise ValueError('Could not update ' + key[-1])
    if restore:
        backup.unlink()
    refresh()


# Breeze stores exceptions in consecutive groups. Mask bit 4 selects BorderSize,
# whose enum value 2 is BorderTiny. The regex comment identifies our own entry.
DOLPHIN = {
    'ExceptionPattern': '(?i)(?#NothingDolphinFrame)(?:^| )(?:org[.]kde[.])?dolphin(?:[.]desktop)?$',
    'ExceptionType': '0',
    'Mask': '16',
    'BorderSize': '2',
    'HideTitleBar': 'false',
}


def dolphin_frame(restore):
    import re
    from frost import config, missing

    path = config / 'breezerc'
    contents = path.read_text() if path.exists() else ''
    numbers = sorted(int(n) for n in re.findall(r'(?m)^\[Windeco Exception (\d+)\]', contents))
    if numbers != list(range(len(numbers))):
        raise ValueError('Check the numbering of existing Breeze window exceptions first.')

    def key(field):
        return ('breezerc', f'Windeco Exception {index}', field)

    for index in numbers:
        if read(key('ExceptionPattern')) == DOLPHIN['ExceptionPattern']:
            if any(read(key(k)) != v for k,v in DOLPHIN.items()):
                raise ValueError('Keeping a manually edited Dolphin window exception.')
            break
    else:
        if restore:
            return
        index = len(numbers)
        # Write the matching pattern last so a partial rule cannot match a window.
        for field in reversed(DOLPHIN):
            write(key(field), DOLPHIN[field])

    if restore and index == len(numbers) - 1:
        for field in ['Enabled', *DOLPHIN]:
            write(key(field), missing)
    else:
        # Removing a middle group would hide every subsequent user exception.
        write(key('Enabled'), 'false' if restore else 'true')
    if not restore:
        if read(('breezerc','Common','OutlineEnabled')) == 'false':
            print('Breeze outlines are disabled globally. The Dolphin frame will keep that preference.')
        print('Dolphin frame configured for Breeze. Check a floating, non-maximized window.')
    refresh()
