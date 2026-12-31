import QtQuick

Rectangle {
    id: screen
    color: "#060607"
    property int stage: 0
    Image {
        anchors.fill: parent
        source: "../../../../../wallpapers/NothingSignal/contents/images/" +
                (width > height * 2 ? "3440x1440.jpg" : "3840x2160.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.72
    }
    Rectangle {
        anchors.centerIn: parent
        width: 184; height: 184; radius: 42
        color: "#99060709"; border.color: "#42ffffff"
        Grid {
            columns: 3; spacing: 10
            anchors.centerIn: parent
            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    width: 16; height: 16; radius: 8
                    color: index === 4 ? "#ff4646" : "white"
                    opacity: index === 4 || screen.stage >= 6 || (index*5%9) < screen.stage*1.5 ? 1 : 0.2
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }
            }
        }
    }
}
