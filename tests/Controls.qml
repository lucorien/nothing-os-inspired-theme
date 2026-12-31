import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.controls/contents/ui" as Controls

Window {
    visible: true; width: 400; height: 590
    Controls.ControlCenter { id: center; anchors.fill: parent; services: false; pl: true }
    Timer {
        interval: 600; running: true
        onTriggered: {
            if (center.player || center.status(null) !== "Ustawienia" || center.status({available:true,on:true}) !== "Włączone") Qt.exit(1)
            else { console.log("Controls layout and fallback passed"); Qt.quit() }
        }
    }
}
