import QtQuick
import QtQuick.Window
import "../share/plasma/plasmoids/org.nothinginspired.clock/contents/ui" as Desk

Window {
    id: win
    visible: true
    height: 208
    width: 384
    Desk.ClockFace { id: face; anchors.fill: parent }
    function check(ok, label) {
        if (!ok) throw new Error(label)
    }
    Timer {
        running: true
        interval: 60
        onTriggered: {
            try {
                const cases = [[2026,11,28,5,1,31], [2024,1,29,5,3,29],
                               [2021,1,1,4,0,28], [2021,7,31,6,6,31], [2028,0,1,6,5,31]]
                for (const [y,m,d,weeks,first,days] of cases) {
                    face.now = new Date(y,m,d,0,5,59)
                    face.flip()
                    win.check(face.weeks === weeks && face.firstDay === first, "first weekday or weeks")
                    win.check(face.monthLength === days && face.clockText === "00:05", "month or time")
                    win.check(face.calendar, "switch to calendar")
                    face.flip()
                    win.check(!face.calendar, "switch to clock")
                }
                face.now = new Date(2026,11,28,23,7,0)
                face.language = Qt.locale("pl_PL")
                win.check(face.dayName === "Poniedziałek" && face.shortMonth === "GRU", "Polish")
                face.language = Qt.locale("en_GB")
                win.check(face.dayName === "Monday" && face.shortMonth === "DEC", "English")
                face.now = new Date(2026,11,27,23,7,0)
                win.check(face.dayName === "Sunday", "Sunday")
                win.check(face.clockText === "23:07", "24-hour time")
                console.log("Clock and calendar checks passed")
                Qt.quit()
            } catch (error) {
                console.error(error)
                Qt.exit(1)
            }
        }
    }
}
