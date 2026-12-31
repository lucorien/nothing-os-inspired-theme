import QtQuick
import QtQuick.Controls.Basic as C

C.Slider {
    id: slider
    property string glyph
    property string label
    property var service
    Accessible.name: label
    enabled: service?.available ?? false
    padding: 0
    stepSize: 0.01
    value: service?.level ?? 0
    onMoved: service.change(value)
    handle: Item {}
    background: Rectangle {
        radius: height/2; color: "#303032"
        border.color: slider.visualFocus ? "white" : "transparent"
        Rectangle {
            width: parent.width*slider.position; height: parent.height
            radius: Math.min(height,width)/2; color: "white"
        }
        Glyph {
            x: 14; anchors.verticalCenter: parent.verticalCenter
            width: 21; height: 21; source: slider.glyph
            color: slider.position * parent.width > 24 ? "black" : "white"
        }
        Text {
            anchors.centerIn: parent; visible: !slider.enabled
            color: "#ccc"; text: slider.label + "  —"
        }
    }
}
