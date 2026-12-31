import org.kde.kirigami as Kirigami
import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.MenuItem {
    id: option
    required property string symbol
    readonly property color accent: "#328bff"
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
            visible: option.symbol.length > 0
            width: 18; height: 18
            source: visible ? Qt.resolvedUrl("../images/" + option.symbol + ".png") : ""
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
        color: option.down ? "#114a9a" : option.highlighted || option.hovered || option.visualFocus ? "#1765d0" : "transparent"
        Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
        border.color: option.visualFocus ? option.accent : "transparent"
    }
}
