import QtQuick

// Keep fast taps visible without delaying the actual action.
Scale {
    id: feedback
    required property Item targetItem
    required property bool pushed
    required property bool motion
    property real depth: Math.min(0.06, 4 / Math.max(1, targetItem.width))
    property Timer hold: Timer { interval: 80 }
    onPushedChanged: if (pushed && motion) hold.restart()
    onMotionChanged: if (!motion) hold.stop()
    readonly property bool compressed: motion && (pushed || hold.running)
    property real factor: compressed ? 1 - depth : 1
    Behavior on factor {
        enabled: feedback.motion
        NumberAnimation { duration: feedback.compressed ? 75 : 150; easing.type: Easing.OutCubic }
    }
    origin.x: targetItem.width / 2
    origin.y: targetItem.height / 2
    xScale: factor
    yScale: factor
}
