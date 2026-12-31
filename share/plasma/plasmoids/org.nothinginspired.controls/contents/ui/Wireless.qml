import QtQuick
import org.kde.plasma.networkmanagement as NM
Item {
    NM.EnabledConnections { id: radios }
    NM.AvailableDevices { id: devices }
    NM.NetworkStatus { id: network }
    NM.Handler { id: handler }
    readonly property bool available: devices.wirelessDeviceAvailable && radios.wirelessHwEnabled && !NM.Configuration.airplaneModeEnabled
    readonly property bool on: available && radios.wirelessEnabled
    readonly property string info: network.activeConnections
    function toggle() { if (available) handler.enableWireless(!on) }
}
