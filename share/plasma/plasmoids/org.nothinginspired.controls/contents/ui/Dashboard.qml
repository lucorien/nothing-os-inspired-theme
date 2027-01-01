import QtQuick

Item {
    id: panel
    property bool motion: true
    property bool black: false
    property int corners: 24
    implicitWidth: 432
    implicitHeight: 276
    property color accent: "#328bff"
    property bool pl: Qt.locale().name.startsWith("pl")
    property date now: new Date()
    property int duration: 1500
    property int remaining: duration
    property double deadline: 0
    readonly property bool active: deadline > 0
    readonly property bool done: remaining === 0
    readonly property color ink: Qt.tint(accent, "#40ffffff")
    signal openModule(string name)
    function digits(n) { return String(n).padStart(2, "0") }
    function selectTime(minutes) {
        deadline = 0
        duration = minutes * 60
        remaining = duration
    }
    function tick(ms) {
        now = new Date(ms)
        if (!active) return
        remaining = Math.max(0, Math.min(duration, Math.ceil((deadline-ms)/1000)))
        if (done) deadline = 0
    }
    function toggle() {
        if (active) {
            tick(Date.now())
            deadline = 0
        } else {
            if (done) remaining = duration
            deadline = Date.now() + remaining*1000
        }
    }
    Timer { interval: panel.active ? 1000 : 60000 - panel.now.getSeconds()*1000 - panel.now.getMilliseconds(); repeat: true; running: panel.visible || panel.active; onTriggered: panel.tick(Date.now()) }
    onVisibleChanged: if (visible) tick(Date.now())
    Rectangle {
        width: 432; height: 276
        anchors.centerIn: parent
        scale: Math.min(panel.width/432,panel.height/276)
        radius: panel.corners
        color: panel.black ? "#000000" : "#b508090c"
        border.color: "#54ffffff"
        Text {
            x: 23; y: 17; color: panel.ink
            font.family: "Geist"; font.pixelSize: 14; font.letterSpacing: 1.3
            text: Qt.formatDate(panel.now, "ddd · dd MMM").toUpperCase()
        }
        Text {
            x: 20; y: 33; color: "white"; font.family: "Geist"
            font.pixelSize: 59; font.weight: Font.Medium; font.letterSpacing: -2
            text: Qt.formatTime(panel.now, "HH:mm")
        }
        Item {
            x: 198; y: 17; width: 88; height: 88
            Repeater {
                model: 36
                Rectangle {
                    required property int index
                    readonly property real angle: index*Math.PI/18
                    width: 4.8; height: width; radius: width/2
                    x: 41.6+40*Math.sin(angle); y: 41.6-40*Math.cos(angle)
                    color: panel.done ? "#ff4646" : index < 36*panel.remaining/panel.duration ? panel.ink : "#38ffffff"
                }
            }
            Text {
                anchors.centerIn: parent; color: "white"
                font.family: "Geist"; font.pixelSize: 18; font.weight: Font.DemiBold
                text: panel.done ? (panel.pl ? "Koniec" : "Done") :
                      panel.digits(Math.floor(panel.remaining/60))+":"+panel.digits(panel.remaining%60)
            }
        }
        Tile {
            motion: panel.motion
            themeAccent: panel.accent
            x: 300; y: 21; width: 110; height: 38
            surface: Qt.darker(panel.accent,1.3)
            text: panel.active ? (panel.pl ? "Pauza" : "Pause") :
                panel.remaining < panel.duration && !panel.done ? (panel.pl ? "Wznów" : "Resume") : "Start"
            onClicked: panel.toggle()
        }
        Tile {
            motion: panel.motion
            themeAccent: panel.accent
            x: 300; y: 65; width: 110; height: 36
            text: panel.pl ? "Wyzeruj" : "Reset"
            onClicked: panel.selectTime(panel.duration/60)
        }
        Row {
            x: 22; y: 119; spacing: 8
            Repeater {
                model: [5,15,25,45]
                Tile {
                    motion: panel.motion
                    themeAccent: panel.accent
                    required property int modelData
                    width: 91; height: 36
                    enabled: !panel.active
                    text: modelData+" min"
                    surface: panel.duration === modelData*60 ? Qt.rgba(panel.accent.r,panel.accent.g,panel.accent.b,0.28) : "#10ffffff"
                    opacity: enabled || panel.duration === modelData*60 ? 1 : 0.5
                    onClicked: panel.selectTime(modelData)
                }
            }
        }
        Row {
            x: 22; y: 170; spacing: 8
            Repeater {
                model: ["kcm_networkmanagement","kcm_bluetooth","kcm_pulseaudio","kcm_kscreen"]
                Tile {
                    motion: panel.motion
                    themeAccent: panel.accent
                    required property int index
                    required property string modelData
                    width: 91; height: 84; topPadding: 35
                    text: (panel.pl ? ["Sieć","Bluetooth","Dźwięk","Ekran"] : ["Network","Bluetooth","Sound","Display"])[index]
                    onClicked: panel.openModule(modelData)
                    Canvas {
                        x: 31; y: 14; width: 30; height: 30
                        onPaint: {
                            const c = getContext("2d")
                            c.clearRect(0,0,30,30)
                            c.strokeStyle = "white"; c.lineWidth = 2; c.lineCap = "round"; c.lineJoin = "round"
                            function path(a) {
                                c.beginPath(); c.moveTo(a[0],a[1])
                                for(let i=2;i<a.length;i+=2) c.lineTo(a[i],a[i+1])
                                c.stroke()
                            }
                            if (index===0) {
                                for(const r of [4,10,16]) {
                                    c.beginPath(); c.arc(15,24,r,-2.36,-0.78); c.stroke()
                                }
                            } else if (index===1) path([7,8,21,21,14,27,14,3,21,9,7,22])
                            else if (index===2) {
                                path([3,12,8,12,15,6,15,24,8,18,3,18,3,12])
                                for(const r of [6,11]) {
                                    c.beginPath(); c.arc(15,15,r,-0.75,0.75); c.stroke()
                                }
                            } else {
                                c.strokeRect(3,5,24,16); path([15,21,15,25]); path([9,25,21,25])
                            }
                        }
                    }
                }
            }
        }
    }
}
