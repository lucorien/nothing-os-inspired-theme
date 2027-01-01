import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

MouseArea {
    id: button
    // Reserve room for the divider without stretching the launcher artwork.
    property color manualAccent: "#328bff"
    readonly property color tint: wallpaperAccent ? Kirigami.Theme.highlightColor : manualAccent
    readonly property color activeFill: Qt.colorEqual(tint,"#328bff") ? "#1765d0" : Qt.darker(tint,1.3)
    property bool wallpaperAccent: false
    property bool motion: true
    property bool horizontalPanel: false
    readonly property int sectionGap: horizontalPanel ? 20 : 0
    Layout.minimumWidth: horizontalPanel ? height + sectionGap : 0
    Layout.preferredWidth: horizontalPanel ? height + sectionGap : implicitWidth
    PanelHighlights {
        accent: button.tint
        motion: button.motion
        anchors.fill: parent
        anchors.rightMargin: button.sectionGap / 2
    }
    implicitWidth: 32
    implicitHeight: 32
    property string iconName: "nothing-start-classic"
    property bool opened: false
    signal toggle()
    readonly property string keyName: iconName.split("/").pop().replace(/\.svg$/, "")
    readonly property bool dots: keyName === "nothing-menu"
    readonly property color ink: "#ffffff"
    readonly property color discColor: pressed ? Qt.darker(activeFill,1.35) : opened || containsMouse ? activeFill : "#8509090b"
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
        transform: PressFeedback { targetItem: disc; pushed: button.pressed; motion: button.motion }
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        radius: width / 2
        color: button.discColor
        antialiasing: true
        Behavior on color { enabled: button.motion; ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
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
        id: customIcon
        transform: PressFeedback { targetItem: customIcon; pushed: button.pressed; motion: button.motion }
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height)
        height: width
        visible: !disc.visible
        source: visible ? button.iconName : ""
    }
}
