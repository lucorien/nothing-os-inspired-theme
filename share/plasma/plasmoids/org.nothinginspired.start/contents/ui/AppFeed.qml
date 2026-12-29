import QtQuick
import QtQml.Models

// Project Kicker roles into light records, retaining each original row for launch.
Instantiator {
    id: feed
    property var entries: []
    function collect() {
        const batch = []
        for (let i = 0; i < count; ++i) {
            const item = objectAt(i)
            if (item && item.label) batch.push({ label: item.label, glyph: item.glyph,
                                                key: item.key, row: i })
        }
        entries = batch
    }
    function later() { Qt.callLater(collect) }
    onObjectAdded: later()
    onObjectRemoved: later()
    onModelChanged: later()
    delegate: QtObject {
        readonly property string label: String(model.display || "")
        readonly property var glyph: model.decoration
        readonly property string key: String(model.favoriteId || model.url || "")
        onLabelChanged: feed.later()
        onGlyphChanged: feed.later()
        onKeyChanged: feed.later()
        readonly property int position: index
        onPositionChanged: feed.later()
    }
}
