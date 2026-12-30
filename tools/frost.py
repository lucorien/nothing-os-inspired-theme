"""Generate a user-local Kvantum theme from the installed KvMojave assets."""
import configparser
import os
from pathlib import Path
import shutil
import tempfile


def generate(source, root):
    name = 'NothingFrost'
    dest = root / name
    cfg = configparser.ConfigParser(interpolation=None, delimiters=('=',))
    cfg.optionxform = str
    with (source / 'KvMojave.kvconfig').open() as f:
        cfg.read_file(f)
    cfg['%General'].update(dict(composite='true', translucent_windows='true',
                                blurring='true', popup_blurring='true',
                                reduce_window_opacity='12'))
    cfg['Hacks'].update(dict(transparent_dolphin_view='true', blur_translucent='true'))
    cfg['GeneralColors'].update({'window.color': '#121212', 'window.text.color': '#fafafa',
                                 'base.color': '#101010', 'text.color': '#fafafa'})
    root.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=root) as tmp:
        stage = Path(tmp) / name
        stage.mkdir()
        shutil.copyfile(source / 'KvMojave.svg', stage / (name + '.svg'))
        with (stage / (name + '.kvconfig')).open('w') as f:
            cfg.write(f, space_around_delimiters=False)
        if dest.exists() or dest.is_symlink():
            if all((dest / p.name).is_file() and (dest / p.name).read_bytes() == p.read_bytes()
                   for p in stage.iterdir()):
                return dest
            raise SystemExit(f'Existing profile differs. Back it up first: {dest}')
        stage.rename(dest)
    return dest


if __name__ == '__main__':
    source = Path('/usr/share/Kvantum/KvMojave')
    if not all((source / ('KvMojave.' + ext)).is_file() for ext in ('svg', 'kvconfig')):
        raise SystemExit('Missing KvMojave assets. Install host Qt 6 Kvantum with KvMojave first.')
    root = Path(os.getenv('XDG_CONFIG_HOME') or Path.home() / '.config') / 'Kvantum'
    print(generate(source, root))
    print('Assign NothingFrost to dolphin in Kvantum Manager. See docs/PL.md or README.md.')
