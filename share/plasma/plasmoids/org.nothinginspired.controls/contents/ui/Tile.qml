import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.AbstractButton {
    id: tile
    property color surface: "#24ffffff"
    property color ink: "white"
    hoverEnabled: true
    Accessible.name: text
    scale: down ? 0.95 : 1
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    background: Rectangle {
        radius: Math.min(20, height / 2)
        color: tile.down ? "#114a9a" : tile.hovered ? "#1765d0" : tile.surface
        Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
        border.color: tile.visualFocus ? "white" : tile.hovered ? "#78ffffff" : "#20ffffff"
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }
    contentItem: Text {
        text: tile.text
        font.family: "Geist"; font.pixelSize: 14; font.weight: Font.Medium
        color: tile.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
