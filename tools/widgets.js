// Explicit desktop cleanup only. Never enumerate panels or other activities.
(function () {
    const desk = desktopForScreen(0);
    if (!desk || desk.locked || typeof desk.widgets !== "function") throw Error("Unlock the primary desktop first.");
    const screen = screenGeometry(0);
    if (!screen || screen.width < 450 || screen.height < 520) throw Error("Desktop too small for this layout.");
    const before = desk.widgets();
    const types = ["monitor", "clock"].map(name => "org.nothinginspired." + name);
    const keep = types.map(type => before.find(w => w.type === type));
    const others = before.filter(w => !keep.includes(w));
    if (others.some(w => w.locked || typeof w.remove !== "function")) throw Error("Cannot remove a locked widget.");
    const added = [];
    try {
        for (const [i, type] of types.entries()) {
            if (keep[i]) continue;
            const widget = desk.addWidget(type, screen.width - 434, 24 + i * 244, 410, 212);
            if (!widget || widget.type !== type) throw Error("Could not load " + type);
            added.push(widget);
        }
    } catch (error) {
        for (const widget of added) widget.remove();
        throw error;
    }
    for (const widget of others) widget.remove();
    print("Nothing desktop ready. Removed widgets: " + others.length);
})();
