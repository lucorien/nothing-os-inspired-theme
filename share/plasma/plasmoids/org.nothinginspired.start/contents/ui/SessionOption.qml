import org.kde.kirigami as Kirigami
import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.MenuItem {
    id: option
    property bool motion: true
    transform: PressFeedback { targetItem: option; pushed: option.down; motion: option.motion }
    property color themeAccent: "#328bff"
    readonly property color activeFill: Qt.colorEqual(themeAccent,"#328bff") ? "#1765d0" : Qt.darker(themeAccent,1.3)
    required property string symbol
    readonly property color accent: option.themeAccent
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
        color: option.down ? Qt.darker(option.activeFill,1.35) : option.highlighted || option.hovered || option.visualFocus ? option.activeFill : "transparent"
        Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
        border.color: option.visualFocus ? option.accent : "transparent"
    }
}
