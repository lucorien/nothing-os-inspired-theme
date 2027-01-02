"""Static package checks and isolated, offline installer tests. Run as a user."""
import configparser
import json
import os
from pathlib import Path
import struct
import sys
import subprocess
from tempfile import TemporaryDirectory
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SHARE = ROOT / 'share'
LOOK = SHARE / 'plasma/look-and-feel/org.nothinginspired.desktop'
STYLE = SHARE / 'plasma/desktoptheme/NothingInspired'


def settings(path):
    ini = configparser.ConfigParser(interpolation=None)
    with path.open(encoding='utf-8') as config:
        ini.read_file(config)
    return ini


def validate_assets():
    tasks = ET.parse(STYLE/'widgets/tasks.svg')
    for prefix in ('', 'north-'):
        for side in ('left', 'right'):
            margin = tasks.find(f".//*[@id='{prefix}normal-hint-{side}-margin']")
            assert margin.get('width') == '4'

    assert not any(p.is_symlink() for p in SHARE.rglob('*'))
    assert not (LOOK/'contents/layouts').exists()
    assert not (LOOK/'contents/lockscreen').exists()
    for path in SHARE.rglob('metadata.json'):
        pkg = json.loads(path.read_text())
        assert pkg['KPlugin']['Id'] == path.parent.name
        assert pkg['KPlugin']['Version'] == {'nothingglass':'0.8.2', 'NothingInspired':'0.8.0', 'org.nothinginspired.start':'0.8.3', 'org.nothinginspired.controls':'0.8.3', 'org.nothinginspired.monitor':'0.8.1', 'org.nothinginspired.clock':'0.8.3'}.get(path.parent.name,'0.7.0')
        if 'plasmoids' in path.parts:
            assert pkg['KPackageStructure'] == 'Plasma/Applet'
            assert (path.parent/'contents/ui/main.qml').is_file()
            assert pkg['X-Plasma-API-Minimum-Version'] == '6.0'
        if 'look-and-feel' in path.parts:
            assert pkg['KPackageStructure'] == 'Plasma/LookAndFeel'
    defs = settings(LOOK/'contents/defaults')
    assert defs['kdeglobals][General']['ColorScheme'] == 'NothingRed'
    assert defs['plasmarc][Theme']['name'] == STYLE.name
    assert defs['KSplash']['Theme'] == defs['KSplash']['Engine'] == 'None'
    assert not (LOOK/'contents/splash/Splash.qml').is_file()
    assert (LOOK/'contents/previews/preview.png').is_file()
    wp = SHARE / 'wallpapers' / defs['Wallpaper']['Image'] / 'contents/images'
    for dim in ('3440x1440','2560x1440'):
        head = (wp / (dim+'.png')).read_bytes()[:24]
        assert head[:8] == b'\x89PNG\r\n\x1a\n'
        assert struct.unpack('>II', head[16:24]) == tuple(map(int,dim.split('x')))
    for name in ('NothingIce', 'NothingRed'):
        colors = settings(SHARE / 'color-schemes' / (name+'.colors'))
        assert colors['General']['ColorScheme'] == name
        for role in ['Window','View','Tooltip','Header','Selection','Button','Complementary']:
            for value in colors['Colors:'+role].values():
                assert len(value.split(',')) == 3
                assert all(0 <= int(channel) <= 255 for channel in value.split(','))
    icon_dir = SHARE/'icons'/defs['kdeglobals][Icons']['Theme']
    icon_config = settings(icon_dir/'index.theme')
    for folder in icon_config['Icon Theme']['Directories'].split(','):
        assert folder in icon_config and (icon_dir/folder).is_dir()
    names = {p.stem for p in icon_dir.rglob('*.svg')}
    assert {'firefox','steam','org.kde.dolphin','folder-download','nothing-menu'} <= names
    mime = icon_dir/'scalable/mimetypes'
    assert {'unknown','application-octet-stream','text-plain','application-zip'} <= {p.stem for p in mime.glob('*.svg')}
    assert icon_config['scalable/mimetypes']['Context'] == 'MimeTypes'
    # KIconLoader can shorten network-* names before consulting inherited themes.
    assert {name for name in names if name == 'network' or name.startswith('network-')} == {
        'network-server', 'network-workgroup', 'network-connect'}
    assert 'breeze-dark' in icon_config['Icon Theme']['Inherits'].split(',')
    favorites = ("firefox steam net.lutris.Lutris systemsettings io.github.kolunmi.Bazaar "
                 "bazzite-portal org.kde.konsole org.kde.dolphin io.github.flattool.Ignition "
                 "8bitdo io.github.frostlinuxdev.Nadare")
    panel = ("nothing-menu nothing-start-classic start-here-kde-symbolic jellyfin discord messenger krita code "
             "youtube-music antigravity transmission org.kde.spectacle nothing-gamepad nothing-bomb")
    assert set((favorites+" "+panel).split()) <= names
    # KDE landing page and workspace behavior both request preferences-desktop.
    assert 'preferences-system' not in names
    categories = icon_dir/'scalable/categories'
    sidebar = 'preferences-desktop preferences-online-accounts ktip network-connect system-run system-log-out tools-report-bug'.split()
    symbols = [(categories/f'{name}.svg').read_text() for name in sidebar]
    assert len(set(symbols)) == len(sidebar)
    assert all('stroke="#f5f6fa"' in svg and 'viewBox="0 0 20 20"' in svg for svg in symbols)
    modules = 'mouse keyboard sound display accessibility wallpaper font animations activities locale feedback'.split()
    assert len({(categories/f'preferences-desktop-{m}.svg').read_bytes() for m in modules}) == len(modules)
    app_icons = icon_dir/'scalable/apps'
    assert len({p.read_bytes() for p in app_icons.glob('*.svg')}) == 135
    hub = json.loads((icon_dir/'flathub.json').read_text())
    assert len(hub) == len(set(hub.values())) == 36
    launcher = SHARE/'plasma/plasmoids/org.nothinginspired.start/contents'
    for app, alias in hub.items():
        art = (app_icons/(app+'.svg')).read_text()
        assert art == (app_icons/(alias+'.svg')).read_text() == (launcher/'images'/(alias+'.svg')).read_text()
        blue = (launcher/'active'/(alias+'.svg')).read_text()
        assert '#1765d0' in blue and blue.split('/>',1)[1] == art.split('/>',1)[1]
    assert not list(app_icons.glob('steam_icon_[1-9]*.svg'))
    assert not (app_icons/'silver-palace.svg').exists()
    assert icon_config['Icon Theme']['Inherits'].split(',')[0] == 'NothingGameArt'
    for icon in app_icons.glob('*.svg'):
        root = ET.parse(icon).getroot()
        assert root[0].get('fill-opacity') == '0.52', icon
        if icon.stem == 'nothing-menu':
            assert len(root) == 10 and all(element.get('fill') == '#ffffff' for element in root[1:])
        if icon.stem == 'nothing-start-classic':
            assert len(root) == 5
            assert all(p.tag.endswith('rect') and p.get('fill') == '#ffffff' for p in root[1:])
            assert {(int(p.get('x')), int(p.get('y'))) for p in root[1:]} == {(14,14),(14,34),(34,14),(34,34)}
    assert (app_icons/'nothing-start-classic.svg').read_bytes() == (app_icons/'start-here-kde-symbolic.svg').read_bytes()
    assert settings(STYLE/'plasmarc').getboolean('BlurBehindEffect', 'enabled')
    for subdir in ('', 'translucent', 'solid', 'opaque'):
        frame = ET.parse(STYLE/subdir/'widgets/panel-background.svg')
        for role in ('center','floating-center'):
            rect = frame.find(f".//*[@id='{role}']")[0]
            assert rect.get('fill-opacity') == ('1' if subdir in ('solid','opaque') else "0.58")
    for subdir in ('', 'translucent', 'solid', 'opaque'):
        for element,alpha in [('dialogs/background',0.55),('widgets/background',0.56),('widgets/tooltip',0.74),('widgets/notification',0.55)]:
            surface = ET.parse(STYLE/subdir/(element+'.svg'))
            center = surface.find(".//*[@id='center']")[0]
            assert float(center.get('fill-opacity')) == (1 if subdir in ('solid','opaque') else alpha)
    controls = SHARE/"plasma/plasmoids/org.nothinginspired.controls/contents/ui"
    for component in ("Dashboard.qml", "Tile.qml", "main.qml", "ControlCenter.qml", "Level.qml", "Glyph.qml", "SwitchTile.qml", "Music.qml", "Bluetooth.qml", "Wireless.qml", "Brightness.qml", "Quiet.qml", "Sound.qml"):
        assert (controls/component).is_file()
    fonts = SHARE/"fonts/NothingGeist"
    assert (fonts/"OFL.txt").is_file()
    for weight in ("Regular", "Medium", "SemiBold"):
        assert (fonts/f"Geist-{weight}.ttf").read_bytes()[:4] == bytes([0,1,0,0])
    start = SHARE/'plasma/plasmoids/org.nothinginspired.start'
    assert 'org.kde.plasma.launchermenu' in json.loads((start/'metadata.json').read_text())['X-Plasma-Provides']
    ET.parse(start/'contents/config/main.xml')
    assert all((start/f'contents/images/{key}.png').is_file() for key in
               ['bazzite-portal','8bitdo','search','power','restart','sleep','more','lock','logout','switch'])
    subprocess.run(['node', ROOT/'tests/widgets.mjs'],check=True)
    subprocess.run([sys.executable, '-B', ROOT/'tests/settings.py'], check=True)
    script = SHARE/'kwin/scripts/nothingglass'
    assert json.loads((script/'metadata.json').read_text())['KPackageStructure']=='KWin/Script'
    subprocess.run(['node', ROOT/'tests/glass.mjs'],check=True)
    subprocess.run(['node', ROOT/'tests/preview.mjs'],check=True)
    subprocess.run(['python3', ROOT/'tests/lucent.py'],check=True)
    frames = {'top','bottom','right','left','topleft','topright','bottomleft','bottomright','center'}
    for svg in SHARE.rglob('*.svg'):
        tree = ET.parse(svg)
        ids = [e.get('id') for e in tree.iter() if e.get('id')]
        assert len(set(ids)) == len(ids), svg
        if STYLE in svg.parents:
            prefixes = ['header-','footer-'] if svg.stem == 'plasmoidheading' else ['', 'mask-']
            if svg.stem == "tasks":
                prefixes = [side + state + "-" for side in ("", "north-", "west-", "east-")
                            for state in ("focus", "normal", "minimized", "attention", "hover", "progress")]
                assert tree.find(".//{*}circle") is None, "Unexpected task indicator dot"
            if svg.stem == 'panel-background':
                prefixes.extend(['floating-', 'floating-mask-'])
            for prefix in prefixes:
                assert {prefix+name for name in frames}.issubset(ids), svg
    print('Package metadata, color schemes, wallpaper sizes and SVG assets passed.')


