import org.kde.kirigami as ThemeKit
import QtCore
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
PlasmoidItem {
    Settings {
        id: appearance
        property string accentHex: "#328bff"
        property bool wallpaper: false
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nothing-inspired/widgets.ini"
        property bool amoled: false
        property bool motion: true
        property bool alerts: true
        property bool gaming: true
        property int radius: 24
    }
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    width: 410; height: 212
    Loader {
        id: fullscreen
        active: appearance.gaming
        source: "Fullscreen.qml"
    }
    fullRepresentation: Monitor {
        live: visible && !fullscreen.item?.busy
        radius: appearance.radius
        color: appearance.amoled ? "#000000" : "#b508090c"
        accent: appearance.wallpaper ? ThemeKit.Theme.highlightColor : appearance.accentHex
        alerts: appearance.alerts
        motion: appearance.motion
        Layout.minimumWidth: 350
        Layout.minimumHeight: 196
    }
}
