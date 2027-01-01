import QtQuick

// Keep the visual outside Plasma rows and grids. Only the native applet handles clicks.
Canvas {
    id: face
    property bool motion: true
    TapHandler {
        id: tap
        parent: face.icon
        gesturePolicy: TapHandler.DragThreshold
        acceptedButtons: Qt.LeftButton
    }
    transform: PressFeedback { targetItem: face; pushed: tap.pressed; motion: face.motion }
    property color accent: "#328bff"
    onAccentChanged: requestPaint()
    required property Item icon
    required property string kind
    parent: icon?.Window.window?.contentItem ?? null
    readonly property point center: {
        if (!icon || !parent) return Qt.point(0,0)
        // Track movements of intermediate layouts too.
        for (let n=icon; n && n !== parent; n=n.parent) {
            n.x; n.y; n.scale; n.rotation
        }
        return icon.mapToItem(parent,icon.width/2,icon.height/2)
    }
    readonly property bool hot: pointer.hovered || !!icon?.active
    HoverHandler { id: pointer; parent: face.icon; blocking: false }
    Rectangle {
        anchors.centerIn: parent
        z: -1
        width: Math.min(34,Math.max(face.width,face.height)+6)
        height: width
        radius: width/2
        color: Qt.rgba(face.accent.r,face.accent.g,face.accent.b,0.68)
        visible: face.kind !== "clock"
        opacity: face.hot ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
    }
    objectName: "nothing-panel-symbol"
    enabled: false
    readonly property string value: kind === "clock" ? String(icon?.text ?? "").trim() : String(icon?.source ?? "")
    readonly property bool supported: kind !== "clock" || /^\d{1,2}:\d{2}(:\d{2})?$/.test(value)
    property bool painted: false
    visible: !!icon?.visible && supported
    x: center.x-width/2
    y: center.y-height/2
    width: icon ? icon.width : 0
    height: icon ? icon.height : 0
    z: 100
    Binding {
        target: face.icon
        property: "opacity"
        when: !!face.icon && face.visible && face.painted
        value: 0
        restoreMode: Binding.RestoreBindingOrValue
    }
    onValueChanged: requestPaint()
    onAvailableChanged: if (available) requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    Component.onCompleted: requestPaint()
    function clock(c) {
        const digits = [
            [14,17,17,17,17,17,14],[4,12,4,4,4,4,14],[14,17,1,2,4,8,31],
            [30,1,1,14,1,1,30],[2,6,10,18,31,2,2],[31,16,16,30,1,1,30],
            [6,8,16,30,17,17,14],[31,1,2,4,8,8,8],[14,17,17,14,17,17,14],
            [14,17,17,15,1,2,12]
        ]
        const cols = value.replace(/:/g,"").length * 6 + (value.split(":").length-1)*2 - 1
        const pitch = Math.min(width/cols,height/8,3.5)
        c.translate((width-cols*pitch)/2,(height-7*pitch)/2)
        for (const ch of value) {
            c.fillStyle = ch === ":" ? face.accent : "#f7f8fa"
            const rows = ch === ":" ? [0,0,1,0,1,0,0] : digits[Number(ch)]
            for (let r=0;r<7;r++) for (let x=0;x<5;x++) {
                if (!(rows[r] & (1<<x))) continue
                c.beginPath()
                c.arc(((ch === ":" ? 0 : 4-x)+0.5)*pitch,(r+0.5)*pitch,pitch*0.41,0,2*Math.PI)
                c.fill()
            }
            c.translate((ch === ":" ? 2 : 6)*pitch,0)
        }
    }
    onPaint: {
        if (!supported || width <= 0 || height <= 0) return
        const c = getContext("2d")
        c.reset()
        c.clearRect(0,0,width,height)
        c.fillStyle = c.strokeStyle = "#f7f8fa"
        if (kind === "clock") clock(c)
        else {
            const size = Math.min(width,height,24)
            c.translate((width-size)/2,(height-size)/2)
            c.scale(size/24,size/24)
            c.lineWidth = 1.8
            c.lineCap = c.lineJoin = "round"
            function line(...p) {
                c.beginPath()
                c.moveTo(p[0],p[1])
                for (let i=2;i<p.length;i+=2) c.lineTo(p[i],p[i+1])
                c.stroke()
            }
            function box(x,y,w,h) {
                c.beginPath()
                c.roundedRect(x,y,w,h,2,2)
                c.stroke()
            }
            if (kind === "clip") {
                box(5,5,14,16)
                c.fillRect(9,3,6,4)
                line(9,11,15,11)
                line(9,15,13,15)
            } else if (kind === "sound") {
                line(3,9,7,9,12,5,12,19,7,15,3,15,3,9)
                if (/muted|off/.test(value)) {
                    line(16,10,21,15)
                    line(16,15,21,10)
                } else {
                    const count = value.includes("low") ? 1 : value.includes("medium") ? 2 : 3
                    for (let i=0;i<count;i++) line(15+i*3,11-i*2,15+i*3,13+i*2)
                }
            } else if (kind === "wired") {
                box(3,4,18,13)
                line(12,17,12,20)
                line(8,20,16,20)
            } else if (kind === "trash") {
                line(4,6,20,6)
                line(9,4,15,4)
                line(6,7,7,20,17,20,18,7)
                if (value.includes("full")) { line(10,10,10,16); line(14,10,14,16) }
            } else if (kind === "files") {
                line(3,8,3,5,10,5,12,7,21,7,21,19,3,19,3,8)
                line(4,10,20,10)
                line(10,14,14,14)
            } else {
                if (kind === "down") { c.translate(24,24); c.rotate(Math.PI) }
                line(6,15,12,9,18,15)
            }
        }
        painted = true
    }
}
