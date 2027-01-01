// MIT. No polling, network calls or changes to unrelated windows.
(function () {
    "use strict";
    const eligible = /^(org\.kde\.)?(dolphin|systemsettings[56]?)(\.desktop)?$/i;
    function applyGlass(w) {
        if (!w || !w.normalWindow || w.dialog || w.popupWindow || w.fullScreen || w.specialWindow) return;
        const ids = [w.desktopFileName, w.resourceClass, w.resourceName];
        const match = ids.map(id => eligible.exec(String(id || ""))).find(Boolean);
        if (!match || !(w.opacity >= 0.999)) return;
        // Kvantum paints Dolphin directly. Qt Quick settings pages can stay opaque.
        const kvantum = readConfig("WindowMode", "fallback") === "kvantum";
        if (kvantum && match[2].toLowerCase() === "dolphin") return;
        w.opacity = kvantum ? 0.84 : 0.78;
    }
    workspace.windowAdded.connect(applyGlass);
    const windows = workspace.stackingOrder || [];
    for (let i = 0; i < windows.length; i++) applyGlass(windows[i]);
})();
