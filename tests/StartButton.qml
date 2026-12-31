import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu
Window {
    visible: true
    width: 80; height: 40
    x: 400; y: 400
    Item {
        anchors.fill: parent
        objectName: "org.kde.desktop-CompactApplet"
        property Item expandedFeedback: Rectangle { id: line; visible: true }
        Item {
            anchors.fill: parent
            Menu.StartButton {
                id: button
                anchors.fill: parent
                onToggle: opened = !opened
            }
        }
    }
    Timer {
        interval: 100; running: true
        onTriggered: {
            if (line.visible || !Qt.colorEqual(button.ink,button.containsMouse ? "#328bff" : "white")) return Qt.exit(1)
            button.clicked(null)
            if (!Qt.colorEqual(button.ink,"#328bff")) return Qt.exit(1)
            button.iconName = "/icons/nothing-menu.svg"
            if (!button.dots) return Qt.exit(1)
            button.toggle()
            if (!Qt.colorEqual(button.ink,button.containsMouse ? "#328bff" : "white")) return Qt.exit(1)
            console.log("StartButton passed")
            Qt.quit()
        }
    }
}
