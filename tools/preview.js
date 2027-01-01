// Run through PlasmaShell.evaluateScript. Preserve existing applets and launchers.
(function () {
    var candidates = panels().filter(function (p) { return String(p.location).toLowerCase() === "bottom"; });
    if (candidates.length !== 1 || candidates[0].locked) {
        print("Unlock a single bottom panel or configure your panels manually.");
        return;
    }
    var panel = candidates[0], screen = screenGeometry(panel.screen);
    if (!screen || !(screen.width > 0)) { print("No panel screen available."); return; }
    var kde = "org.kde.plasma.", start = "org.nothinginspired.start";
    var apps = panel.widgets().slice().sort(function(a,b) { return a.index-b.index; });
    function ensure(types) {
        for (var i = 0; i < types.length; i++) {
            for (var j = 0; j < apps.length; j++) {
                if (apps[j].type === types[i]) return apps.splice(j,1)[0];
            }
        }
        var widget = panel.addWidget(types[0]);
        if (!widget || widget.type !== types[0]) throw Error("Cannot add " + types[0]);
        return widget;
    }
    var launcher = ensure([start,kde+"kickoff",kde+"kicker",kde+"kickerdash"]);
    var tasks = ensure([kde+"icontasks",kde+"taskmanager"]);
    var spacer = ensure([kde+"panelspacer"]);
    var controls = ensure(["org.nothinginspired.controls"]);
    var tray = ensure([kde+"systemtray"]);
    var clock = ensure([kde+"digitalclock"]);
    var order = [launcher,tasks].concat(apps,[spacer,controls,tray,clock]);
    // Moving to the front avoids Plasma's last-index insertion clamp.
    for (var i = 0; i < order.length; i++) {
        if (order[i].index !== i) {
            for (var j = order.length-1; j >= 0; j--) order[j].index = 0;
            break;
        }
    }
    panel.floating = true;
    panel.opacity = "translucent";
    panel.alignment = "center";
    panel.offset = 0;
    panel.height = 60;
    // Match the reference on laptops without stretching across an ultrawide.
    var width = Math.round(Math.min(screen.width - 32, 1320, Math.max(860, screen.width * 0.57)));
    const fit = typeof fixedPanel === "undefined" || !fixedPanel;
    panel.minimumLength = 1;
    panel.maximumLength = fit ? screen.width - 32 : width;
    if (!fit) {
        panel.minimumLength = width;
        panel.length = width;
    }
    panel.lengthMode = fit ? "fit" : "custom";
    if (launcher.type !== start) print("Right-click your launcher > Show Alternatives > Nothing Start.");
    for (var k = 0; k < order.length; k++) {
        if (order[k].index !== k) { print("Lucent order pending."); return; }
    }
    print("Lucent panel configured.");
})();
