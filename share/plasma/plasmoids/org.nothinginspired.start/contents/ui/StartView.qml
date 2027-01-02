import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic as Controls
import org.kde.kirigami as Kirigami
import "AppIcons.js" as Icons
import "Flatpak.js" as Flatpak

FocusScope {
    id: view
    property bool adaptiveIcons: true
    readonly property color accent: Kirigami.Theme.highlightColor
    // Keep a dark base even for bright accents. The monochrome PNG adds a smoke layer.
    readonly property color disc: Qt.rgba(0.035 + accent.r * 0.10,
                                           0.035 + accent.g * 0.10,
                                           0.035 + accent.b * 0.10, 0.20)
    property string userName: ""
    property var favorites: []
    property bool wallpaperAccent: false
    property color manualAccent: "#328bff"
    readonly property color highlight: wallpaperAccent ? accent : manualAccent
    readonly property bool blue: Qt.colorEqual(highlight,"#328bff")
    readonly property color activeFill: blue ? "#1765d0" : Qt.darker(highlight,1.3)
    property bool motion: true
    property bool autoHeight: true
    property string orderJson: "[]"
    signal reordered(string order)
    readonly property var sortedFavorites: {
        let keys
        try { keys = JSON.parse(orderJson) } catch (_) { return favorites }
        if (!Array.isArray(keys) || !keys.length) return favorites
        const rank = new Map(keys.map((k,i) => [k,i]))
        return favorites.slice().sort((a,b) => (rank.get(a.key) ?? keys.length) - (rank.get(b.key) ?? keys.length))
    }
    function moveFavorite(from,to) {
        if (!inFavorites || from === to || from < 0 || to < 0 ||
            from >= favorites.length || to >= favorites.length) return
        const keys = sortedFavorites.map(app => app.key)
        if (keys.some(k => !k) || new Set(keys).size !== keys.length) return
        keys.splice(to,0,keys.splice(from,1)[0])
        reordered(JSON.stringify(keys))
    }
    readonly property int rowsShown: autoHeight && inFavorites ? Math.max(1,Math.min(3,Math.ceil(favorites.length/4))) : 3
    property var applications: []
    property bool canLock: true
    property bool canLogout: true
    property bool canSwitchUser: true
    property bool canSleep: true
    property bool canRestart: true
    property bool canPowerOff: true
    property bool polish: Qt.locale().name.split("_")[0] === "pl"
    property bool all: false
    property alias query: search.text
    readonly property string term: Icons.normalized(query.trim())
    readonly property bool inFavorites: !all && !term.length
    readonly property var searchLabels: applications.map(item => Icons.normalized(item.label))
    readonly property var visibleApps: {
        if (inFavorites) return sortedFavorites
        if (!term.length) return applications
        const labels = searchLabels
        return applications.filter((item, index) => labels[index]?.includes(term))
    }
    signal runApp(int row, bool fromFavorites)
    signal changeFavorite(string key, bool add)
    signal power(string action)
    signal dismiss()
    implicitWidth: 540
    implicitHeight: 184 + 90 * rowsShown
    Layout.minimumWidth: 448
    Layout.minimumHeight: Math.min(380,implicitHeight)
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    readonly property alias sessionMenu: actions
    NumberAnimation { id: reveal; target: view; property: "opacity"; from: 0.55; to: 1; duration: 150; easing.type: Easing.OutCubic }
    function begin() {
        if (motion) reveal.restart()
        if (actions.visible) actions.close()
        all = false
        search.clear()
        grid.currentIndex = 0
        grid.positionViewAtBeginning()
        Qt.callLater(function() { if (view.visible) search.forceActiveFocus() })
    }
    function choose(showAll) {
        if (motion && all !== showAll) switchFade.restart()
        all = showAll
        search.clear()
        search.forceActiveFocus()
    }
    function launch(index) {
        const item = visibleApps[index]
        if (item) runApp(item.row, inFavorites)
    }
    function pinAction(index) {
        const item = visibleApps[index]
        if (!item || !item.key) return
        const present = favorites.find(entry => entry.key === item.key || entry.label === item.label)
        pin.keyId = present ? present.key : item.key
        pin.adding = !present
        context.popup()
    }
    onVisibleAppsChanged: {
        grid.currentIndex = visibleApps.length ? 0 : -1
        grid.positionViewAtBeginning()
    }
    Component.onCompleted: begin()
    Keys.onEscapePressed: {
        if (search.text) search.clear()
        else view.dismiss()
    }
    Keys.onPressed: event => {
        if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F) {
            search.forceActiveFocus()
            search.selectAll()
            event.accepted = true
        } else if (!search.activeFocus && event.text.length > 0 && event.text >= " " &&
                   !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            search.forceActiveFocus()
            search.insert(search.cursorPosition, event.text)
            event.accepted = true
        }
    }
    RowLayout {
        id: top
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        height: 44; spacing: 11
        Rectangle {
            Layout.preferredWidth: 40; Layout.preferredHeight: 40; radius: 20
            color: view.adaptiveIcons ? view.disc : "#343436"; border.color: "#56ffffff"
            Text {
                anchors.centerIn: parent
                text: view.userName.slice(0,1).toUpperCase()
                color: "#ffffff"; font.family: "Geist"; font.pixelSize: 18; font.weight: Font.Medium
            }
        }
        Text {
            text: view.userName
            font.family: "Geist"; font.pixelSize: 16; font.weight: Font.DemiBold
            color: "#ffffff"; elide: Text.ElideRight
            Layout.maximumWidth: view.width * 0.26
            Layout.rightMargin: 13
        }
        Controls.TextField {
            id: search
            objectName: "search"
            Layout.fillWidth: true; Layout.preferredHeight: 42
            color: "#ffffff"; placeholderTextColor: "#c5c5ca"
            font.family: "Geist"; font.pixelSize: 14; leftPadding: 43; rightPadding: 38
            placeholderText: view.polish ? "Szukaj aplikacji" : "Search applications"
            Accessible.name: placeholderText
            selectByMouse: true
            selectionColor: "#dedede"; selectedTextColor: "#101010"
            background: Rectangle {
                radius: height / 2; color: "#42040406"
                border.color: search.activeFocus ? Qt.rgba(view.highlight.r,view.highlight.g,view.highlight.b,0.69) : "#34ffffff"
                Image {
                    source: "../images/search.png"; width: 18; height: 18; sourceSize: Qt.size(36,36)
                    anchors { left: parent.left; leftMargin: 15; verticalCenter: parent.verticalCenter }
                }
            }
            Controls.AbstractButton {
                id: clearSearch
                transform: PressFeedback { targetItem: clearSearch; pushed: clearSearch.down; motion: view.motion }
                width: 34; height: 34
                visible: search.text.length > 0
                anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
                Accessible.name: view.polish ? "Wyczyść" : "Clear"
                onClicked: { search.clear(); search.forceActiveFocus() }
                contentItem: Text { text: "×"; color: "white"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font.family: "Geist"; font.pixelSize: 20 }
            }
            onAccepted: view.launch(Math.max(0,grid.currentIndex))
            Keys.onDownPressed: if (grid.count) { grid.forceActiveFocus(); grid.currentIndex = 0 }
            Keys.onEscapePressed: {
                if (text) clear()
                else view.dismiss()
            }
        }
    }
    Rectangle {
        id: tabs
        anchors { top: top.bottom; topMargin: 8; left: top.left; right: top.right }
        height: 42; color: "transparent"
        component SectionTab: Controls.AbstractButton {
            id: sectionButton
            transform: PressFeedback { targetItem: sectionButton; pushed: sectionButton.down; motion: view.motion }
            required property bool current
            width: tabs.width / 2
            height: tabs.height
            hoverEnabled: true
            Accessible.role: Accessible.PageTab
            Accessible.name: text
            Accessible.selected: current
            contentItem: Text {
                text: parent.text
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                font.family: "Geist"; font.pixelSize: 14
                font.weight: parent.current ? Font.DemiBold : Font.Medium
                color: parent.current || parent.hovered ? "#ffffff" : "#c5c6ca"
            }
            background: Rectangle {
                color: "transparent"
                border.color: parent.visualFocus ? "#52ffffff" : "transparent"
                radius: 6
            }
        }
        SectionTab {
            objectName: "favorites"
            text: view.polish ? "Ulubione" : "Favorites"
            current: view.inFavorites
            onClicked: view.choose(false)
        }
        SectionTab {
            objectName: "all"
            x: width
            text: view.polish ? "Wszystkie programy" : "All applications"
            current: !view.inFavorites
            onClicked: view.choose(true)
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#32ffffff" }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width / 2; height: 2
            x: view.inFavorites ? 0 : width
            Behavior on x { enabled: view.motion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            color: view.highlight
        }
    }
    NumberAnimation { id: switchFade; target: grid; property: "opacity"; from: 0.4; to: 1; duration: 150; easing.type: Easing.OutCubic }
    GridView {
        id: grid
        objectName: "appGrid"
        anchors { top: tabs.bottom; topMargin: 10; bottom: footer.top; bottomMargin: 8; left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10 }
        readonly property int columns: 4
        cellWidth: width / columns
        cellHeight: Math.max(90, Math.floor(height / view.rowsShown))
        clip: true
        keyNavigationWraps: false
        boundsBehavior: Flickable.StopAtBounds
        model: view.visibleApps
        highlightMoveDuration: 0
        activeFocusOnTab: true
        Controls.ScrollBar.vertical: Controls.ScrollBar { width: 5; policy: Controls.ScrollBar.AsNeeded }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Up && currentIndex < columns) {
                search.forceActiveFocus()
                event.accepted = true
            } else if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return) {
                view.launch(currentIndex)
                event.accepted = true
            } else if (event.key === Qt.Key_Menu ||
                       (event.key === Qt.Key_F10 && (event.modifiers & Qt.ShiftModifier))) {
                view.pinAction(currentIndex)
                event.accepted = true
            }
        }
        delegate: Item {
            id: cell
            required property int index
            required property var modelData
            width: grid.cellWidth; height: grid.cellHeight
            readonly property bool indicated: pointer.containsMouse || pointer.pressed ||
                (grid.activeFocus && grid.currentIndex === cell.index)
            readonly property string flatpakIcon: {
                const id = String(modelData.key || "").toLowerCase().replace(/^applications:/, "").replace(/\.desktop$/, "")
                const name = modelData.label.trim().toLowerCase()
                for (const key of [id, name]) {
                    if (Object.prototype.hasOwnProperty.call(Flatpak.icons, key)) return Flatpak.icons[key]
                }
                return ""
            }
            readonly property string customIcon: flatpakIcon || Icons.resolve(modelData.label)
            Accessible.role: Accessible.Button
            Accessible.name: modelData.label
            Accessible.onPressAction: view.launch(index)
            Item {
                id: logo
                transform: PressFeedback { targetItem: logo; pushed: pointer.pressed && !pointer.moving; motion: view.motion; depth: 0.1 }
                scale: view.motion && cell.indicated ? 1.08 : 1
                Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                anchors.horizontalCenter: parent.horizontalCenter
                y: 5
                width: 40; height: width
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width * 0.965
                    height: width
                    radius: width / 2
                    visible: view.adaptiveIcons || activeIcon.status !== Image.Ready
                    color: cell.indicated && activeIcon.status !== Image.Ready
                        ? (localAsset.visible ? view.highlight : view.activeFill)
                        : view.adaptiveIcons ? view.disc : "transparent"
                    Behavior on color { enabled: view.motion; ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
                }
                Image {
                    id: localAsset
                    anchors.fill: parent
                    visible: status === Image.Ready
                    mipmap: true
                    source: cell.customIcon ? Qt.resolvedUrl("../images/" + cell.customIcon + (cell.flatpakIcon ? ".svg" : ".png")) : ""
                }
                Image {
                    id: activeIcon
                    anchors.fill: parent
                    opacity: cell.indicated && status === Image.Ready ? 1 : 0
                    Behavior on opacity { enabled: view.motion; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
                    source: view.blue && cell.customIcon ? Qt.resolvedUrl("../active/" + cell.customIcon + ".svg") : ""
                    sourceSize.width: 144
                    mipmap: true
                }
                Kirigami.Icon {
                    anchors.fill: parent
                    anchors.margins: view.adaptiveIcons ? Math.round(logo.width * 0.14) : 0
                    visible: !localAsset.visible
                    color: "#ffffff"
                    source: visible ? cell.modelData.glyph : ""
                }
            }
            Text {
                anchors { top: logo.bottom; topMargin: 5; left: parent.left; right: parent.right; leftMargin: 6; rightMargin: 6 }
                text: cell.modelData.label; color: "#ffffff"; font.family: "Geist"; font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight; maximumLineCount: 2; wrapMode: Text.Wrap
                textFormat: Text.PlainText
            }
            MouseArea {
                id: pointer
                property bool moving: false
                property point origin
                preventStealing: view.inFavorites && !grid.flicking
                onPressed: mouse => {
                    moving = false
                    origin = Qt.point(mouse.x,mouse.y)
                }
                onPositionChanged: mouse => {
                    if (!view.inFavorites || !(pressedButtons & Qt.LeftButton)) return
                    const dx = mouse.x-origin.x, dy = mouse.y-origin.y
                    if (dx*dx + dy*dy > 64) moving = true
                    if (moving) {
                        cell.z = 10
                        logo.anchors.horizontalCenterOffset = dx
                        logo.y = 5 + dy
                    }
                }
                function restore() {
                    cell.z = 1
                    logo.anchors.horizontalCenterOffset = 0
                    logo.y = 5
                }
                onCanceled: { moving = false; restore() }
                onReleased: mouse => {
                    if (!moving) return
                    restore()
                    const pt = mapToItem(grid.contentItem,mouse.x,mouse.y)
                    view.moveFavorite(cell.index,grid.indexAt(pt.x,pt.y))
                }
                anchors.fill: parent; hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (moving) return
                    if (mouse.button === Qt.RightButton) view.pinAction(cell.index)
                    else view.launch(cell.index)
                }
            }
        }
    }
    Text {
        anchors.centerIn: grid; width: grid.width - 40
        visible: grid.count === 0
        text: view.inFavorites ? (view.polish ? "Dodaj ulubione prawym przyciskiem\nw zakładce Wszystkie aplikacje." : "Right-click an app in All applications\nto add it to Favorites.") :
              (view.polish ? "Brak aplikacji" : "No applications found")
        horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap
        color: "#f7f7f7"; font.family: "Geist"; font.pixelSize: 14
    }
    Controls.Menu {
        id: context
        width: Math.max(226, pin.implicitWidth + 12)
        padding: 6
        background: Rectangle {
            color: "#d008090c"
            border.color: "#52ffffff"
            radius: 16
        }
        SessionOption {
            motion: view.motion
            themeAccent: view.highlight
            id: pin
            symbol: ""
            property bool adding: true
            property string keyId
            text: adding ? (view.polish ? "Dodaj do ulubionych" : "Add to favorites") :
                           (view.polish ? "Usuń z ulubionych" : "Remove from favorites")
            onTriggered: view.changeFavorite(keyId,adding)
        }
    }
    Item {
        id: footer
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 58
        Rectangle { x: 14; width: parent.width-28; height: 1; color: "#32ffffff" }
        Row {
            anchors.centerIn: parent; spacing: view.width < 490 ? 2 : 12
            MenuButton {
                motion: view.motion
                themeAccent: view.highlight
                visible: view.canSleep; symbol: "sleep"; textSize: 13
                text: view.polish ? "Uśpij" : "Sleep"
                onClicked: view.power("sleep")
            }
            MenuButton {
                motion: view.motion
                themeAccent: view.highlight
                visible: view.canRestart; symbol: "restart"; textSize: 13
                text: view.polish ? "Uruchom ponownie" : "Restart"
                onClicked: view.power("restart")
            }
            MenuButton {
                motion: view.motion
                themeAccent: view.highlight
                visible: view.canPowerOff; symbol: "power"; textSize: 13
                text: view.polish ? "Wyłącz" : "Shut down"
                onClicked: view.power("off")
            }
            Controls.AbstractButton {
                id: more
                transform: PressFeedback { targetItem: more; pushed: more.down; motion: view.motion }
                objectName: "sessionButton"
                width: 40; height: 40
                hoverEnabled: true
                text: view.polish ? "Opcje sesji" : "Session options"
                Accessible.name: text
                Accessible.role: Accessible.ButtonMenu
                Controls.ToolTip.text: text
                Controls.ToolTip.delay: 650
                Controls.ToolTip.visible: hovered && !actions.visible
                onClicked: actions.visible ? actions.close() : actions.open()
                Keys.onUpPressed: actions.open()
                background: Rectangle {
                    radius: 20
                    color: more.down ? Qt.darker(view.activeFill,1.35) : actions.visible || more.visualFocus || more.hovered ? view.activeFill : "#17ffffff"
                    Behavior on color { enabled: view.motion; ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
                    border.color: more.visualFocus ? view.highlight : "#40ffffff"
                }
                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        source: "../images/more.png"
                        width: 20; height: 20
                        mipmap: true
                        rotation: actions.visible ? 90 : 0
                        Behavior on rotation { NumberAnimation { duration: 110 } }
                    }
                }
                Controls.Menu {
                    id: actions
                    parent: more
                    x: more.width - width
                    y: -height - 9
                    width: 226
                    padding: 6
                    closePolicy: Controls.Popup.CloseOnEscape | Controls.Popup.CloseOnPressOutsideParent
                    background: Rectangle {
                        color: "#d008090c"
                        border.color: "#52ffffff"
                        radius: 16
                    }
                    SessionOption {
                        motion: view.motion
                        themeAccent: view.highlight
                        symbol: "lock"
                        text: view.polish ? "Zablokuj" : "Lock"
                        enabled: view.canLock
                        onTriggered: if (enabled) view.power("lock")
                    }
                    SessionOption {
                        motion: view.motion
                        themeAccent: view.highlight
                        symbol: "logout"
                        text: view.polish ? "Wyloguj" : "Log out"
                        enabled: view.canLogout
                        onTriggered: if (enabled) view.power("logout")
                    }
                    SessionOption {
                        motion: view.motion
                        themeAccent: view.highlight
                        symbol: "switch"
                        text: view.polish ? "Przełącz użytkownika" : "Switch user"
                        enabled: view.canSwitchUser
                        onTriggered: if (enabled) view.power("switch")
                    }
                }
            }
        }
    }
}
