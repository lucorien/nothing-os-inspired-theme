// Run through PlasmaShell.evaluateScript. Never remove widgets or duplicate launchers.
(function () {
    var candidates = panels().filter(function (p) { return String(p.location).toLowerCase() === "bottom"; });
    if (candidates.length !== 1) {
        print("Choose a single bottom panel or configure your panels manually.");
        return;
    }
    var panel = candidates[0];
    function find(types) {
        var items = panel.widgets();
        for (var i = 0; i < items.length; i++) {
            if (types.indexOf(items[i].type) >= 0) return items[i];
        }
        return null;
    }
    var start = "org.nothinginspired.start";
    var controls = "org.nothinginspired.controls";
    var other = find(["org.kde.plasma.kickoff", "org.kde.plasma.kicker", "org.kde.plasma.kickerdash"]);
    if (!find([start]) && !other) {
        var button = panel.addWidget(start);
        if (button) button.index = 0;
    }
    if (!find([controls])) {
        var tray = find(["org.kde.plasma.systemtray"]) || find(["org.kde.plasma.digitalclock"]);
        var pos = tray ? tray.index : -1;
        var widget = panel.addWidget(controls);
        if (widget && pos >= 0) widget.index = pos;
    }
    panel.floating = true;
    panel.opacity = "translucent";
    panel.alignment = "center";
    panel.height = 52;
    var screen = screenGeometry(panel.screen);
    if (screen && screen.width > 0) {
        var width = Math.round(screen.width * 0.79);
        panel.lengthMode = "custom";
        panel.maximumLength = width;
        panel.minimumLength = width;
        panel.length = width;
    }
    if (!find([start])) print("Right-click your launcher > Show Alternatives > Nothing Start.");
    if (!find([controls])) print("Add Nothing Controls to the panel after signing in again.");
    print("Lucent panel configured.");
})();
