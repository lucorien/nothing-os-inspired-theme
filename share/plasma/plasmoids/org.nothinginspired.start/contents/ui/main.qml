import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions

PlasmoidItem {
    Settings {
        id: appearance
        property string accentHex: "#328bff"
        property bool wallpaper: false
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nothing-inspired/widgets.ini"
        property bool motion: true
        property bool autoHeight: true
    }
    id: root
    readonly property string idleIcon: Plasmoid.configuration.icon || "nothing-start-classic"
    Plasmoid.icon: root.idleIcon
    compactRepresentation: StartButton {
        manualAccent: appearance.accentHex
        wallpaperAccent: appearance.wallpaper
        motion: appearance.motion
        horizontalPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        iconName: root.idleIcon
        opened: root.expanded
        onToggle: root.expanded = !root.expanded
    }
    preferredRepresentation: compactRepresentation
    switchWidth: 450
    switchHeight: 450
    readonly property string userName: decodeURIComponent(StandardPaths.writableLocation(StandardPaths.HomeLocation)
        .toString().replace(/\/+$/, "").split("/").pop()) || "User"
    Settings {
        id: pins
        category: "Start-" + Plasmoid.id
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/nothing-inspired/favorites.ini"
        property string order: "[]"
    }
    property var allApps: null
    function reloadApps() {
        allApps = catalog.count > 0 ? catalog.modelForRow(0) : null
    }
    Component.onCompleted: {
        if (Plasmoid.hasOwnProperty("activationTogglesExpanded")) Plasmoid.activationTogglesExpanded = true
        Qt.callLater(reloadApps)
    }
    onExpandedChanged: {
        if (expanded) {
            reloadApps()
            if (fullRepresentationItem) fullRepresentationItem.begin()
        }
    }

    Kicker.RootModel {
        id: catalog
        appletInterface: root
        autoPopulate: false
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: false
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        Component.onCompleted: {
            favoritesModel.initForClient("org.nothinginspired.start.favorites.instance-" + Plasmoid.id)
            refresh()
        }
    }
    Connections {
        target: catalog
        ignoreUnknownSignals: true
        function onModelReset() { Qt.callLater(root.reloadApps) }
        function onCountChanged() { Qt.callLater(root.reloadApps) }
    }
    Sessions.SessionManagement { id: session }
    AppFeed { id: favoritesFeed; model: catalog.favoritesModel }
    AppFeed { id: appsFeed; model: root.allApps }
    fullRepresentation: StartView {
        orderJson: pins.order
        onReordered: order => { pins.order = order; pins.sync() }
        manualAccent: appearance.accentHex
        wallpaperAccent: appearance.wallpaper
        motion: appearance.motion
        autoHeight: appearance.autoHeight
        adaptiveIcons: Plasmoid.configuration.adaptiveIcons
        userName: root.userName
        favorites: favoritesFeed.entries
        applications: appsFeed.entries
        canLock: session.canLock
        canLogout: session.canLogout
        canSwitchUser: session.canSwitchUser
        canSleep: session.canSuspend
        canRestart: session.canReboot
        canPowerOff: session.canShutdown
        onDismiss: root.expanded = false
        onRunApp: (row, fromFavorites) => {
            const src = fromFavorites ? catalog.favoritesModel : root.allApps
            if (src && row >= 0 && row < src.count) {
                src.trigger(row, "", null)
                root.expanded = false
            }
        }
        onChangeFavorite: (key, add) => {
            if (!key) return
            if (add) catalog.favoritesModel.addFavorite(key)
            else catalog.favoritesModel.removeFavorite(key)
        }
        onPower: (action) => {
            root.expanded = false
            if (action === "lock" && session.canLock) session.lock()
            else if (action === "logout" && session.canLogout)
                session.requestLogout(Sessions.SessionManagement.ForcePrompt)
            else if (action === "switch" && session.canSwitchUser) session.switchUser()
            else if (action === "sleep" && session.canSuspend) session.suspend()
            else if (action === "restart" && session.canReboot)
                session.requestReboot(Sessions.SessionManagement.ForcePrompt)
            else if (action === "off" && session.canShutdown)
                session.requestShutdown(Sessions.SessionManagement.ForcePrompt)
        }
    }
}
