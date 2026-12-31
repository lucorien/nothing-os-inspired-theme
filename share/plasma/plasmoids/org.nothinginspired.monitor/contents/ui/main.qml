import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    width: 410; height: 258
    fullRepresentation: Monitor {
        Layout.minimumWidth: 350
        Layout.minimumHeight: 244
        accent: Kirigami.Theme.highlightColor
    }
}