def check_network_fix():
    with TemporaryDirectory() as tmp:
        base = Path(tmp)
        data = base/'user data'
        state = base/'user state'
        env = dict(os.environ, HOME=tmp, XDG_DATA_HOME=str(data), XDG_STATE_HOME=str(state))
        def repair(error=False):
            r = subprocess.run(['bash',ROOT/'fix-network-icon.sh'], env=env, cwd=tmp,
                               capture_output=True, text=True)
            assert bool(r.returncode) == error, (r.stdout,r.stderr)
        repair(error=True)
        theme = data/'icons/NothingMono'
        places = theme/'scalable/places'
        places.mkdir(parents=True)
        (theme/'index.theme').write_bytes((SHARE/'icons/NothingMono/index.theme').read_bytes())
        # The former alias was byte-identical to this Dolphin globe.
        globe = (SHARE/'icons/NothingMono/scalable/places/network-workgroup.svg').read_bytes()
        untouched = places/'network-workgroup.svg'
        untouched.write_bytes(globe)
        alias = places/'network.svg'
        alias.symlink_to(untouched)
        repair(error=True)
        assert alias.is_symlink() and untouched.read_bytes() == globe
        alias.unlink()
        alias.write_bytes(b'local edits')
        repair(error=True)
        assert alias.read_bytes() == b'local edits'
        alias.write_bytes(globe)
        repair()
        assert not alias.exists()
        repair()
        backups = list(state.rglob('network.svg'))
        assert len(backups) == 1 and backups[0].read_bytes() == globe
        assert untouched.read_bytes() == globe
        print('Network fix, backup, repeat run, symlink and local edits passed.')


