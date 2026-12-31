import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.start/contents/ui" as Menu
Window {
    visible: true; width: 120; height: 50
    Menu.PanelHighlights { id: manager }
    Item {
        id: task
        width: 60; height: 40
        property var tasksRoot: ({iconsOnly:true})
        property bool containsMouse: false
        property var model: ({IsActive:true})
        property bool inPopup: false
        Item {
            anchors.fill: parent
            Rectangle {
                property string source: "mock"
                property bool active: false
                anchors.fill: parent
                color: "black"
                Rectangle { anchors.centerIn: parent; width: 10; height: 10; color:"white" }
            }
        }
    }
    Timer {
        interval: 500; running: true; repeat: true
        property int step: 0
        onTriggered: {
            const item = manager.overlays[0]
            if (!item || item.parent !== item.icon.parent || !item.ready || item.width !== 40 || item.height !== 40) return Qt.exit(1)
            const ring = item.children[1]
            if (!ring.visible || ring.width !== 40 || ring.height !== 40 || ring.radius !== 20 || ring.border.width !== 1) return Qt.exit(1)
            if (step === 2) {
                if (item.children[0].opacity !== 0 || item.opacity !== 1 || !Qt.colorEqual(ring.border.color, "#44ffffff")) return Qt.exit(1)
                console.log("Idle outline passed")
                return Qt.quit()
            }
            const ctx = item.children[0].getContext("2d")
            const d = ctx.getImageData(0,0,64,64).data
            const middle = (32*64+32)*4
            const rim = (32*64+10)*4
            console.log("RGB test",step,d[middle],d[rim],d[rim+2],d[3])
            if (d[3] || d[middle] !== (step ? 255 : 0) || d[rim] !== (step ? 23 : 255)) return Qt.exit(1)
            step++
            task.containsMouse = step === 1
            if (step === 2) task.model = {IsActive:false}
        }
    }
}
