import QtQuick
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu
Window {
    visible: true; width: 250; height: 50; color: "black"
    Menu.PanelHighlights { id: manager }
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

            Text { id: time; text: "12:27"; anchors.fill: parent }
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
            time.text = "12:28 PM"
            manager.scan()
            if (time.opacity !== 1 || manager.overlays.length !== 5) return Qt.exit(2)
            Qt.quit()
        }
    }
}
