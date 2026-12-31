import QtQuick
Rectangle {
    id: root
    implicitWidth: 410; implicitHeight: 258
    color: "#cc08090c"; border.color: "#34ffffff"; radius: 26
    property bool live: true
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
        if (i === 3) return other ? Math.min(1, value / other) : 0
        // Logarithmic combined throughput in bytes/s, full at 1 GiB/s.
        return Math.min(1, Math.log(1 + (value + other) / 1024) / Math.log(1 + 1048576))
    }
    readonly property var rows: [
        ["CPU","cpu/all/usage","cpu/all/averageTemperature"],
        ["GPU","gpu/all/usage","gpu/gpu0/temperature"],
        ["RAM","memory/physical/usedPercent","memory/physical/used"],
        ["VRAM","gpu/gpu0/usedVram","gpu/gpu0/totalVram"],
        ["NET","network/all/download","network/all/upload"]]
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
                readonly property int lit: level > 0 ? Math.max(1, Math.round(countDots * level)) : 0
                width: parent.width; height: (root.height-24)/5
                Loader { id: left; active: root.live; source: "Probe.qml"; onLoaded: item.key = row.modelData[1] }
                Loader { id: right; active: root.live; source: "Probe.qml"; onLoaded: item.key = row.modelData[2] }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.modelData[0]; font.family: "Geist"; font.bold: true; color: "white"
                }
                Row {
                    x: 56; anchors.verticalCenter: parent.verticalCenter; spacing: 3
                    Repeater {
                        model: row.countDots
                        Rectangle {
                            required property int index
                            width: 5; height: 5; radius: 3
                            scale: index < row.lit ? 1.4 : 0.8
                            objectName: "dot-" + row.index + "-" + index
                            color: index < row.lit ? "#328bff" : "#35ffffff"
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    id: primary
                    x: parent.width-196; width: 98; horizontalAlignment: Text.AlignRight
                    color: "white"; text: (row.index===4 ? "↓ " : "") + (left.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    id: secondary
                    x: parent.width-96; width: 96; horizontalAlignment: Text.AlignRight
                    color: "#c5c6ca"; text: (row.index===4 ? "↑ " : "") + (right.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
            }
        }
    }
}
