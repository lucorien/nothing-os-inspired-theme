import QtQuick
Rectangle {
    id: root
    implicitWidth: 410; implicitHeight: 258
    color: "#cc08090c"; border.color: "#34ffffff"; radius: 26
    property color accent: "#fc5252"
    property bool live: true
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
                        model: Math.max(4,Math.floor((row.width-257)/8))
                        Rectangle {
                            required property int index
                            width: 5; height: 5; radius: 3
                            color: index < Math.round(parent.children.length * (left.item?.fraction || 0)) ? root.accent : "#43ffffff"
                        }
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width-196; width: 98; horizontalAlignment: Text.AlignRight
                    color: "white"; text: (row.index===4 ? "↓ " : "") + (left.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: parent.width-96; width: 96; horizontalAlignment: Text.AlignRight
                    color: "#c5c6ca"; text: (row.index===4 ? "↑ " : "") + (right.item?.label ?? "—")
                    font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight
                }
            }
        }
    }
}
