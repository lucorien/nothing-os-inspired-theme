import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu

Window {
    id: win
    visible: true
    width: 540; height: 454
    color: "#171719"
    property int step: 0
    property int launched: -1
    property bool fromStarred: false
    property string powerAction: ""
    property string pinRequest: ""
    ListModel {
        id: apps
        ListElement { display: "Bazzite Portal"; favoriteId: "portal"; decoration: "bazzite-portal" }
        ListElement { display: "8BitDo Ultimate Software"; favoriteId: "pad"; decoration: "8bitdo" }
        ListElement { display: "Silver Palace"; favoriteId: "silver"; decoration: "silver-palace" }
        ListElement { display: "Łączność"; favoriteId: "net"; decoration: "network-workgroup" }
    }
    ListModel {
        id: pinned
        ListElement { display: "Silver Palace"; favoriteId: "silver"; decoration: "silver-palace" }
    }
    Menu.AppFeed { id: favoritesFeed; model: pinned }
    Menu.AppFeed { id: appFeed; model: apps }
    Menu.StartView {
        id: start
        onReordered: value => orderJson = value
        anchors.fill: parent
        userName: "User"
        favorites: favoritesFeed.entries
        applications: appFeed.entries
        onRunApp: (row, fromFavorites) => { win.launched = row; win.fromStarred = fromFavorites }
        onPower: (action) => win.powerAction = action
        onChangeFavorite: (key, add) => win.pinRequest = key + (add ? "+" : "-")
    }
    function check(ok, label) { if (!ok) throw new Error(label) }
    function findButton(parent, text) {
        for (const child of parent.children) {
            if (child.text === text && typeof child.clicked === "function") return child
            const result = findButton(child, text)
            if (result) return result
        }
        return null
    }
    Timer {
        interval: 180; running: true; repeat: true
        onTriggered: {
            try {
                if (win.step === 0) {
                    start.polish = true
                    start.begin()
                    win.check(start.inFavorites && start.visibleApps.length === 1,"favorites")
                    start.launch(0)
                    win.check(win.launched === 0 && win.fromStarred,"favorite row")
                    win.findButton(start,"Wszystkie programy").clicked()
                    win.check(!start.inFavorites && start.visibleApps.length === 4,"all")
                    start.query = "sILveR"
                    win.check(start.visibleApps.length === 1, "search count")
                    start.launch(0)
                    win.check(win.launched === 2 && !win.fromStarred,"source row after filter")
                    start.query = "lacznosc"
                    win.check(start.visibleApps[0].key === "net","Polish diacritics")
                    start.query = "no such app"
                    start.launch(0)
                    win.check(win.launched === 2 && !start.visibleApps.length, "empty query results")
                    start.query = "Bazzite"
                    start.pinAction(0)
                    apps.remove(1)
                    win.step++
                } else {
                    win.check(appFeed.entries.length === 3 && appFeed.entries[1].key === "silver", "model remove")
                    win.findButton(start,"Ulubione").clicked()
                    win.check(start.query === "" && start.inFavorites,"switch back")
                    win.findButton(start,"Uśpij").clicked()
                    win.check(win.powerAction === "sleep","sleep")
                    win.findButton(start,"Uruchom ponownie").clicked()
                    win.check(win.powerAction === "restart","restart")
                    win.findButton(start,"Wyłącz").clicked()
                    win.check(win.powerAction === "off","shutdown")
                    const btn = win.findButton(start, "Opcje sesji")
                    const actions = start.sessionMenu
                    btn.clicked()
                    win.check(actions.visible && actions.count === 3, "session menu")
                    const options = [["Zablokuj","lock"],["Wyloguj","logout"],["Przełącz użytkownika","switch"]]
                    for (let i=0; i<options.length; i++) {
                        if (!actions.visible) btn.clicked()
                        const item = actions.itemAt(i)
                        win.check(item.enabled && item.text === options[i][0], "session label "+i)
                        item.triggered()
                        win.check(win.powerAction === options[i][1], "action "+i)
                    }
                    start.canSwitchUser = false
                    win.check(!actions.itemAt(2).enabled, "switch unavailable")
                    win.powerAction = ""
                    actions.itemAt(2).triggered()
                    win.check(!win.powerAction.length,"disabled session action ignored")
                    start.canLock = false
                    start.canLogout = false
                    win.check(!actions.itemAt(0).enabled && !actions.itemAt(1).enabled, "disabled lock and logout")
                    if (!actions.visible) btn.clicked()
                    btn.clicked()
                    win.check(!actions.visible,"close menu")
                    start.polish = false
                    win.check(actions.itemAt(1).text === "Log out","English session")
                    win.findButton(start,"All applications").clicked()
                    win.check(start.visibleApps.length === 3, "English")
                    start.favorites = [{key:"a",label:"A",row:0},{key:"b",label:"B",row:1}]
                    start.choose(false)
                    start.moveFavorite(0,1)
                    win.check(start.rowsShown === 1 && start.visibleApps[0].key === "b","reorder")
                    start.launch(0)
                    win.check(win.launched === 1 && win.fromStarred,"reordered launch")
                    start.choose(true)
                    win.check(start.rowsShown === 3,"expanded search")
                    console.log("Nothing Start tests passed")
                    Qt.quit()
                }
            } catch (error) {
                console.error(error, error.stack)
                Qt.exit(1)
            }
        }
    }
}
