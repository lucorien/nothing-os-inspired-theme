// Author the monochrome application glyphs separately from their dark translucent discs.
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
const root = fileURLToPath(new URL('../share/icons/NothingMono/',import.meta.url))
const dir = root+'scalable/apps/'
const bg = '#111113', fg='#ffffff'
const fill = (d, color=fg) => '<path fill="'+color+'" d="'+d+'"/>'
const line = (d,w=4,color=fg) => '<path stroke-width="'+w+'" stroke="'+color+'" fill="none" stroke-linejoin="round" stroke-linecap="round" d="'+d+'"/>'
const circle = (x,y,r,c=fg) => '<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'"/>'
const ring = (x,y,r,w=4,c=fg) => '<circle cx="'+x+'" cy="'+y+'" r="'+(r-w/2)+'" fill="none" stroke="'+c+'" stroke-width="'+w+'"/>'
let icons = {}
function make(keys,paths) {
  const names=keys.split(' ')
  const src='<svg xmlns="http://www.w3.org/2000/svg" height="64" width="64" viewBox="0 0 64 64">\n'+'<circle cx="32" cy="32" r="31" fill="#09090b" fill-opacity="0.52" stroke="#ffffff" stroke-opacity="0.08" stroke-width="0.8"/>'+'\n'+paths+'\n</svg>\n'
  for (const id of names) {
    if (Object.values(icons).flat().includes(id)) throw new Error('Duplicate alias: '+id)
    fs.writeFileSync(dir+id+'.svg',src)
  }
  icons[names[0]] = names
}
const dotgrid=Array.from({length:9},(_,i)=>circle(20+(i%3)*12,20+Math.floor(i/3)*12,4.1)).join('')
make('nothing-menu',dotgrid)
// Four 16-unit panes with a 4-unit cross, crisp at typical 32px panel size.
const panes = [14,34].flatMap(y=>[14,34].map(x=>
    '<rect x="'+x+'" y="'+y+'" width="16" height="16" rx="2" fill="#ffffff"/>')).join('')
make('nothing-start-classic start-here-kde start-here start-here-kde-symbolic start-here-kde-plasma start-here-symbolic start-here-bazzite bazzite-logo bazzite-logo-symbolic bazzite-logo-icon bazzite-symbolic distributor-logo-bazzite start-here-bazzite-symbolic',panes)
make('org.kde.dolphin dolphin system-file-manager org.kde.dolphin-symbolic',
  fill('M13 21Q13 17 17 17H27L32 22H47Q51 22 51 26V28H13Z')+
  fill('M13 31H51V43Q51 47 47 47H17Q13 47 13 43Z')+
  line('M37 38H44',3,bg))
make('firefox firefox-bin firefox-esr firefox-nightly org.mozilla.firefox org.mozilla.Firefox firefox-developer-edition firefox-wayland firefox-beta firefox-branding org.mozilla.firefox-beta Firefox',
  fill('M19 18L25 22Q28 21 32 22L28 26L33 29L28 32Q24 31 24 35C25 42 39 42 40 33C41 26 31 24 36 11C39 19 52 21 51 35A19 19 0 0 1 13 33Q13 27 18 23Z')+
  fill('M28 34C31 31 35 32 37 34C34 38 30 38 28 34Z'))
make('steam steam-native steam-launcher steam-runtime com.valvesoftware.Steam steam_icon_0 steam-client Steam',
  fill('M23 33L29 24Q30 34 39 35L32 41Q31 34 23 33Z')+ring(40,24,11,3.5)+circle(40,24,5.5)+ring(24,41,8.25,2.4)+line('M10 35L24 41',6))
make('lutris net.lutris.Lutris lutris-client Lutris',
  fill('M14 37Q14 25 24 22Q25 16 31 17L35 20Q44 19 49 25L50 31Q49 34 44 34H38L33 38Q36 43 46 41C41 51 21 52 15 42L11 46L10 37Z')+
  circle(38,26,2,bg)+circle(49,27,2.8,bg)+line('M28 24Q22 28 26 32',2.7,bg))
