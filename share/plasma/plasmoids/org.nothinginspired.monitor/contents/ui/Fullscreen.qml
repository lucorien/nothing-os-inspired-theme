import QtQuick
import QtQml.Models
import org.kde.taskmanager as Tasks

// Unload sensor probes only while a fullscreen window has focus.
Item {
    id: root
    property bool busy: false
    function refresh() {
        for (let i = 0; i < windows.count; ++i) {
            if (windows.objectAt(i)?.foreground) { busy = true; return }
        }
        busy = false
    }
    Instantiator {
        id: windows
        model: Tasks.TasksModel { groupMode: Tasks.TasksModel.GroupDisabled }
        onObjectAdded: Qt.callLater(root.refresh)
        onObjectRemoved: Qt.callLater(root.refresh)
        delegate: QtObject {
            readonly property bool foreground: !!model.IsActive && !!model.IsFullScreen
            onForegroundChanged: Qt.callLater(root.refresh)
        }
    }
}
