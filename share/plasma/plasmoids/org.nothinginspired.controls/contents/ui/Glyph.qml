import QtQuick
import QtQuick.Shapes

Item {
    id: icon
    required property string source
    property color color: "white"
    readonly property var paths: ({
        "network-wireless-symbolic":"M2 8 Q12 -1 22 8 M5 12 Q12 5.5 19 12 M8 16 Q12 12 16 16 M12 20 h.1",
        "preferences-system-bluetooth-symbolic":"M5 6 L18 17 L12 22 V2 L18 7 L5 18",
        "notifications-disabled":"M19 16 A9 9 0 0 1 8 3 A10 10 0 1 0 21 15 Z",
        "view-grid":"M5 5 h.1 M12 5 h.1 M19 5 h.1 M5 12 h.1 M12 12 h.1 M19 12 h.1 M5 19 h.1 M12 19 h.1 M19 19 h.1",
        "video-display":"M3 4 H21 V17 H3 Z M12 17 V21 M8 21 H16",
        "audio-headphones":"M3 16 V12 A9 9 0 0 1 21 12 V16 M3 13 H7 V20 H3 Z M21 13 H17 V20 H21 Z",
        "audio-volume-high":"M3 9 H7 L12 5 V19 L7 15 H3 Z M16 9 Q19 12 16 15 M19 6 Q25 12 19 18",
        "audio-volume-muted":"M3 9 H7 L12 5 V19 L7 15 H3 Z M16 10 L21 15 M21 10 L16 15",
        "video-display-brightness":"M17 12 A5 5 0 1 1 7 12 A5 5 0 1 1 17 12 M12 2 V4 M12 20 V22 M2 12 H4 M20 12 H22 M5 5 L6 6 M18 18 L19 19 M5 19 L6 18 M18 6 L19 5",
        "media-skip-backward":"M18 5 L8 12 L18 19 Z M5 5 V19",
        "media-skip-forward":"M6 5 L16 12 L6 19 Z M19 5 V19",
        "media-playback-start":"M7 5 L19 12 L7 19 Z",
        "media-playback-pause":"M8 5 V19 M16 5 V19",
        "configure":"M3 7 H6 M10 7 H21 M3 17 H14 M18 17 H21 M10 7 A2 2 0 1 0 6 7 A2 2 0 1 0 10 7 M18 17 A2 2 0 1 0 14 17 A2 2 0 1 0 18 17",
        "system-shutdown":"M12 2 V12 M6 6 A9 9 0 1 0 18 6"
    })
    Shape {
        width: 24; height: 24; anchors.centerIn: parent
        scale: Math.min(icon.width,icon.height)/24
        ShapePath {
            strokeColor: icon.color
            strokeWidth: icon.source === "view-grid" || icon.source.endsWith("pause") ? 3.6 : 1.9
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            fillColor: icon.source.startsWith("media-") && !icon.source.endsWith("pause") ? icon.color : "transparent"
            PathSvg { path: icon.paths[icon.source] ?? "" }
        }
    }
}
