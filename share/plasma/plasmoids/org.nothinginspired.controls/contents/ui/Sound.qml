import QtQuick
import org.kde.plasma.private.volume
Item {
    SinkModel { id: sinks }
    readonly property var device: PreferredDevice.sink
    readonly property bool available: !!device
    readonly property bool muted: device?.muted ?? false
    readonly property real level: (device?.volume ?? 0) / 65536
    function change(amount) {
        if (!device) return
        device.volume = Math.round(amount * 65536)
        if (amount > 0) device.muted = false
    }
    function toggle() { if (device) device.muted = !device.muted }
}
