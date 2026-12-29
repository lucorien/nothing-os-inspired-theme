import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    width: 384
    height: 208
    Layout.minimumWidth: 288
    Layout.minimumHeight: 156
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: ClockFace {
        accent: Kirigami.Theme.highlightColor
    }
}
