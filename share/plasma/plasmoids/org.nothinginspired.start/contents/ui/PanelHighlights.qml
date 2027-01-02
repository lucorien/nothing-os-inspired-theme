import QtQuick
import QtQuick.Window

// Only decorate icon-only tasks sharing this Start button's panel.
// Leave task input, badges, drag and drop and the original artwork untouched.
Item {
    id: manager
    property var overlays: []
    property color accent: "#328bff"
    property bool motion: true
    property Item taskGroup
    function schedule() { if (visible) deferred.restart() }
    Timer { id: deferred; interval: 70; onTriggered: manager.scan() }
    Connections {
        target: manager.Window.window?.contentItem ?? null
        function onWidthChanged() { manager.schedule() }
        function onHeightChanged() { manager.schedule() }
        function onChildrenChanged() { manager.schedule() }
    }
    Connections {
        target: manager.taskGroup
        function onChildrenChanged() { manager.schedule() }
        function onWidthChanged() { manager.schedule() }
    }
    Connections {
        target: manager.statusGroup
        function onChildrenChanged() { manager.schedule() }
        function onWidthChanged() { manager.schedule() }
    }
    Connections {
        target: manager.clockGroup
        function onChildrenChanged() { manager.schedule() }
        function onVisibleChanged() { manager.schedule() }
    }
    property Item statusGroup
    property Item clockGroup
    component Divider: Rectangle {
        required property Item source
        property bool trailing: false
        parent: manager.Window.window?.contentItem ?? null
        readonly property point edge: {
            if (!source || !parent) return Qt.point(0,0)
            for (let n=source; n && n !== parent; n=n.parent) { n.x; n.y }
            return source.mapToItem(parent, trailing ? source.width : 0, source.height/2)
        }
        x: Math.round(edge.x) - (trailing ? 0 : 1)
        y: Math.round(edge.y - height/2)
        visible: !!source?.visible && !!parent && parent.width > parent.height && x > 0
        enabled: false
        width: 1; height: 24; color: "#38ffffff"; z: 90
    }
    Divider { source: manager; trailing: true }
    Divider { source: manager.statusGroup }
    Divider { source: manager.clockGroup; height: 20 }
    component Highlight: Item {
        id: overlay
        // Observe native task presses without taking the drag or click grab.
        TapHandler {
            id: tap
            parent: overlay.task
            gesturePolicy: TapHandler.DragThreshold
            acceptedButtons: Qt.LeftButton
        }
        transform: PressFeedback { targetItem: overlay; pushed: tap.pressed; motion: manager.motion; depth: 0.1 }
        scale: manager.motion && hover ? 1.08 : 1
        Behavior on scale { enabled: manager.motion; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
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
        readonly property bool running: !!task?.model?.IsWindow || !!task?.model?.IsGroupParent
        readonly property string mode: hover ? "hover" : current ? "active" : running ? "running" : "idle"
        readonly property bool wanted: mode !== "idle" && width > 0
        property int generation: 0
        property url imageUrl
        property var snapshot
        property bool ready: false
        function capture() {
            if (!wanted || !icon || !icon.visible || imageUrl.toString()) return
            const revision = ++generation
            icon.grabToImage(result => {
                if (revision !== generation || !result) return
                snapshot = result // Keep the grab alive while Canvas loads its URL.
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
            snapshot = null
            if (wanted) retry.restart()
        }
        Timer { id: retry; interval: 65; onTriggered: overlay.capture() }
        Connections {
            target: overlay.icon
            ignoreUnknownSignals: true
            function onSourceChanged() { overlay.invalidate() }
        }
        onWantedChanged: if (wanted) Qt.callLater(capture)
        // Animate the glass independently of the cached white icon mask.
        Canvas {
            id: glow
            property color tint: manager.accent
            onTintChanged: requestPaint()
            anchors.centerIn: parent
            width: 84; height: 84; scale: overlay.width / 64
            opacity: overlay.hover ? 1 : 0
            Behavior on opacity { enabled: manager.motion; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0,0,84,84)
                const light = ctx.createRadialGradient(42,42,0,42,42,42)
                light.addColorStop(0, Qt.rgba(tint.r,tint.g,tint.b,0.12))
                light.addColorStop(0.73, Qt.rgba(tint.r,tint.g,tint.b,0.24))
                light.addColorStop(1, Qt.rgba(tint.r,tint.g,tint.b,0))
                ctx.fillStyle = light
                ctx.fillRect(0,0,84,84)
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            border.width: 0
            antialiasing: true
            color: overlay.hover ? Qt.rgba(manager.accent.r,manager.accent.g,manager.accent.b,173/255) : overlay.current ? "#44e5efff" : "#20e5efff"
            opacity: overlay.wanted ? 1 : 0
            Behavior on color { enabled: manager.motion; ColorAnimation { duration: 170; easing.type: Easing.OutCubic } }
            Behavior on opacity { enabled: manager.motion; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
        }
        Component.onCompleted: Qt.callLater(capture)
        Canvas {
            id: art
            opacity: overlay.wanted && overlay.ready ? 1 : 0
            Behavior on opacity { enabled: manager.motion; NumberAnimation { duration: 170; easing.type: Easing.OutCubic } }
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
                let peak = 0
                for (let i=0; i<data.length; i+=4) {
                    const x = (i/4)%64 - 31.5
                    const y = Math.floor(i/256) - 31.5
                    const mask = data[i+3]*(0.299*data[i]+0.587*data[i+1]+0.114*data[i+2])/65025
                    peak = Math.max(peak,mask)
                    data[i] = data[i+1] = data[i+2] = 255
                    data[i+3] = Math.round(255*mask*Math.max(0,Math.min(1,32-Math.sqrt(x*x+y*y))))
                }
                ctx.clearRect(0,0,64,64)
                if (peak < 0.1) { overlay.ready = false; art.unloadImage(url); overlay.imageUrl = ""; overlay.snapshot = null; return }
                ctx.putImageData(pixels,0,0,0,0,64,64)
                overlay.ready = true
            }
        }
    }
    Component { id: factory; Highlight {} }
    Component { id: symbolFactory; PanelSymbol { accent: manager.accent; motion: manager.motion } }
    function symbol(node, owner) {
        if (owner === "digitalclock" && node.font !== undefined && /^\d{1,2}:\d{2}(:\d{2})?$/.test(String(node.text).trim())) return "clock"
        if (node.source === undefined || node.active === undefined) return ""
        const name = String(node.source).replace(/-symbolic$/, "")
        if (owner === "folder" || owner === "showdesktop" || owner === "minimizeall") return "files"
        if (owner === "trash" && /^user-trash(-full)?$/.test(name)) return "trash"
        if (owner !== "systemtray") return ""
        if (/^(klipper|edit-paste|edit-copy|clipboard|user-clipboard)$/.test(name)) return "clip"
        if (/^audio-volume-(high|medium|low|muted|off)$/.test(name)) return "sound"
        if (/^network-wired(-activated|model100|model1000)?$/.test(name)) return "wired"
        if (/^(arrow|go|expand|pan)-up$/.test(name)) return "up"
        if (/^(arrow|go|expand|pan)-down$/.test(name)) return "down"
        return ""
    }
    // Hide only a thin panel-edge marker aligned with a decorated status icon.
    Component {
        id: edgeFactory
        Binding {
            required property Item stripe
            required property Item panel
            target: stripe
            property: "opacity"
            restoreMode: Binding.RestoreBindingOrValue
            value: 0
            when: {
                if (!stripe || !panel || !stripe.visible || stripe.color.b <= stripe.color.r + 0.15 || stripe.height <= 0 || stripe.height > 4) return false
                const pt = stripe.mapToItem(panel,stripe.width/2,stripe.height/2)
                if (Math.min(pt.y,panel.height-pt.y)>12) return false
                return manager.overlays.some(o => o && o.kind && o.kind !== "clock" &&
                    o.visible && Math.abs(o.center.x-pt.x) <= stripe.width/2)
            }
        }
    }
    property var markers: []
    function scan() {
        const panel = manager.Window.window?.contentItem
        if (!panel) return
        const keep = [], edges = []
        const byIcon = new Map(), byStripe = new Map()
        for (const o of overlays) if (o && o.icon) byIcon.set(o.icon,o)
        for (const b of markers) if (b && b.stripe) byStripe.set(b.stripe,b)
        let controls = null, tray = null, clock = null, tasks = null
        function visit(node, owner) {
            if (node.objectName === "nothing-panel-symbol") return
            if (node.height > 0 && node.height <= 4 && node.width >= 12 &&
                    node.width <= 56 && node.color?.b !== undefined) {
                const binding = byStripe.get(node) ||
                    edgeFactory.createObject(manager,{stripe:node,panel:panel})
                if (binding) edges.push(binding)
            }
            const plugin = node.plasmoid?.pluginName || node.applet?.pluginName || node.applet?.plasmoid?.pluginName || node.pluginName
            if (plugin && owner !== "systemtray") owner = String(plugin).split(".").pop()
            if (plugin && node.visible && node.width > 0 && node.height > 0) {
                if (owner === "controls" && !controls) controls = node
                if (owner === "systemtray" && !tray) tray = node
                if (owner === "digitalclock" && !clock) clock = node
            }
            if (owner && node.visible && node.width > 0 && node.height > 0) {
                const kind = symbol(node,owner)
                if (kind) {
                    const candidate = byIcon.get(node)
                    const old = candidate?.kind === kind && candidate
                    const item = old || symbolFactory.createObject(manager,{icon:node,kind:kind})
                    if (item) keep.push(item)
                    return
                }
            }
            if (!node.visible || node === manager || node.objectName === "nothing-task-disc") return
            if (node.tasksRoot?.iconsOnly && !node.inPopup && node.model && node.containsMouse !== undefined) {
                tasks = node.parent
                for (const box of node.children) {
                    for (const glyph of box.children) {
                        if (glyph.source === undefined || glyph.active === undefined || glyph.width <= 0) continue
                        const candidate = byIcon.get(glyph)
                        const existing = candidate?.task === node && candidate
                        const item = existing || factory.createObject(manager, {task:node, icon:glyph})
                        if (item) keep.push(item)
                        return
                    }
                }
                return
            }
            for (const child of node.children) visit(child,owner)
        }
        visit(panel)
        taskGroup = tasks
        statusGroup = controls || tray
        clockGroup = clock
        function changed(previous, next) {
            if (previous.length === next.length && next.every((item,i) => item === previous[i])) return false
            const retained = new Set(next)
            for (const item of previous) if (item && !retained.has(item)) item.destroy()
            return true
        }
        if (changed(overlays, keep)) overlays = keep
        if (changed(markers, edges)) markers = edges
    }
    Timer { running: manager.visible; interval: 30000; repeat: true; triggeredOnStart: true; onTriggered: manager.scan() }
}
