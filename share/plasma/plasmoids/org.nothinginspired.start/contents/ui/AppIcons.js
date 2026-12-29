.pragma library

// Local overrides only affect the new menu. Keep the system icon for unknown apps.
const names = {
    "firefox": "firefox", "mozilla firefox": "firefox", "firefox web browser": "firefox",
    "steam": "steam", "lutris": "lutris", "system settings": "systemsettings",
    "ustawienia systemowe": "systemsettings", "bazaar": "bazaar",
    "bazzite portal": "bazzite-portal", "konsole": "konsole", "konsola": "konsole",
    "dolphin": "dolphin", "ignition": "ignition", "nadare": "nadare",
    "nadare launcher": "nadare", "silver palace": "silver-palace",
    "silver palace (nadare)": "silver-palace", "8bitdo": "8bitdo",
    "krita": "krita", "transmission": "transmission", "messenger": "messenger",
    "youtube music": "youtube-music", "pear desktop": "youtube-music",
    "google antigravity": "antigravity", "antigravity": "antigravity",
    "visual studio code": "code", "discord": "discord", "jellyfin": "jellyfin"
}
function resolve(label) {
    const name = label.trim().toLowerCase().replace(/\s+/g," ")
    if (/^8bitdo ultimate software( v?[0-9.]+)?(\.exe)?$/.test(name)) return "8bitdo"
    return Object.prototype.hasOwnProperty.call(names,name) ? names[name] : ""
}
function normalized(text) {
    return text.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/ł/g,"l")
}
