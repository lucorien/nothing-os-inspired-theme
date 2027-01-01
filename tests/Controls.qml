import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.controls/contents/ui" as Controls

Window {
    visible: true; width: 400; height: 590
    Controls.ControlCenter { id: center; anchors.fill: parent; services: false; pl: true }
    Controls.Dashboard { id: dashboard; visible: false }
    Timer {
        interval: 600; running: true
        onTriggered: {
            dashboard.selectTime(5)
            dashboard.toggle()
            const end = dashboard.deadline
            dashboard.tick(end - 2100)
            if (!dashboard.active || dashboard.remaining !== 3) return Qt.exit(2)
            dashboard.tick(end)
            if (dashboard.active || !dashboard.done) return Qt.exit(3)
            if (center.player || center.status(null) !== "Ustawienia" || center.status({available:true,on:true}) !== "Włączone") Qt.exit(1)
            else { console.log("Controls layout and fallback passed"); Qt.quit() }
        }
    }
}
