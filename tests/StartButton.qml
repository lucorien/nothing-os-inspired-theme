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
                horizontalPanel: true
                anchors.fill: parent
                onToggle: opened = !opened
            }
        }
    }
    Timer {
        interval: 100; running: true
        onTriggered: {
            if (line.visible || !Qt.colorEqual(button.ink,"white")) return Qt.exit(1)
            if (button.children[0].width !== button.width - 10) return Qt.exit(2)
            button.horizontalPanel = false
            if (button.children[0].width !== button.width) return Qt.exit(3)
            button.clicked(null)
            if (!Qt.colorEqual(button.ink,"white") || !Qt.colorEqual(button.discColor,"#1765d0")) return Qt.exit(1)
            button.manualAccent = "#d71920"
            if (button.discColor.r <= button.discColor.b) return Qt.exit(4)
            button.iconName = "/icons/nothing-menu.svg"
            if (!button.dots) return Qt.exit(1)
            button.toggle()
            if (!Qt.colorEqual(button.ink,"white")) return Qt.exit(1)
            console.log("StartButton passed")
            Qt.quit()
        }
    }
}
