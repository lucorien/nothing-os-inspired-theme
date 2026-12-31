import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kcmutils as KCMUtils
import org.kde.plasma.private.sessions as Sessions

PlasmoidItem {
    id: root
    readonly property bool inPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal ||
                                    Plasmoid.formFactor === PlasmaCore.Types.Vertical
    Plasmoid.icon: "configure"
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
            accent: Kirigami.Theme.highlightColor
            onOpenModule: name => KCMUtils.KCMLauncher.openSystemSettings(name)
        }
    }
    Component {
        id: center
        ControlCenter {
            onOpenModule: name => KCMUtils.KCMLauncher.openSystemSettings(name)
            onPower: {
                root.expanded = false
                session.requestShutdown(Sessions.SessionManagement.ForcePrompt)
            }
        }
    }
}
