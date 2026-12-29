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
make('bazzite-portal BazzitePortal yafti bazzite-portal-gtk io.github.ublue_os.bazzite-portal io.github.ublue_os.BazzitePortal bazziteportal bazzite-portal-logo yafti-gtk bazzite-yafti org.bazzite.portal io.github.ublue_os.yafti',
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
make('google-chrome chromium chromium-browser org.chromium.Chromium com.google.Chrome',ring(32,32,19,3.5)+ring(32,32,8.4,3.5)+line('M32 25H47M25 35L17 22M38 36L30 49',3.3))
make('brave-browser com.brave.Browser brave',line('M15 22L21 15L29 17H35L43 15L49 22L46 40L32 50L18 40ZM23 26L29 29L27 35L32 39L37 35L35 29L41 26',3.5))
make('com.heroicgameslauncher.hgl heroic Heroic',line('M16 17L18 39L32 49L46 39L48 17M25 19V35M39 19V35M25 27H39',3.8))
make('org.keepassxc.KeePassXC keepassxc',ring(39,25,11,4.2)+line('M31 33L16 48M21 43L25 47M26 38L30 42',4))
make('antigravity antigravity-ide antigravity-url-handler google-antigravity com.google.Antigravity antigravity2',
  fill('M12 48Q18 41 22 25Q25 14 32 14Q39 14 42 25Q46 41 52 48Q42 47 37 34Q32 21 27 34Q22 47 12 48Z'))
console.log(Object.keys(icons).length,Object.values(icons).flat().length)
