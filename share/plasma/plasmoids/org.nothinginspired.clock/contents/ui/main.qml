import org.kde.kirigami as ThemeKit
import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    Settings {
        id: appearance
        property bool motion: true
        property string accentHex: "#328bff"
        property bool wallpaper: false
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nothing-inspired/widgets.ini"
        property bool amoled: false
        property int radius: 24
    }
    id: root
    width: 410
    height: 212
    Layout.minimumWidth: 350
    Layout.minimumHeight: 196
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation

    fullRepresentation: ClockFace {
        motion: appearance.motion
        black: appearance.amoled; corners: appearance.radius
        accent: appearance.wallpaper ? ThemeKit.Theme.highlightColor : appearance.accentHex
    }
}
