import QtQuick
import org.kde.bluezqt as Blue
Item {
    readonly property bool available: Blue.Manager.operational
    readonly property bool on: Blue.Manager.bluetoothOperational
    function toggle() {
        if (on) Blue.Manager.bluetoothBlocked = true
        else {
            Blue.Manager.bluetoothBlocked = false
            for (const adapter of Blue.Manager.adapters) adapter.powered = true
        }
    }
}
