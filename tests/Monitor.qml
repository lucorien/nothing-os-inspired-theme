import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.monitor/contents/ui" as UI
Window {
    visible: true; width: 410; height: 212
    UI.Monitor { id: monitor; anchors.fill: parent }
    Timer {
        interval: 450; running: true; repeat: true
        property int step: 0
        onTriggered: {
            if (monitor.tone(0.8) !== "#ffab40" || monitor.tone(0.95) !== "#ff5252") return Qt.exit(4)
            if (monitor.rows.length !== 4) return Qt.exit(3)
            const expected = [[0,0,0,0],[1,2,3,1],[1,1,2,1],[14,7,14,14],[0,0,0,0]]
            for (let i=0; i<4; ++i) {
                for (let j=0; j<14; ++j) {
                    const dot = lookup(monitor,"dot-"+i+"-"+j)
                    if (!dot || Qt.colorEqual(dot.color,step === 3 && i !== 1 ? "#ff5252" : "#328bff") !== (j < expected[step][i])) {
                        console.error("Incorrect dot",step,i,j)
                        Qt.exit(1)
                        return
                    }
                }
            }
            if (step === 4) { console.log("Monitor dots passed"); Qt.quit(); return }
            const sets = [
                [["1,5%","51 °C"],["14,0%","39 °C"],["21,9 %","6,7 GiB"],["1,6 GiB","15,9 GiB"]],
                [["0,3 %","44"],["3,0%","31"],["17,2%","5,2 GiB"],["1,5 GiB","15,9 GiB"]],
                [[100,0],[50,0],[105,0],[16,16]],
                [[0,0],[NaN,0],[-1,0],[3,0]]]

            for (let r=0; r<4; r++) {
                for (let k=0; k<2; k++) {
                    const sensor = lookup(monitor,"mock-"+monitor.rows[r][k+1])
                    if (!sensor) { console.error("Set QML_IMPORT_PATH to tests/mocks"); Qt.exit(1); return }
                    sensor.formattedValue = step < 2 ? sets[step][r][k] : "—"
                    sensor.value = step === 0 ? 0 : step === 1 ? undefined : sets[step][r][k]
                }
            }
            step++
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
