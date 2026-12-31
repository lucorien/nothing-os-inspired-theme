import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.monitor/contents/ui" as UI
Window {
    visible: true; width: 410; height: 258
    UI.Monitor { id: monitor; anchors.fill: parent; live: false }
    Timer {
        interval: 200; running: true; repeat: true
        property int step: 0
        onTriggered: {
            const expected = [[0,0,0,0,0],[1,1,2,1,1],[14,7,14,14,14],[0,0,0,0,0]]
            for (let i=0; i<5; ++i) {
                for (let j=0; j<14; ++j) {
                    const dot = lookup(monitor,"dot-"+i+"-"+j)
                    if (!dot || Qt.colorEqual(dot.color,monitor.accent) !== (j < expected[step][i])) {
                        console.error("Incorrect dot",step,i,j)
                        Qt.exit(1)
                        return
                    }
                }
            }
            if (step === 3) { console.log("Monitor dots passed"); Qt.quit(); return }
            monitor.samples = [[[0.3,44],[3,31],[17.2,5.2],[1.5,15.9],[1946,1229]],
                               [[100,0],[50,0],[105,0],[16,16],[0,1073741824]],
                               [[0,0],[NaN,0],[-1,0],[3,0],[0,0]]][step++]
        }
    }
    function lookup(obj, name) {
        if (obj.objectName === name) return obj
        for (const child of obj.children) {
            const hit = lookup(child,name)
            if (hit) return hit
        }
        return null
    }
}
