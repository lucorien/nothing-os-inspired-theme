// Only reposition the two existing Nothing cards. Never remove other applets.
(function () {
    const desk = desktopForScreen(0), screen = screenGeometry(0);
    if (!desk || desk.locked || screen.width < 450 || screen.height < 520) throw Error("Check desktop size and lock state.");
    const widgets = desk.widgets();
    const cards = ["monitor","clock"].map(name => widgets.find(w => w.type === "org.nothinginspired." + name));
    if (cards.some(w => !w || w.locked || !w.geometry)) throw Error("Add and unlock both cards first.");
    const saved = cards.map(w => w.geometry);
    try {
        for (let i=0; i<2; ++i) {
            const rect = cards[i].geometry;
            rect.x = screen.width - 434;
            rect.y = 24 + i*224;
            rect.width = 410;
            rect.height = 212;
            cards[i].geometry = rect;
        }
        print("Cards placed. Plasma may snap them to its grid.");
    } catch (error) {
        cards.forEach((card,i) => card.geometry = saved[i]);
        throw error;
    }
})();
