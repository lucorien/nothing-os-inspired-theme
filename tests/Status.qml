import QtQuick
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu
Window {
    visible: true; width: 250; height: 50; color: "black"
    Menu.PanelHighlights { id: manager }
    Rectangle { id: stripe; width: 30; height: 3; color: "#328bff" }
    Rectangle { id: other; x: 210; width: 30; height: 3; color: "#328bff" }
    Row {
        Item {
            property string pluginName: "org.kde.plasma.systemtray"
            height: 24; width: 96
            Repeater {
                model: ["klipper","audio-volume-high","network-wired","arrow-up"]
                Rectangle {
                    property string source: modelData
                    property bool active: false
                    width: 24; height: 24; x: index*24
                }
            }
        }
        Item {
            property string pluginName: "org.kde.plasma.digitalclock"
            height: 24; width: 80

            Column {
                Text { id: time; text: "12:27"; width: 80; height: 24 }
            }
        }
    }
    Item {
        property string pluginName: "org.kde.plasma.showdesktop"
        x: 180; width: 24; height: 24
        Rectangle { property string source: "user-desktop"; property bool active: false; anchors.fill: parent }
    }
    Timer {
        interval: 600; running: true
        onTriggered: {
            manager.scan()
            console.log(manager.overlays.length,time.opacity)
            if (manager.overlays.length !== 6 || time.opacity !== 0 || !manager.overlays.every(o=>o.painted)) return Qt.exit(1)
            const clock = manager.overlays.find(o=>o.kind==="clock")
            const clip = manager.overlays.find(o=>o.kind==="clip")
            if (clock.y !== 0 || clock.x !== 96 || stripe.opacity !== 0 || other.opacity !== 1) return Qt.exit(3)
            stripe.visible = false
            if (stripe.opacity !== 1) return Qt.exit(5)
            stripe.visible = true
            if (stripe.opacity !== 0) return Qt.exit(6)
            clip.icon.active = true
            if (!clip.hot) return Qt.exit(4)
            time.text = "12:28 PM"
            manager.scan()
            if (time.opacity !== 1 || manager.overlays.length !== 5) return Qt.exit(2)
            Qt.quit()
        }
    }
}