make('io.github.kolunmi.Bazaar io.github.kolunmi.bazaar bazaar org.gnome.Bazaar Bazaar',
  line('M17 33V47H47V33M29 47V38H35V47',3.6)+
  fill('M12 28L17 16H47L52 28Q51 34 45 32Q43 32 42 29Q37 36 32 29Q27 36 22 29Q16 36 12 28Z')+
  line('M25 17L22 28M32 17V28M39 17L42 28',2.6,bg))
make('jellyfin jellyfin-media-player jellyfinmediaplayer com.github.iwalton3.jellyfin-media-player org.jellyfin.JellyfinDesktop org.jellyfin.JellyfinMediaPlayer org.jellyfin.jellyfinmediaplayer jellyfin-desktop Jellyfin org.jellyfin.JellyfinDesktop.Devel com.github.iwalton3.JellyfinMediaPlayer',
  line('M29 17Q32 12 35 17Q45 32 50 44Q51 48 46 48Q32 50 18 48Q13 48 14 44Q19 32 29 17Z',4.2)+fill('M32 26Q36 31 39 40H25Q28 31 32 26Z'))
make('discord Discord discord-canary discord-ptb com.discordapp.Discord com.discordapp.DiscordCanary com.discordapp.DiscordPTB vesktop dev.vencord.Vesktop discord-development com.discordapp.Discord.Devel',
  fill('M18 21Q23 18 27 18L29 21H35L37 18Q41 18 46 21Q52 30 52 42Q48 46 41 47L38 43Q43 42 45 39Q32 45 19 39Q21 42 26 43L23 47Q16 46 12 42Q12 30 18 21Z')+
  circle(25,33,3.7,bg)+circle(39,33,3.7,bg))
make('messenger facebook-messenger com.facebook.Messenger Caprine caprine com.sindresorhus.Caprine Messenger messenger-desktop com.facebook.MessengerDesktop',
  fill('M32 14C8 14 9 37 18 43V51L26 47C54 54 62 14 32 14Z')+fill('M19 37L30 25L36 30L45 25L34 38L28 33Z',bg))
make('krita org.kde.krita',
  line('M48 31A16 16 0 1 1 33 16',3.4)+fill('M23 41Q26 39 26 35Q27 30 32 32Q37 35 32 39Q30 41 23 41Z')+
  fill('M32 29L48 13Q53 10 51 15L37 33Z'))
make('code code-oss vscode visual-studio-code vscode-insiders com.visualstudio.code com.visualstudio.code-oss com.vscodium.codium codium vscode-bin visual-studio-code-bin code-url-handler com.visualstudio.code.insiders',
  fill('M13 23L18 19L29 27L43 14L51 17V47L43 50L29 37L18 45L13 41L23 32Z')+fill('M34 32L43 25V39Z',bg))
make('youtube-music youtube-music-desktop-app com.github.th_ch.youtube-music io.github.th_ch.youtube_music com.github.th_ch.youtube_music app.ytmdesktop.ytmdesktop io.github.pear-desktop.pear-desktop pear-desktop youtube-music-desktop youtube_music youtube-music-app io.github.th_ch.youtube-music io.github.pear-desktop.pear_desktop com.github.pear-desktop.pear-desktop app.ytmdesktop.YTMusic YouTubeMusic',
  ring(32,32,19,3.5)+fill('M27 22L42 32L27 42Z'))
make('transmission transmission-qt transmission-gtk com.transmissionbt.Transmission transmission-client transmission-qt5 transmission-qt6 org.transmissionbt.Transmission com.transmissionbt.TransmissionQt',
  line('M15 37V46H49V37M32 15V37M23 28L32 37L41 28',4.5))
make('io.github.frostlinuxdev.Nadare nadare Nadare nadare-launcher io.github.frostlinuxdev.nadare nadare-app',
  Array.from({length:6},(_,i)=>'<g transform="rotate('+(i*60)+' 32 32)">'+line('M32 32V13M26 17L32 23L38 17',3.5)+'</g>').join(''))
