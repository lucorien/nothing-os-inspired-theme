import org.kde.kirigami as Kirigami
import QtQuick
import QtQuick.Controls.Basic as Controls

Controls.AbstractButton {
    id: button
    property string symbol: ""
    property bool selected: false
    property bool badge: false
    property bool prominent: false
    property real textSize: 14
    hoverEnabled: true
    implicitWidth: body.implicitWidth + 32
    implicitHeight: 40
    opacity: enabled ? 1 : 0.38
    Accessible.name: text
    background: Rectangle {
        radius: height / 2
        color: button.down ? "#48ffffff" : button.selected ? Kirigami.Theme.highlightColor :
            button.hovered ? "#32ffffff" : button.prominent ? "#28ffffff" : "transparent"
        border.color: button.visualFocus ? Kirigami.Theme.highlightColor : "transparent"
        border.width: 2
        Behavior on color { ColorAnimation { duration: 100 } }
    }
    contentItem: Item {
        implicitWidth: body.implicitWidth
        implicitHeight: body.implicitHeight
        Row {
            id: body
            anchors.centerIn: parent
            spacing: 8
            Rectangle {
                visible: button.badge && button.selected
                width: 7; height: 7; radius: 4; color: Kirigami.Theme.highlightedTextColor; opacity: 0.8
                anchors.verticalCenter: parent.verticalCenter
            }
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
                color: button.selected && !button.down ? Kirigami.Theme.highlightedTextColor : "#f7f7f8"
            }
        }
    }
}
