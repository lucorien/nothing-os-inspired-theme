import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: Qt.locale().name.startsWith("pl") ? "Wygląd" : "Appearance"
        icon: "preferences-desktop-color"
        source: "configAppearance.qml"
    }
}
