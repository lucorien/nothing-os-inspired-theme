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
            const glow = item.children[0], glass = item.children[1], glyph = item.children[2]
            if (glass.radius !== 20 || glass.border.width !== 0) return Qt.exit(1)
            if (step === 7) {
                if (glow.opacity || glass.opacity || glyph.opacity) return Qt.exit(1)
                console.log("Glass states passed")
                return Qt.quit()
            }
            const hover = step === 1 || step === 4
            const active = step === 0 || step === 1 || step === 6
            const dot = item.children[3]
            if (dot.opacity !== (active ? 1 : 0) || !Qt.colorEqual(dot.color,"#328bff")) return Qt.exit(2)
            const expected = hover ? "#ad328bff" : active ? "transparent" : "#20e5efff"
            if (!Qt.colorEqual(glass.color,expected) || glass.opacity !== 1 || glyph.opacity !== 1 ||
                glow.opacity !== (hover ? 1 : 0)) return Qt.exit(1)
            const d = glyph.getContext("2d").getImageData(0,0,64,64).data
            const middle = (32*64+32)*4
            if (d[3] || d[middle] !== 255 || d[middle+3] !== 255 || d[(32*64+10)*4+3]) return Qt.exit(1)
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
