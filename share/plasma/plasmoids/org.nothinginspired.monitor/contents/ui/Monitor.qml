import QtQuick
Rectangle {
    id: root
    implicitWidth: 410; implicitHeight: 212
    color: "#b508090c"; border.color: "#54ffffff"; radius: 24
    border.width: 1
    antialiasing: true
    property bool live: true
    property string accent: "#328bff"
    property bool alerts: true
    property bool motion: true
    function tone(level) {
        return alerts && level >= 0.95 ? "#ff5252" : alerts && level >= 0.8 ? "#ffab40" : accent
    }
    // Use the same formatted readings that are actually displayed by Plasma.
    function amount(text, fallback) {
        const part = String(text).replace(/[\s\u200b-\u200f\u202a-\u202e\u2066-\u2069]/g, "")
            .match(/([+-]?\d+(?:[.,]\d+)?)([KMGT]?i?B(?:\/s)?|%)/i)
        if (!part) return Number.isFinite(fallback) ? fallback : 0
        const unit = part[2].toUpperCase()
        const power = "KMGT".indexOf(unit[0]) + 1
        return Number(part[1].replace(",",".")) * Math.pow(unit.includes("I") ? 1024 : 1000, power)
    }
    function fraction(i, a, b) {
        const value = Number.isFinite(a) && a > 0 ? a : 0
        const other = Number.isFinite(b) && b > 0 ? b : 0
        if (i < 3) return Math.min(1, value / 100)
        return other ? Math.min(1, value / other) : 0
    }
    readonly property var rows: [
        ["CPU","cpu/all/usage","cpu/all/averageTemperature"],
        ["GPU","gpu/all/usage","gpu/gpu0/temperature"],
        ["RAM","memory/physical/usedPercent","memory/physical/used"],
        ["VRAM","gpu/gpu0/usedVram","gpu/gpu0/totalVram"]]
    Column {
        x: 20; y: 12; width: parent.width-40
        Repeater {
            model: root.rows
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                readonly property real level: root.fraction(row.index,
                    root.amount(primary.text, left.item?.rawValue),
                    root.amount(secondary.text, right.item?.rawValue))
                readonly property int countDots: Math.max(4,Math.floor((width-257)/8))
                property real lit: level > 0 ? Math.max(1, Math.round(countDots * level)) : 0
                property color tint: root.tone(level)
                Behavior on tint { enabled: root.motion; ColorAnimation { duration: 170 } }
                Behavior on lit {
                    enabled: root.motion
                    NumberAnimation { duration: 260; easing.type: Easing.InOutSine }
                }
                width: parent.width; height: (root.height-24)/root.rows.length
                Loader { id: left; active: root.live; source: "Probe.qml"; onLoaded: item.key = row.modelData[1] }
                Loader { id: right; active: root.live; source: "Probe.qml"; onLoaded: item.key = row.modelData[2] }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData[0]; font.family: "Geist"; font.weight: Font.DemiBold; color: "white"
                }
                Row {
                    x: 56; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                    Repeater {
                        model: row.countDots
                        Rectangle {
                            required property int index
                            width: 5; height: 5; radius: 3
                            readonly property real fillLevel: Math.max(0, Math.min(1, row.lit - index))
                            scale: 0.8 + 0.6 * fillLevel
                            objectName: "dot-" + row.index + "-" + index
                            color: Qt.rgba(1 + fillLevel*(row.tint.r-1), 1 + fillLevel*(row.tint.g-1),
                                           1 + fillLevel*(row.tint.b-1), (53 + 202 * fillLevel)/255)
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    id: primary
                    x: parent.width-196; width: 98; horizontalAlignment: Text.AlignRight
                    color: "white"; text: (left.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    id: secondary
                    x: parent.width-96; width: 96; horizontalAlignment: Text.AlignRight
                    color: "#c5c9d0"; text: (right.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
            }
        }
    }
}
