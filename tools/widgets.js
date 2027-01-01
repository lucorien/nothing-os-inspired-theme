// Explicit desktop cleanup only. Never enumerate panels or other activities.
(function () {
    const desk = desktopForScreen(0);
    if (!desk || desk.locked || typeof desk.widgets !== "function") throw Error("Unlock the primary desktop first.");
    const screen = screenGeometry(0);
    if (!screen || screen.width < 450 || screen.height < 520) throw Error("Desktop too small for this layout.");
    const before = desk.widgets();
    const keep = [];
    for (const [i, name] of ["monitor", "clock"].entries()) {
        const type = "org.nothinginspired." + name;
        const widget = before.find(w => w.type === type) ||
            desk.addWidget(type, screen.width - 434, 24 + i * 228, 410, 212);
        if (!widget || widget.type !== type) throw Error("Could not load " + type);
        keep.push(widget);
    }
    const others = before.filter(w => !keep.includes(w));
    if (others.some(w => w.locked || typeof w.remove !== "function")) throw Error("Cannot remove a locked widget.");
    for (const widget of others) widget.remove();
    print("Nothing desktop ready. Removed widgets: " + others.length);
})();
