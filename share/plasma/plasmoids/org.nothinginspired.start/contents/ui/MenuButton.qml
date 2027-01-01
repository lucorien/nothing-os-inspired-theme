import org.kde.kirigami as Kirigami
import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.AbstractButton {
    id: button
    property bool motion: true
    transform: PressFeedback { targetItem: button; pushed: button.down; motion: button.motion }
    property color themeAccent: "#328bff"
    readonly property color activeFill: Qt.colorEqual(themeAccent,"#328bff") ? "#1765d0" : Qt.darker(themeAccent,1.3)
    property string symbol: ""
    property bool selected: false
    property bool prominent: false
    property real textSize: 14
    hoverEnabled: true
    implicitWidth: body.implicitWidth + 32
    implicitHeight: 40
    opacity: enabled ? 1 : 0.38
    Accessible.name: text
    background: Rectangle {
        radius: height / 2
        color: button.down ? Qt.darker(button.activeFill,1.35) : button.hovered || button.visualFocus || button.selected ? button.activeFill : "transparent"
        border.color: button.visualFocus ? button.themeAccent : "transparent"
        border.width: 2
        Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
    }
    contentItem: Item {
        implicitWidth: body.implicitWidth
        implicitHeight: body.implicitHeight
        Row {
            id: body
            anchors.centerIn: parent
            spacing: 8
            Image {
                visible: button.symbol !== ""
                source: visible ? Qt.resolvedUrl("../images/" + button.symbol + ".png") : ""
                width: 18; height: 18; sourceSize: Qt.size(36,36)
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: button.text
                font.family: "Geist"; font.pixelSize: button.textSize
                font.weight: button.selected ? Font.DemiBold : Font.Medium
                color: "#ffffff"
            }
        }
    }
}
