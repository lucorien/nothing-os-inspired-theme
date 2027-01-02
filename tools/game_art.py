"""Resolve installed game artwork only. Never fetch images or launch a game."""
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

NATIVE = Path(__file__).resolve().parents[1] / 'native'
BINARY = NATIVE / 'target/release/nothing-icons'


def native_ready():
    try:
        built = BINARY.stat().st_mtime_ns
        return BINARY.is_file() and all((NATIVE / f).stat().st_mtime_ns <= built
            for f in ('Cargo.toml', 'Cargo.lock', 'src/main.rs'))
    except OSError:
        return False


def native(*args, raw=None):
    """Use only the locally built helper, with no build or downloads during install."""
    if not native_ready():
        return None
    try:
        return subprocess.run([BINARY, *args], input=raw, capture_output=True,
                              check=True, timeout=12).stdout
    except (OSError, subprocess.SubprocessError):
        return None


INDEX = b"""[Icon Theme]
Name=Nothing Game Art
Hidden=true
Directories=256x256/apps

[256x256/apps]
Size=256
Type=Scalable
MinSize=8
MaxSize=512
Context=Applications
"""


def resolve(value, data):
    if Path(value).is_absolute():
        return Path(value)
    if not re.fullmatch(r'[A-Za-z0-9._+-]+', value):
        return None
    roots = [data/'icons/hicolor', Path.home()/'.icons/hicolor',
             Path.home()/'.local/share/flatpak/exports/share/icons/hicolor',
             Path.home()/'.var/app/com.valvesoftware.Steam/data/icons/hicolor']
    roots += [Path(d)/'icons/hicolor' for d in os.getenv(
        'XDG_DATA_DIRS','/usr/local/share:/usr/share').split(':') if d.startswith('/')]
    for size in (512,256,192,128,96,64,48,32,24,16):
        for root in roots:
            p = root/f'{size}x{size}/apps'/(value+'.png')
            if p.is_file():
                return p
    if value.startswith('steam_icon_'):
        appid = value[11:]
        for steam in (data/'Steam',Path.home()/'.steam/steam',
                      Path.home()/'.var/app/com.valvesoftware.Steam/data/Steam'):
            cache = steam/'appcache/librarycache'
            for p in (cache/(appid+'_icon.jpg'),cache/appid/'icon.jpg'):
                if p.is_file():
                    return p
    return None


def artwork(value, data):
    source = resolve(value, data)
    if not source or not source.is_file():
        print('Keeping original game icon:', value,
              '(artwork not found)', file=sys.stderr)
        return None
    try:
        if source.stat().st_size > 16*1024*1024:
            raise ValueError('image too large')
        raw = source.read_bytes()
        fmt = next((name for sig,name in [(b'\x89PNG\r\n\x1a\n','png'),(b'\xff\xd8','jpeg'),
                    (b'\x00\x00\x01\x00','ico')] if raw.startswith(sig)),None)
        if not fmt:
            raise ValueError('unsupported icon format')
        return raw, fmt
    except (OSError,ValueError) as err:
        print('Keeping original game icon:',value,str(err)[:160],file=sys.stderr)
        return None


def render(value, data):
    image = artwork(value, data)
    return convert(value, *image) if image else None


def convert(value, raw, fmt):
    try:
        png = native('render', raw=raw)
        if png and png.startswith(b'\x89PNG\r\n\x1a\n'):
            return png
        tool = shutil.which('magick') or shutil.which('convert')
        if not tool:
            raise ValueError('build the Rust helper or install ImageMagick')
        result = subprocess.run([tool,'-limit','memory','96MiB','-limit','disk','0',
            '-size','256x256','xc:none','-fill','rgba(10,10,10,0.52)',
            '-stroke','rgba(255,255,255,0.10)','-strokewidth','3','-draw','circle 128,128 128,5',
            '(',fmt+':-[0]','-colorspace','Gray','-colorspace','sRGB','-resize','168x168',')',
            '-gravity','center','-compose','over','-composite','-strip','PNG32:-'],
            input=raw,capture_output=True,check=True,timeout=12)
        return result.stdout
    except (OSError,ValueError,subprocess.SubprocessError) as err:
        print('Keeping original game icon:',value,str(err)[:160],file=sys.stderr)
        return None


def steam_names(data):
    result = native('steam', data, Path.home())
    if result is not None:
        return set(result.decode('ascii').splitlines())
    dirs = [data/'icons/hicolor',Path.home()/'.var/app/com.valvesoftware.Steam/data/icons/hicolor']
    names = {p.stem for d in dirs for p in d.glob('*/apps/steam_icon_*.png')}
    for entry in (data/'applications').glob('*.desktop'):
        if entry.is_file():
            try:
                names.update(re.findall(r'(?m)^Icon=(steam_icon_[1-9][0-9]*)\s*$',entry.read_text(errors='replace')))
            except OSError:
                continue
    return names


def batch_icons(items):
    if not native_ready():
        for name, raw, fmt, key in items:
            png = convert(name, raw, fmt)
            if png:
                yield name, key, png
        return
    payload = bytearray()
    for _, raw, _, _ in items:
        payload.extend(len(raw).to_bytes(4, 'big'))
        payload.extend(raw)
    payload.extend(bytes(4))
    reply = native('batch', raw=bytes(payload)) or b''
    for name, raw, fmt, key in items:
        size = int.from_bytes(reply[:4], 'big')
        png, reply = reply[4:4+size], reply[4+size:]
        if len(png) != size or not png.startswith(b'\x89PNG\r\n\x1a\n'):
            png = convert(name, raw, fmt)
        if png:
            yield name, key, png


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def steam_icons(data, atomic):
    root = data/'icons/NothingGameArt'
    dest = root/'256x256/apps'
    manifest = root/'.steam-cache-v1.json'
    try:
        cache = json.loads(manifest.read_text())
        if not isinstance(cache, dict):
            cache = {}
    except (OSError, ValueError):
        cache = {}
    current = {}
    pending = []
    total = 0

    def flush():
        for name, key, png in batch_icons(pending):
            atomic(dest/(name+'.png'), png)
            current[name] = [key, digest(png)]
        pending.clear()

    backend = 'rust:' if native_ready() else 'magick:'
    for name in sorted(steam_names(data)):
        if not re.fullmatch(r'steam_icon_[1-9][0-9]*', name):
            continue
        image = artwork(name, data)
        if not image:
            continue
        raw, fmt = image
        key = backend + digest(raw)
        output = dest/(name+'.png')
        record = cache.get(name)
        if isinstance(record, list) and len(record) == 2 and record[0] == key:
            try:
                if (not output.is_symlink() and output.is_file() and
                        output.stat().st_size <= 1024*1024 and digest(output.read_bytes()) == record[1]):
                    current[name] = record
                    continue
            except OSError:
                pass
        if pending and (len(pending) >= 16 or total + len(raw) > 16*1024*1024):
            flush()
            total = 0
        pending.append((name, raw, fmt, key))
        total += len(raw)
    if pending:
        flush()
    if current:
        index = root/'index.theme'
        if index.is_symlink() or not index.is_file() or index.read_bytes() != INDEX:
            atomic(index, INDEX)
        if current != cache:
            atomic(manifest, json.dumps(current, sort_keys=True).encode())
    print('Steam grayscale icons:', len(current))
