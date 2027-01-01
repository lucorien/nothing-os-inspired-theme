import QtQuick
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu

Window {
    visible: true; width: 120; height: 100
    Item {
        id: icon
        width: 40; height: 40
        property bool down: false
        transform: Menu.PressFeedback { id: effect; targetItem: icon; pushed: icon.down; motion: true }
    }
    Timer {
        interval: 100; running: true; repeat: true
        property int step: 0
        onTriggered: {
            if (step === 0) { icon.down = true; icon.down = false }
            if (step === 1 && effect.factor >= 1) return Qt.exit(1)
            if (step === 3) {
                if (effect.factor !== 1) return Qt.exit(2)
                icon.down = true
            }
            if (step === 5) {
                if (Math.abs(effect.factor - 0.94) > 0.001) return Qt.exit(3)
                icon.down = false
            }
            if (step === 7) { effect.motion = false; icon.down = true }
            if (step === 9) {
                if (effect.factor !== 1) return Qt.exit(4)
                console.log("Press feedback passed")
                Qt.quit()
            }
            step++
        }
    }
}
