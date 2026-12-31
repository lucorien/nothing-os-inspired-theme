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
            if (item.children.length !== 1) return Qt.exit(1)
            if (step === 7) {
                if (item.children[0].opacity !== 0 || item.opacity !== 1) return Qt.exit(1)
                console.log("No idle outline passed")
                return Qt.quit()
            }
            const ctx = item.children[0].getContext("2d")
            const d = ctx.getImageData(0,0,64,64).data
            const middle = (32*64+32)*4
            const rim = (32*64+10)*4
            console.log("RGB test",step,d[middle],d[rim],d[rim+2],d[3])
            const expected = [[255,255,255],[23,101,208],[23,113,80],[23,113,80],[23,101,208],[23,113,80],[255,255,255]][step]
            if (item.children[0].opacity !== 1 || d[3] || d[middle] !== (step === 0 || step === 6 ? 0 : 255)
                || expected.some((value, i) => value !== d[rim+i])) return Qt.exit(1)
            step++
            task.containsMouse = step === 1 || step === 4
            if (step === 2) task.model = {IsWindow:true, IsActive:false}
            if (step === 3) task.model = {IsWindow:true, IsMinimized:true, IsActive:true}
            if (step === 5) task.model = {IsGroupParent:true}
            if (step === 6) task.model = {IsGroupParent:true, IsActive:true}
            if (step === 7) task.model = {IsLauncher:true}
        }
    }
}
