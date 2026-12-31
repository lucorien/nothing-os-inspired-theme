import QtQuick
import org.kde.plasma.private.brightnesscontrolplugin
Item {
    ScreenBrightnessControl { id: screens }
    Repeater {
        id: displays
        model: screens.displays
        delegate: Item {
            required property string displayName
            required property int brightness
            required property int maxBrightness
        }
    }
    readonly property var first: displays.count ? displays.itemAt(0) : null
    readonly property bool available: (first?.maxBrightness ?? 0) > 0
    readonly property real level: available ? first.brightness / first.maxBrightness : 0
    function change(amount) {
        if (available) screens.setBrightness(first.displayName, Math.max(1,Math.round(first.maxBrightness*amount)))
    }
}
