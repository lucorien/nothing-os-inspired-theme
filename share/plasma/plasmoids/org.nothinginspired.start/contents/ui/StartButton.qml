import QtQuick
import org.kde.kirigami as Kirigami

MouseArea {
    id: button
    PanelHighlights { anchors.fill: parent }
    implicitWidth: 32
    implicitHeight: 32
    property string iconName: "nothing-start-classic"
    property bool opened: false
    signal toggle()
    readonly property string keyName: iconName.split("/").pop().replace(/\.svg$/, "")
    readonly property bool dots: keyName === "nothing-menu"
    readonly property color ink: "#ffffff"
    readonly property color discColor: pressed ? "#114a9a" : opened || containsMouse ? "#1765d0" : "#8509090b"
    // Plasma reparents the compact item into its own focus scope.
    readonly property Item feedback: {
        for (let node = parent; node; node = node.parent) {
            if (node.objectName === "org.kde.desktop-CompactApplet" && node.expandedFeedback)
                return node.expandedFeedback
        }
        return null
    }
    Binding {
        target: button.feedback
        property: "visible"
        value: false
        when: button.feedback !== null
        restoreMode: Binding.RestoreBindingOrValue
    }
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Nothing Start"
    Accessible.onPressAction: toggle()
    onClicked: toggle()
    Keys.onPressed: event => {
        if ([Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            event.accepted = true
            if (!event.isAutoRepeat) button.toggle()
        }
    }
    Rectangle {
        id: disc
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        radius: width / 2
        color: button.discColor
        antialiasing: true
        border.width: 1
        border.color: "#44ffffff"
        Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
        visible: button.dots || button.keyName === "nothing-start-classic"
        Repeater {
            model: button.dots ? 9 : 4
            Rectangle {
                required property int index
                objectName: "start-part-" + index
                readonly property int n: button.dots ? 3 : 2
                readonly property real pitch: disc.width * (button.dots ? 12 : 20) / 64
                width: disc.width * (button.dots ? 8 : 16) / 64
                height: width
                x: (disc.width-width)/2 + (index%n-(n-1)/2)*pitch
                y: (disc.height-height)/2 + (Math.floor(index/n)-(n-1)/2)*pitch
                radius: button.dots ? width/2 : width/8
                color: button.ink
            }
        }
    }
    Kirigami.Icon {
        anchors.fill: parent
        visible: !disc.visible
        source: visible ? button.iconName : ""
    }
}
