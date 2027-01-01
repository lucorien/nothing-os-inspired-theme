import QtQuick
import QtQuick.Controls.Basic as C

C.Slider {
    id: slider
    property bool motion: true
    property color themeAccent: "#328bff"
    property string glyph
    property string label
    property var service
    Accessible.name: label
    enabled: service?.available ?? false
    leftPadding: 44
    rightPadding: 58
    stepSize: 0.01
    value: service?.level ?? 0
    onMoved: service.change(value)
    handle: Item {}
    background: Rectangle {
        id: track
        transform: PressFeedback { targetItem: track; pushed: slider.pressed; motion: slider.motion }
        radius: height/2; color: "#222226"
        border.color: slider.visualFocus ? "white" : "transparent"
        Rectangle {
            x: slider.leftPadding; width: slider.availableWidth; height: 15
            anchors.verticalCenter: parent.verticalCenter
            radius: 8; color: "#444449"
            Rectangle {
                width: parent.width*slider.position; height: parent.height
                radius: Math.min(height,width)/2; color: slider.themeAccent
            }
        }
        Glyph {
            x: 13; anchors.verticalCenter: parent.verticalCenter
            width: 21; height: 21; source: slider.glyph
        }
        Text {
            anchors.right: parent.right; anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            color: "#fff"; font.family: "Geist"; font.pixelSize: 13
            text: slider.enabled ? Math.round(slider.value*100)+"%" : "—"
        }
    }
}
