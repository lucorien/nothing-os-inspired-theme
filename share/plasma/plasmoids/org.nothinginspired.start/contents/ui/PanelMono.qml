import QtQuick
import QtQuick.Window
import QtQuick.Effects

// Limit the effect to the icon in each stock Plasma Task delegate.
// The launcher, popup menus, badges and system tray keep their own colors.
Item {
    id: controller
    property var owned: []
    Component {
        id: grayscale
        MultiEffect { saturation: -1 }
    }
    function visit(node, found) {
        if (!node || !node.visible || node === controller) return
        if (node.tasksRoot && node.inPopup === false && node.isWindow !== undefined
                && node.appId !== undefined) {
            for (const box of node.children) {
                if (box.source === undefined || !String(box.source).endsWith("TaskBadgeOverlay.qml")) continue
                for (const icon of box.children) {
                    if (icon.source === undefined || icon.active === undefined || !icon.visible) continue
                    if (!icon.layer.enabled && !icon.layer.effect) {
                        icon.layer.effect = grayscale
                        icon.layer.enabled = true
                    }
                    if (icon.layer.effect === grayscale) found.push(icon)
                }
            }
            return
        }
        for (const child of node.children) visit(child, found)
    }
    function update(found) {
        for (const icon of owned) {
            if (icon && !found.includes(icon) && icon.layer.effect === grayscale) {
                icon.layer.enabled = false
                icon.layer.effect = null
            }
        }
        owned = found
    }
    Timer {
        repeat: true
        triggeredOnStart: true
        interval: 1000
        running: !!controller.parent?.panelWindow && controller.parent.panelWindow.visible
        onTriggered: {
            const found = []
            controller.visit(controller.parent.panelWindow.contentItem, found)
            controller.update(found)
        }
    }
    Component.onDestruction: update([])
}
