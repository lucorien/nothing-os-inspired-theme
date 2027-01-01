import QtQuick
import "../share/plasma/plasmoids/org.nothinginspired.monitor/contents/ui" as UI

Item {
    UI.Fullscreen { id: state }
    Timer {
        interval: 100; running: true; repeat: true
        property int step: 0
        onTriggered: {
            const tasks = state.data[0].model
            if (state.busy !== (step === 1 || step === 3)) return Qt.exit(1)
            if (step === 0) tasks.setProperty(0,"IsFullScreen",true)
            if (step === 1) tasks.setProperty(0,"IsActive",false)
            if (step === 2) tasks.setProperty(0,"IsActive",true)
            if (step === 3) tasks.clear()
            if (step === 4) { console.log("Fullscreen checks passed"); Qt.quit() }
            step++
        }
    }
}
