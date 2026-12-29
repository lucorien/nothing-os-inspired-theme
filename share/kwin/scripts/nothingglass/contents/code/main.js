// MIT. No polling, network calls or changes to unrelated windows.
(function () {
    "use strict";
    const eligible = /^(org\.kde\.)?(dolphin|systemsettings[56]?)(\.desktop)?$/i;
    function applyGlass(w) {
        if (!w || !w.normalWindow || w.dialog || w.popupWindow || w.fullScreen || w.specialWindow) return;
        if (![w.desktopFileName, w.resourceClass, w.resourceName].some(function (id) {
            return eligible.test(String(id || ""));
        })) return;
        // Respect existing transparency rules and avoid dimming a window twice.
        if (w.opacity >= 0.999) w.opacity = 0.86;
    }
    workspace.windowAdded.connect(applyGlass);
    const windows = workspace.stackingOrder || [];
    for (let i = 0; i < windows.length; i++) applyGlass(windows[i]);
})();
