import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.monitor/contents/ui" as UI
Window {
    visible: true; width: 410; height: 258
    UI.Monitor { anchors.fill: parent; live: false }
    Timer { interval: 450; running: true; onTriggered: Qt.quit() }
}
