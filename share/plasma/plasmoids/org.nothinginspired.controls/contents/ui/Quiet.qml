import QtQuick
import plasma.applet.org.kde.plasma.notifications as Notifications
Item {
    readonly property bool on: Notifications.Globals.inhibited
    function toggle() { Notifications.Globals.toggleDoNotDisturbMode() }
}
