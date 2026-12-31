import QtQuick
import QtQuick.Window

// Only decorate icon-only tasks sharing this Start button's panel.
// Leave task input, badges, drag and drop and the original artwork untouched.
Item {
    id: manager
    property var overlays: []
    component Highlight: Item {
        id: overlay
        required property Item task
        required property Item icon
        parent: icon ? icon.parent : null
        x: icon ? icon.x + (icon.width - width) / 2 : 0
        y: icon ? icon.y + (icon.height - height) / 2 : 0
        width: icon ? Math.min(icon.width, icon.height) : 0
        height: width
        enabled: false
        objectName: "nothing-task-disc"
        readonly property bool hover: !!task?.containsMouse
        readonly property bool current: !!task?.model?.IsActive && !task?.model?.IsMinimized
        readonly property bool wanted: (hover || current) && width > 0
        property int generation: 0
        property url imageUrl
        property bool ready: false
        function capture() {
            if (!wanted || !icon || !icon.visible || imageUrl.toString()) return
            const revision = ++generation
            icon.grabToImage(result => {
                if (revision !== generation || !result) return
                imageUrl = result.url
                art.loadImage(imageUrl)
                art.requestPaint()
            }, Qt.size(64,64))
        }
        function invalidate() {
            generation++
            ready = false
            if (imageUrl.toString()) art.unloadImage(imageUrl)
            imageUrl = ""
            if (wanted) retry.restart()
        }
        Timer { id: retry; interval: 65; onTriggered: overlay.capture() }
        Connections {
            target: overlay.icon
            ignoreUnknownSignals: true
            function onSourceChanged() { overlay.invalidate() }
        }
        onWantedChanged: if (wanted) Qt.callLater(capture)
        onHoverChanged: if (ready) art.requestPaint()
        Component.onCompleted: Qt.callLater(capture)
        Canvas {
            id: art
            opacity: overlay.wanted && overlay.ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            anchors.centerIn: parent
            width: 64; height: 64; scale: overlay.width / 64
            contextType: "2d"
            onImageLoaded: requestPaint()
            onPaint: {
                const url = overlay.imageUrl
                if (!url.toString() || !isImageLoaded(url)) return
                const ctx = getContext("2d")
                ctx.reset()
                ctx.clearRect(0,0,64,64)
                ctx.drawImage(url,0,0,64,64)
                const pixels = ctx.getImageData(0,0,64,64)
                const data = pixels.data
                const base = overlay.hover ? [23,101,208] : [255,255,255]
                const ink = overlay.hover ? 255 : 0
                let peak = 0
                for (let i=0; i<data.length; i+=4) {
                    const x = (i/4)%64 - 31.5
                    const y = Math.floor(i/256) - 31.5
                    const mask = data[i+3]*(0.299*data[i]+0.587*data[i+1]+0.114*data[i+2])/65025
                    peak = Math.max(peak,mask)
                    for (let c=0;c<3;c++) data[i+c] = Math.round(base[c]+(ink-base[c])*mask)
                    data[i+3] = Math.round(255*Math.max(0,Math.min(1,32-Math.sqrt(x*x+y*y))))
                }
                ctx.clearRect(0,0,64,64)
                if (peak < 0.1) { overlay.ready = false; art.unloadImage(url); overlay.imageUrl = ""; return }
                ctx.putImageData(pixels,0,0,0,0,64,64)
                overlay.ready = true
            }
        }
        Rectangle {
            objectName: "nothing-task-ring"
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            antialiasing: true
            border.width: 1
            border.color: overlay.current && !overlay.hover ? "#30000000" : "#44ffffff"
        }
    }
    Component { id: factory; Highlight {} }
    function scan() {
        const panel = manager.Window.window?.contentItem
        if (!panel) return
        const keep = []
        function visit(node) {
            if (!node.visible || node === manager || node.objectName === "nothing-task-disc") return
            if (node.tasksRoot?.iconsOnly && !node.inPopup && node.model && node.containsMouse !== undefined) {
                for (const box of node.children) {
                    for (const glyph of box.children) {
                        if (glyph.source === undefined || glyph.active === undefined || glyph.width <= 0) continue
                        const existing = manager.overlays.find(o => o && o.icon === glyph && o.task === node)
                        const item = existing || factory.createObject(manager, {task:node, icon:glyph})
                        if (item) keep.push(item)
                        return
                    }
                }
                return
            }
            for (const child of node.children) visit(child)
        }
        visit(panel)
        for (const old of overlays) if (old && !keep.includes(old)) old.destroy()
        overlays = keep
    }
    Timer { running: manager.visible; interval: 1200; repeat: true; triggeredOnStart: true; onTriggered: manager.scan() }
}
