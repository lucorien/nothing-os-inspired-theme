import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.kcmutils as KCMUtils

PlasmoidItem {
    width: 432
    height: 276
    Layout.minimumWidth: 324
    Layout.minimumHeight: 207
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Dashboard {
        accent: Kirigami.Theme.highlightColor
        onOpenModule: name => KCMUtils.KCMLauncher.openSystemSettings(name)
    }
}
