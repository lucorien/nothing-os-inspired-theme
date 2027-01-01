import org.kde.kirigami as ThemeKit
import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.private.sessions as Sessions

PlasmoidItem {
    Settings {
        id: appearance
        property bool motion: true
        property bool wallpaper: false
        property string accentHex: "#328bff"
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nothing-inspired/widgets.ini"
        property bool amoled: false
        property int radius: 24
    }
    id: root
    readonly property color themeAccent: appearance.wallpaper ? ThemeKit.Theme.highlightColor : appearance.accentHex
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ||
                                    Plasmoid.formFactor === PlasmaCore.Types.Vertical
    Plasmoid.icon: "configure"
    compactRepresentation: MouseArea {
        id: compactButton
        transform: PressFeedback { targetItem: compactButton; pushed: compactButton.pressed; motion: appearance.motion }
        implicitWidth: 32; implicitHeight: 32
        Layout.minimumWidth: 24; Layout.minimumHeight: 24
        Accessible.name: "Nothing Controls"
        Accessible.role: Accessible.Button
        Accessible.onPressAction: root.expanded = !root.expanded
        onClicked: root.expanded = !root.expanded
        hoverEnabled: true
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(36,parent.width,parent.height); height: width; radius: width/2
            color: parent.pressed ? Qt.darker(root.themeAccent,1.75) : root.expanded || parent.containsMouse ? Qt.darker(root.themeAccent,1.3) : "transparent"
            Behavior on color { ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
        }
        Glyph { anchors.centerIn: parent; width: Math.min(26,parent.width,parent.height); height: width; source: "configure" }
    }
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    switchWidth: inPanel ? 10000 : 1
    switchHeight: inPanel ? 10000 : 1
    width: 432
    height: 276
    Sessions.SessionManagement { id: session }
    fullRepresentation: Loader {
        Layout.minimumWidth: root.inPanel ? 336 : 324
        Layout.minimumHeight: root.inPanel ? 496 : 207
        Layout.preferredWidth: root.inPanel ? 400 : 432
        Layout.preferredHeight: root.inPanel ? 590 : 276
        sourceComponent: root.inPanel ? center : desktop
    }
    Component {
        id: desktop
        Dashboard {
            motion: appearance.motion
            accent: root.themeAccent
            black: appearance.amoled; corners: appearance.radius
            onOpenModule: name => KCMUtils.KCMLauncher.openSystemSettings(name)
        }
    }
    Component {
        id: center
        ControlCenter {
            motion: appearance.motion
            themeAccent: root.themeAccent
            color: appearance.amoled ? "#000000" : "#c908090c"
            radius: appearance.radius
            onOpenModule: name => KCMUtils.KCMLauncher.openSystemSettings(name)
            onPower: {
                root.expanded = false
                session.requestShutdown(Sessions.SessionManagement.ForcePrompt)
            }
        }
    }
}
