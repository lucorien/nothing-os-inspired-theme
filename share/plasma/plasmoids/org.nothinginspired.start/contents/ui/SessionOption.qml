import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.MenuItem {
    id: option
    required property string symbol
    implicitHeight: 40
    leftPadding: 12
    rightPadding: 12
    hoverEnabled: true
    opacity: enabled ? 1 : 0.4
    Accessible.name: text
    contentItem: Row {
        spacing: 11
        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: 18; height: 18
            source: Qt.resolvedUrl("../images/" + option.symbol + ".png")
            mipmap: true
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: option.text
            color: "#f6f6f7"
            font.family: "Geist"; font.pixelSize: 14
            font.weight: Font.Medium
        }
    }
    background: Rectangle {
        radius: 11
        color: option.down ? "#42ffffff" : option.highlighted || option.hovered ? "#24ffffff" : "transparent"
        border.color: option.visualFocus ? "#72ffffff" : "transparent"
    }
}
