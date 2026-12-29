import QtQuick

Rectangle {
    id: screen
    color: "#060607"
    property int stage: 0

    Grid {
        columns: 3
        spacing: 9
        anchors.centerIn: parent
        Repeater {
            model: 9
            delegate: Rectangle {
                required property int index
                width: 14
                height: 14
                radius: 7
                color: index === 4 ? "#ff5457" : "#f4f4f4"
                opacity: index === 4 || screen.stage >= 6 || (index * 5 % 9) < (screen.stage * 1.5) ? 1 : 0.18
                Behavior on opacity { NumberAnimation { duration: 190 } }
            }
        }
    }
}