def check_install():
    with TemporaryDirectory() as tmp:
        base = Path(tmp)
        data = base/'user data'
        state = base/'user state'
        env = dict(os.environ, HOME=tmp, XDG_DATA_HOME=str(data), XDG_STATE_HOME=str(state),
                   XDG_DATA_DIRS=str(base/'system'), XDG_CONFIG_HOME=str(base/'config'),
                   XDG_CACHE_HOME=str(base/'cache'), DBUS_SESSION_BUS_ADDRESS='disabled')
        def run(*args, error=False):
            r = subprocess.run(['bash',ROOT/'install.sh',*args], env=env,
                               cwd=tmp, capture_output=True, text=True)
            assert bool(r.returncode) == error, (args,r.stdout,r.stderr)
            return r.stdout
        assert len(run('--dry-run').splitlines()) == 18
        assert not data.exists()
        probe = data/'plasma/look-and-feel'/LOOK.name
        probe.mkdir(parents=True)
        changed = probe/'custom.txt'
        changed.write_text('keep me')
        run('--install',error=True)
        assert not (data/'color-schemes').exists()
        assert changed.read_text() == 'keep me'
        changed.unlink()
        probe.rmdir()
        probe.symlink_to(base)
        run('--install',error=True)
        probe.unlink()
        old = os.environ.get('NOTHING_TEST_OLD_SHARE')
        if old:
            import shutil
            shutil.copytree(old, data, dirs_exist_ok=True)
            assert 'Old version backup' in run('--install')
            assert len(list((state/'nothing-inspired').glob('before-0.7.0.*'))) == 1
        else:
            run('--install')
        fonts = data/'fonts/NothingGeist'
        cache = fonts/'.uuid'
        cache.write_text('leave me')
        run('--dry-run')
        regular = fonts/'Geist-Regular.ttf'
        original = regular.read_bytes()
        regular.unlink()
        run('--install')
        assert regular.read_bytes() == original
        regular.write_bytes(b'local font')
        run('--dry-run', error=True)
        run('--repair')
        assert regular.read_bytes() == original
        assert any(p.read_bytes() == b'local font' for p in state.rglob(regular.name))
        assert cache.read_text() == 'leave me'
        regular.unlink()
        regular.symlink_to(cache)
        run('--repair', error=True)
        regular.unlink()
        regular.write_bytes(original)
        assert not (data/'icons/NothingMono/scalable/places/network.svg').exists()
        assert 'Installed ' not in run('--install')
        for src in SHARE.rglob('*'):
            if src.is_file():
                assert (data/src.relative_to(SHARE)).read_bytes() == src.read_bytes()
        # Exercise the actual JS with isolated Plasma, filesystem and command stubs.
        commands = base/'bin'
        commands.mkdir()
        def stub(name, script):
            exe = commands/name
            exe.write_text(script)
            exe.chmod(0o755)
        for name in ['plasma-apply-lookandfeel','plasma-apply-wallpaperimage','plasma-apply-desktoptheme']:
            stub(name,'#!/bin/sh\nprintf "%s\\n" "$@" >> "$HOME/calls"\n')
        stub('plasma-changeicons','#!/bin/sh\nprintf "%s" "$1" > "$HOME/theme"\n')
        stub('kreadconfig6','''#!/bin/sh
case "$*" in
   *WindowMode*) if test -f "$HOME/windowmode"; then cat "$HOME/windowmode"; else echo previous; fi;;
   *BlurStrength*) if test -f "$HOME/strength"; then cat "$HOME/strength"; else echo 15; fi;;
   *ksplashrc*) if test -f "$HOME/$6"; then cat "$HOME/$6"; else echo Breeze; fi;;
   *blurEnabled*) if test -f "$HOME/blur"; then cat "$HOME/blur"; else echo false; fi;;
   *nothingglassEnabled*) if test -f "$HOME/glass"; then cat "$HOME/glass"; else echo false; fi;;
   *) cat "$HOME/theme";;
esac
''')
        stub('kwriteconfig6','''#!/bin/sh
if test "$6" = WindowMode; then printf "%s" "$7" > "$HOME/windowmode"; exit 0; fi
if test "$6" = BlurStrength; then printf "%s" "$7" > "$HOME/strength"; exit 0; fi
if test "$2" = ksplashrc; then printf "%s" "$7" > "$HOME/$6"; exit 0; fi
if test "$6" = blurEnabled; then printf "%s" "$7" > "$HOME/blur"; exit 0; fi
test "$2" = kwinrc && test "$6" = nothingglassEnabled || exit 1
printf "%s" "$9" > "$HOME/glass"
''')
        stub('kbuildsycoca6','#!/bin/sh\ntest "$1" = --noincremental\n')
        stub('qdbus6','''#!/usr/bin/env node
if (process.argv[2]==='org.kde.KWin') {
  if(process.argv[4] !== 'org.kde.KWin.reconfigure') throw Error('wrong KWin call');
  process.exit(0);
}
const fs=require('fs'), vm=require('vm'), path=process.env.HOME+'/button';
const a={id:8,type:'org.kde.plasma.kickoff',readConfig:()=>fs.readFileSync(path,'utf8'),
  writeConfig:(k,v)=>{
    if(k!=='icon'||a.currentConfigGroup[0]!=='General') throw Error('wrong key');
    fs.writeFileSync(path,v)
  }, reloadConfig(){}};
const widgets=[a,{type:'org.kde.plasma.icontasks', id:12}];
function indexed(w) {
  Object.defineProperty(w,'index',{get(){return widgets.indexOf(w)},set(i){
    widgets.splice(widgets.indexOf(w),1); widgets.splice(i,0,w);
  }});
  return w;
}
widgets.forEach(indexed);
const p=[{location:'top',id:1,widgets:()=>[{type:a.type,id:7}]},
         {location:'bottom',id:2,widgets:()=>widgets,addWidget:type=>{const w=indexed({type}); widgets.push(w); return w}}];
if (process.argv[4]!=='org.kde.PlasmaShell.evaluateScript') throw Error('wrong call');
vm.runInNewContext(process.argv.at(-1),{panels:()=>p,screenGeometry:()=>({width:3440}),print:console.log});
''')
        env.update(PATH=str(commands)+os.pathsep+env['PATH'])
        (base/'theme').write_text('breeze-dark')
        (base/'button').write_text('/usr/share/bazzite-logo.svg')
        apps = data/'applications'
        system = base/'system/applications'
        system.mkdir(parents=True)
        apps.mkdir()
        def desktop(name):
            return ('[Desktop Entry]\r\nType=Application\r\nName='+name+
                    '\r\nIcon=/opt/color.png\r\nIcon[pl]=colorful\r\nExec=example %U\r\n'
                    '[Desktop Action Test]\r\nIcon=other\r\nExec=example --test\r\n').encode()
        originals = {'wine/Programs/Tools/pad.desktop':('8bitdo Ultimate Software','8bitdo'),
                     'game42.desktop':('YouTube Music','youtube-music'),
                     'nad.desktop':('Nadare','nadare')}
        for file,(name,_) in originals.items():
            (apps/file).parent.mkdir(parents=True,exist_ok=True)
            (apps/file).write_bytes(desktop(name))
        (system/'portal.desktop').write_bytes(desktop('Bazzite Portal'))
        (apps/'untouched.desktop').write_bytes(desktop('Steam Game 42'))
        (apps/'linked.desktop').symlink_to(system/'portal.desktop')
        button = base/'button'
        for _ in range(2):
            run('--glass')
            assert (base/'windowmode').read_text() == 'fallback'
            assert (base/'Theme').read_text() == (base/'Engine').read_text() == 'None'
            assert (base/"strength").read_text() == "11"
            assert (base/'blur').read_text() == 'true'
            assert (base/'glass').read_text() == 'true'
            assert (base/'theme').read_text() == 'breeze-dark'
            assert button.read_text() == '/usr/share/bazzite-logo.svg'
            assert not (apps/'portal.desktop').exists()
            assert (base/'calls').read_text().splitlines() == ['NothingInspired']
            (base/'calls').unlink()
        run('--no-glass')
        assert (base/'windowmode').read_text() == 'previous'
        assert (base/'Theme').read_text() == 'Breeze'
        assert (base/"strength").read_text() == "15"
        assert (base/'blur').read_text() == 'false'
        assert (base/'glass').read_text() == 'false'
        classic = str(data/'icons/NothingMono/scalable/apps/nothing-start-classic.svg')
        dots = str(data/'icons/NothingMono/scalable/apps/nothing-menu.svg')
        for mode,expected in [('--start-classic',classic),('--start-classic',classic),
                              ('--start-dots',dots),('--start-classic',classic)]:
            run(mode)
            assert button.read_text() == expected
            assert not (base/'calls').exists()
            assert (base/'theme').read_text() == 'breeze-dark'
            assert not (apps/'portal.desktop').exists()
            for file,(name,_) in originals.items():
                assert (apps/file).read_bytes() == desktop(name)
        run('--restore-icons')
        assert button.read_text() == '/usr/share/bazzite-logo.svg'
        for _ in range(2):
            run('--fix')
            assert (base/'calls').read_text().splitlines() == ['NothingInspired']
            (base/'calls').unlink()
            assert (base/'theme').read_text() == 'NothingMono'
            assert (base/'button').read_text() == 'nothing-start-classic'
            for file,(name,icon) in originals.items():
                target = str(data/'icons/NothingMono/scalable/apps'/(icon+'.svg')).encode()
                expected = desktop(name).replace(b'/opt/color.png',target).replace(b'colorful',target)
                assert (apps/file).read_bytes() == expected
            assert b'bazzite-portal.svg' in (apps/'portal.desktop').read_bytes()
            assert (system/'portal.desktop').read_bytes() == desktop('Bazzite Portal')
            assert (apps/'untouched.desktop').read_bytes() == desktop('Steam Game 42')
            assert (apps/'linked.desktop').is_symlink()
        # Migrate the former icon name without replacing its existing restore record.
        button.write_text('nothing-menu')
        run('--start-classic')
        assert button.read_text() == classic
        assert not (base/'calls').exists()
        assert (base/'theme').read_text() == 'NothingMono'
        assert (apps/'portal.desktop').exists()
        run('--restore-icons')
        assert button.read_text() == '/usr/share/bazzite-logo.svg'
        for mode,size in [('--apply','3440x1440'),('--apply-16x9','2560x1440')]:
            run(mode)
            assert (base/'calls').read_text().splitlines() == [
                '-a',LOOK.name,str(data/f'wallpapers/NothingOrbit/contents/images/{size}.png')]
            (base/'calls').unlink()
        run('--restore-icons')
        assert (base/'theme').read_text() == 'breeze-dark'
        assert (base/'button').read_text() == '/usr/share/bazzite-logo.svg'
        for file,(name,_) in originals.items():
            assert (apps/file).read_bytes() == desktop(name)
        assert not (apps/'portal.desktop').exists()
        run('--fix')
        after = (apps/'nad.desktop').read_bytes()
        (apps/'nad.desktop').write_bytes(after+b'# custom\n')
        run('--restore-icons',error=True)
        assert (apps/'nad.desktop').read_bytes() == after+b'# custom\n'
        (apps/'nad.desktop').write_bytes(after)
        run('--restore-icons')
        assert 'Lucent panel configured.' in run()
        assert not (data/'nothing-inspired/Midnight-3440x1440.jpg').exists()
        assert 'Lucent panel configured.' in run('--preview')
        assert (data/'nothing-inspired/Midnight-3440x1440.jpg').read_bytes() == (ROOT/'docs/Midnight.jpg').read_bytes()
        assert (base/'Engine').read_text() == 'None'
        assert not (probe/'contents/splash/Splash.qml').exists()
        run('--restore-icons')
        changed.write_text('keep me')
        run('--uninstall',error=True)
        assert (data/'color-schemes/NothingRed.colors').exists()
        changed.unlink()
        run('--uninstall')
        assert cache.read_text() == 'leave me'
        assert not regular.exists()
        assert not probe.exists()
        assert (base/'glass').read_text() == 'false'
        assert len(list(state.rglob('NothingRed.colors'))) == 1
        run('--uninstall')
        run('--not-an-option',error=True)
        print('Install, conflict, symlink, re-run, mock Plasma JS, shortcut overrides and restore passed.')


if __name__ == '__main__':
    validate_assets()
    check_network_fix()
    check_install()