make('systemsettings systemsettings5 systemsettings6 org.kde.systemsettings preferences-system preferences-desktop org.kde.SystemSettings systemsettings6-symbolic',line('M15 22H49M15 42H49',3.8)+ring(39,22,7.3,4)+ring(25,42,7.3,4))
make('org.kde.konsole konsole utilities-terminal org.gnome.Console org.gnome.Ptyxis com.raggesilver.BlackBox Alacritty kitty com.mitchellh.ghostty org.kde.konsole-symbolic ptyxis org.gnome.Terminal',line('M18 20L30 32L18 44M33 44H47',4.6))
make('bazzite-portal io.github.ublue_os.yafti_gtk BazzitePortal yafti bazzite-portal-gtk io.github.ublue_os.bazzite-portal io.github.ublue_os.BazzitePortal bazziteportal bazzite-portal-logo yafti-gtk bazzite-yafti org.bazzite.portal io.github.ublue_os.yafti',
  line('M13 37C13 30 31 28 41 30Q54 32 50 39C45 47 10 46 13 37Z',3.6)+line('M32 15V35M24 27L32 35L40 27',4)+line('M18 45Q32 52 46 45',3))
make('ignition io.github.flattool.Ignition io.github.flattool.ignition Ignition',fill('M32 50C13 50 13 31 24 21Q22 30 28 30Q36 24 31 12C40 15 45 23 42 31Q46 30 47 25C54 41 43 50 32 50Z')+fill('M32 47Q21 42 34 31Q33 35 38 39Q41 46 32 47Z',bg))
function dots(rows,pitch=3.35){
  return rows.map((row,y)=>row.split('').map((bit,x)=>bit==='1' ?
      circle(32+(x-(row.length-1)/2)*pitch,32+(y-(rows.length-1)/2)*pitch, pitch*0.425) : '').join('')).join('')
}
make('8bitdo 8bitdo-ultimate-software 8bitdo-ultimate 8BitDo 8BitDoUltimateSoftware 8bitdo-ultimate-software-v2 8bitdo-ultimate-software-2 8bitdo-ultimate-software-v2-linux nothing-gamepad',
  dots(['0000000010000','0000000100000','0011101111100','0111111111110','1110111110111','1100011101011','1110111110111','1111111111111','1111000001111','1110000000111','1100000000011']))
make('silver-palace SilverPalace Silver-Palace silver_palace silverpalace nadare-silver-palace nadare-silver_palace io.github.frostlinuxdev.Nadare.silver-palace',
  fill('M32 10L37 29L46 20L43 44H21L18 20L27 29Z')+line('M21 50H43',3.6)+fill('M32 28L36 36L32 41L28 36Z',bg)+circle(17,15,2)+circle(47,15,2))
make('nothing-bomb',dots(['0000000001100','0000000010010','0000000100001','0000011110000','0000111111000','0001111111100','0011101111110','0011011111110','0011011111110','0011111111110','0001111111100','0000111111000','0000011110000'],3.2))
make('audiotube org.kde.audiotube org.kde.AudioTube',ring(32,32,19,3.8)+fill('M27 21L42 32L27 43Z'))
make('appimagelauncher appimagekit appimage appimagelaunchersettings',line('M15 46L29 17Q32 12 35 17L49 46M21 35H43',4.5))
make('spotify com.spotify.Client',circle(32,32,18.75)+line('M19 27Q32 22 45 29M21 34Q33 30 43 36M23 41Q32 38 40 42',3.6,bg))
make('telegram telegram-desktop org.telegram.desktop Telegram',fill('M13 30L48 16Q51 15 50 19L44 46Q43 49 40 47L29 39Q27 38 29 36L41 25L24 35Q23 36 20 35L13 33Q10 32 13 30Z'))
make('org.kde.kate kate org.kde.kwrite kwrite',line('M39 16L48 25L27 46L16 48L18 37ZM33 22L42 31',4))
make('org.kde.spectacle spectacle accessories-screenshot-tool',line('M13 24V15H22M42 15H51V24M51 40V49H42M22 49H13V40',4)+ring(32,32,11,4))
make('org.videolan.VLC vlc',fill('M29 13H35L46 44H51V49H13V44H18Z')+line('M26 25H38M23 35H41',4,bg))
make('org.kde.gwenview gwenview',line('M15 18H49V46H15ZM15 42L26 30L33 37L37 33L49 45',3.5)+circle(39,26,3.75))
make('org.kde.discover plasma-discover',line('M17 26H47L49 47H15ZM24 26V22A8 8 0 0 1 40 22V26',3.8)+circle(32,36,4))
make('org.kde.ark ark',line('M15 16H49V24H15ZM17 26V47H47V26M28 33H36',3.7))
make('obs com.obsproject.Studio obs-studio',ring(32,32,19,3)+Array.from({length:3},(_,i)=>'<g transform="rotate('+(i*120)+' 32 32)">'+fill('M21 29A11 11 0 0 1 39 22Q29 19 29 31Q26 36 21 29Z')+'</g>').join(''))
make('google-chrome io.github.ungoogled_software.ungoogled_chromium chromium chromium-browser org.chromium.Chromium com.google.Chrome',ring(32,32,19,3.5)+ring(32,32,8.4,3.5)+line('M32 25H47M25 35L17 22M38 36L30 49',3.3))
make('brave-browser com.brave.Browser brave',line('M15 22L21 15L29 17H35L43 15L49 22L46 40L32 50L18 40ZM23 26L29 29L27 35L32 39L37 35L35 29L41 26',3.5))
make('com.heroicgameslauncher.hgl heroic Heroic',line('M16 17L18 39L32 49L46 39L48 17M25 19V35M39 19V35M25 27H39',3.8))
make('org.keepassxc.KeePassXC keepassxc',ring(39,25,11,4.2)+line('M31 33L16 48M21 43L25 47M26 38L30 42',4))
make('antigravity antigravity-ide antigravity-url-handler google-antigravity com.google.Antigravity antigravity2',
  fill('M12 48Q18 41 22 25Q25 14 32 14Q39 14 42 25Q46 41 52 48Q42 47 37 34Q32 21 27 34Q22 47 12 48Z'))

