import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    width: 410
    height: 212
    Layout.minimumWidth: 350
    Layout.minimumHeight: 196
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: ClockFace {
        accent: "#328bff"
    }
}
