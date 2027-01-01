import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.AbstractButton {
    id: tile
    property bool motion: true
    transform: PressFeedback { targetItem: tile; pushed: tile.down; motion: tile.motion }
    property color themeAccent: "#328bff"
    readonly property color activeFill: Qt.colorEqual(themeAccent,"#328bff") ? "#1765d0" : Qt.darker(themeAccent,1.3)
    property color surface: "#24ffffff"
    property color ink: "white"
    hoverEnabled: true
    Accessible.name: text
    background: Rectangle {
        radius: Math.min(20, height / 2)
        color: tile.down ? Qt.darker(tile.activeFill,1.35) : tile.hovered ? tile.activeFill : tile.surface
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