// Additional Bazzite, Plasma, Flatpak and Steam icons. Coordinates use the 64px grid above.
const glyph=(id,d,extra='')=>make(id,line(d,3.6)+extra)
const box3d='M32 13L50 22V42L32 51L14 42V22ZM14 22L32 31L50 22M32 31V51'
const screen='M13 17H51V42H13ZM32 42V49M23 49H41'
const book='M32 21Q23 15 13 18V45Q24 42 32 48Q40 42 51 45V18Q41 15 32 21V48'
const gear=(r,n)=>Array.from({length:n},(_,i)=>'<g transform="rotate('+i*360/n+' 32 32)">'+line('M32 13V'+r,4)+'</g>').join('')
glyph('bazzite-documentation',book+'M19 26L26 28M19 33L26 35')
glyph('bbrew','M15 25H43V37Q43 48 32 48H26Q15 48 15 37ZM43 28H47Q56 28 51 37L43 40M23 18L25 13M34 18L36 13')
glyph('discourse','M14 49V32A18 18 0 1 1 32 50Z',fill('M22 42L24 36A10 10 0 1 1 29 41Z'))
glyph('kde-build','M24 23L14 32L24 41M40 23L50 32L40 41M36 15L28 49')
glyph('waydroid','M21 13H43V51H21ZM24 31Q32 17 40 31ZM27 22L25 19M37 22L39 19M30 45H34')
glyph('btrfs-assistant','M14 22V43C14 52 50 52 50 43V22M14 32C14 41 50 41 50 32','<ellipse cx="32" cy="21" rx="18" ry="7" stroke="white" fill="none" stroke-width="3.6"/>')
glyph('media-flash','M17 50V25L28 14H47V50ZM29 22V29M36 22V29M41 22V29M25 42H39')
glyph('firewall-config','M13 19H51V46H13ZM13 28H51M13 37H51M32 19V28M32 37V46M23 28V37M41 28V37')
glyph('input-remapper','M12 20H52V44H12ZM23 37H41', [20,28,36,44].map(x=>circle(x,28,2.4)).join(''))
glyph('io.github.rfrench3.bazzite-updater','M15 28A18 18 0 1 1 17 42M14 15V28H26M32 22V41M25 34L32 41L39 34')
glyph('kvantum','M32 13L50 32L32 51L14 32ZM27 24V40M38 24L28 32L38 40')
glyph('org.gnome.DiskUtility','M16 14H48V50H16ZM30 34L42 23M23 44H27',ring(32,29,10,3))
glyph('filelight','M32 14V32H50A18 18 0 1 1 32 14ZM39 13V25H51Q49 15 39 13Z')
glyph('kdebugsettings','M23 24H41V39A9 9 0 0 1 23 39ZM26 23V18H38V23M20 26L15 21M44 26L49 21M14 33H21M43 33H50M16 46L21 41M43 41L48 46M32 31V45')
glyph('kdeconnect','M28 42H13V17H46V23M23 42V48M17 48H29M35 28H50V50H35Z',circle(42.5,44,1.8))
glyph('kfind','M37 37L49 49M22 28H34M28 22V34',ring(28,28,15))
glyph('help-browser','M26 26C26 16 43 20 38 29L32 35V36',ring(32,32,20)+circle(32,43,2.3))
glyph('hwinfo','M30 29H33V42M28 42H38',ring(32,32,20)+circle(32,22,2.6))
glyph('org.kde.kjournaldbrowser','M17 14H47V50H17ZM24 23H40M24 31H36M24 39H32')
glyph('kmenuedit','M23 19H48M23 31H38M23 43H30M36 48L38 41L47 32L52 37L43 46Z',[19,31,43].map(y=>circle(15,y,2.5)).join(''))
glyph('krdc',screen+'M21 30H43M28 24L21 30L28 36M36 24L43 30L36 36')
glyph('krfb',screen+'M28 35V24L39 30Z')
glyph('kwalletmanager','M48 24V18H19Q14 18 14 24V42Q14 47 19 47H48V24H15M49 30H37V40H49Z',circle(42,35,1.6))
glyph('utilities-system-monitor',screen+'M18 31H24L28 23L34 37L39 28L42 31H46')
glyph('preferences-desktop-emoticons','M23 37Q32 47 41 37',ring(32,32,20)+circle(25,27,2.4)+circle(39,27,2.4))
glyph('webapp-manager','M13 32H51M32 13Q14 32 32 51Q50 32 32 13',ring(32,32,20))
glyph('camp.nook.nookdesktop',book)
glyph('com.github.Matoking.protontricks','M24 14H40M28 14V27L15 47Q14 50 19 50H45Q50 50 49 47L36 27V14M23 37H41',circle(31,43,2))
glyph('com.github.tchx84.Flatseal','M32 13L49 20V32Q49 43 32 51Q15 43 15 32V20ZM23 32L30 39L42 25')
glyph('com.github.wwmm.easyeffects','M14 28V36M21 22V42M28 13V51M35 24V40M42 19V45M49 27V37')
glyph('com.steamgriddb.SGDBoop','M14 15H27V31H14ZM36 15H49V25H36ZM14 39H27V49H14ZM36 33H49V49H36Z')
glyph('com.vysp3r.ProtonPlus','M23 32H41M32 23V41',ring(32,32,20))
glyph('fr.handbrake.ghb','M25 24L18 15M32 23V12M39 24L46 15M21 31L38 47M43 31L26 47','<rect x="19" y="24" width="26" height="27" rx="10" stroke="white" stroke-width="3.5" fill="none"/>')
glyph('io.github.DenysMb.Kontainer',box3d)
glyph('io.github.TransmissionRemoteGtk','M16 28V45M24 33V40M32 23V48M40 33V40M48 28V45M23 18Q32 10 41 18')
glyph('io.github.flattool.Warehouse','M13 49V24L32 14L51 24V49ZM21 49V29H43V49M21 36H43M21 43H43')
glyph('io.github.ilya_zlobintsev.LACT','M14 45A19 19 0 1 1 50 45ZM32 36L43 24',circle(32,36,4))
glyph('io.github.nate_xyz.Paleta','M33 50A18 18 0 1 1 50 31Q50 37 41 36Q32 35 36 42Q40 49 33 50Z',[[22,29],[30,22],[41,26],[23,39]].map(([x,y])=>circle(x,y,2.6)).join(''))
glyph('io.github.prateekmedia.appimagepool','M15 40L30 14Q32 11 34 14L49 40ZM14 48H50M26 33H38')
glyph('io.github.rfrench3.scopebuddy-gui','M32 12V23M32 41V52M12 32H23M41 32H52',ring(32,32,16,3)+circle(32,32,3))
glyph('io.github.shonebinu.Glyph','M15 47L28 16L41 47M20 36H36M38 17H50M44 17V30')
glyph('io.github.zarestia_dev.rclone-manager','M21 41Q10 41 14 30Q15 26 21 25Q26 10 39 18Q44 21 44 26Q57 30 49 39L44 41M32 29V50M25 43L32 50L39 43')
glyph('moe.launcher.the-honkers-railway-launcher','M22 44L17 51M42 44L47 51M17 40V20Q17 14 23 14H41Q47 14 47 20V40Q47 44 43 44H21Q17 44 17 40ZM18 30H46M32 15V30',circle(24,37,2.6)+circle(40,37,2.6))
glyph('org.audacityteam.Audacity','M14 39V31A18 18 0 0 1 50 31V39M14 32H20V45H15ZM50 32H44V45H49ZM27 35V41M32 27V48M37 33V43')
glyph('org.blender.Blender','M13 40L28 25M15 25H38M25 14L43 26',ring(36,36,15,4.5)+circle(36,36,6))
glyph('org.fedoraproject.MediaWriter','M23 23H41V50H23ZM26 23V13H38V23M32 30V42M27 37L32 42L37 37')
glyph('org.gimp.GIMP','M14 29Q33 41 47 17Q54 46 32 46Q14 46 14 29ZM34 38L49 50',circle(20,27,4)+circle(35,31,3))
glyph('org.gnome.Firmware','M20 20H44V44H20ZM26 32H38M32 26V38',gear(18,8))
glyph('org.inkscape.Inkscape','M13 37L32 14L51 37L43 42H21ZM24 48H39M25 24L32 29L39 24')
glyph('org.kde.haruna','M16 19H48V45H16Z',fill('M27 24L41 32L27 40Z'))
glyph('org.kde.kcalc','M18 13H46V51H18ZM24 21H40M24 28H40', [25,32,39].map(x=>circle(x,35,2)+circle(x,43,2)).join(''))
glyph('org.kde.kdenlive','M14 16L36 32L14 48ZM27 16L49 32L27 48')
glyph('org.kde.okular',book,ring(38,28,8,3)+line('M43 33L49 39',3))
const documentOutline='M18 13H37L47 23V51H18ZM37 14V24H46'
for(const [id,path] of Object.entries({
 base:'M25 31H39V44H25ZM25 37H39',
 calc:'M25 30H40V44H25ZM32 30V44M25 37H40',
 draw:'M25 44L32 30L40 44Z',
 impress:'M25 30H40V40H25ZM32 40V45',
 math:'M39 30H26L33 37L26 44H39',
 writer:'M25 30H39M25 37H39M25 44H34'
}))make('org.libreoffice.LibreOffice.'+id,line(documentOutline,3.4)+line(path,2.5))
glyph('org.libreoffice.LibreOffice',documentOutline)
make('org.openrgb.OpenRGB',ring(32,23,11,3.6)+ring(23,39,11,3.6)+ring(41,39,11,3.6))
glyph('se.sjoerd.lockpicker','M17 29H47V50H17ZM24 29V21A9 9 0 0 1 42 21M32 37V43',circle(32,37,3))
glyph('steam_icon_1888160','M14 17L26 24H38L50 17L45 37L32 50L19 37ZM22 30L29 33M42 30L35 33M32 39V49')
make('steam_icon_2416450',circle(21,23,9)+circle(43,23,9)+circle(32,36,14)+circle(27,34,2.4,bg)+circle(37,34,2.4,bg)+circle(32,41,3,bg))
glyph('steam_icon_420530','M26 42C26 35 17 33 17 26A15 14 0 0 1 47 26C47 34 38 35 38 42ZM27 49H37M32 42V32L27 27M32 32L37 27')
glyph('steam_icon_5614660','M26 42V20L46 15V37M26 27L46 22',circle(20,43,6)+circle(40,38,6))
glyph('steam_icon_4115450','M16 48L27 37M20 30L34 44M26 36L40 17L51 13L46 25L30 39')
glyph('steam_icon_4078430','M13 43L32 14L51 43L32 35ZM24 47L20 51M40 47L44 51M32 43V50')
glyph('steam_icon_2154900','M19 48V40L14 33V24H21V18H28V15H36V18H44V22H50V35L43 42V48ZM21 24V31M28 18V29M36 18V29M44 21V31M20 40H44')
glyph('steam_icon_973760','M17 40L13 21L24 30L32 14L40 30L51 21L47 40ZM19 48H45')
console.log(Object.keys(icons).length,Object.values(icons).flat().length)
