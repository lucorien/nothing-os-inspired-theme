import QtQuick

Item {
    id: face
    property bool motion: true
    property bool black: false
    property int corners: 24
    implicitWidth: 410
    implicitHeight: 212
    property color accent: "#328bff"
    property var language: Qt.locale()
    readonly property bool polish: language.name.split("_")[0] === "pl"
    property date now: new Date()
    property bool calendar: false
    readonly property int firstDay: (new Date(now.getFullYear(), now.getMonth(), 1, 12).getDay() + 6) % 7
    readonly property int monthLength: new Date(now.getFullYear(), now.getMonth() + 1, 0, 12).getDate()
    readonly property int weeks: Math.ceil((firstDay + monthLength) / 7)
    function titleCase(value) {
        return value.charAt(0).toUpperCase() + value.slice(1)
    }
    readonly property string dayName: titleCase(language.standaloneDayName(now.getDay(), Locale.LongFormat))
    readonly property string monthName: titleCase(language.standaloneMonthName(now.getMonth(), Locale.LongFormat))
    readonly property string shortMonth: language.standaloneMonthName(now.getMonth(), Locale.ShortFormat).replace(".", "").toUpperCase()
    readonly property string clockText: clockString(now)
    readonly property string dateText: now.getDate() + " " + shortMonth + " " + now.getFullYear()
    // Each number is one row of a five-column digit, left to right.
    readonly property var digits: [
        [14,17,17,17,17,17,14], [4,12,4,4,4,4,14],
        [14,17,1,2,4,8,31], [30,1,1,14,1,1,30],
        [2,6,10,18,31,2,2], [31,16,16,30,1,1,30],
        [14,16,16,30,17,17,14], [31,1,2,4,8,8,8],
        [14,17,17,14,17,17,14], [14,17,17,15,1,1,14]
    ]
    readonly property real brightness: 0.299 * accent.r + 0.587 * accent.g + 0.114 * accent.b
    readonly property color ink: brightness < 0.40 ? Qt.lighter(accent, 1.65) : accent

    // A numeric glyph index must be ASCII even if the locale uses another script.
    function clockString(value) {
        return ("0" + value.getHours()).slice(-2) + ":" + ("0" + value.getMinutes()).slice(-2)
    }

    function flip() {
        calendar = !calendar
        if (calendar) back.restart()
        else back.stop()
    }

    Accessible.role: Accessible.Button
    Accessible.name: dayName + ", " + dateText + ", " + clockText
    Accessible.description: calendar ? (polish ? "Wróć do zegara" : "Show time")
        : (polish ? "Pokaż kalendarz" : "Show calendar")
    Accessible.onPressAction: flip()
    activeFocusOnTab: true
    Keys.onSpacePressed: flip()
    Keys.onReturnPressed: flip()

    Timer {
        // Align updates with the minute. Recheck after sleep or a time zone change.
        interval: 1000
        repeat: true
        running: face.visible
        triggeredOnStart: true
        onTriggered: {
            const local = new Date()
            interval = 60035 - local.getSeconds() * 1000 - local.getMilliseconds()
            if (Math.floor(local.getTime() / 60000) !== Math.floor(face.now.getTime() / 60000)
                || face.clockString(local) !== face.clockText) face.now = local
        }
    }
    Timer { id: back; interval: 15000; onTriggered: face.calendar = false }
    onVisibleChanged: if (visible) now = new Date()

    Rectangle {
        anchors.fill: parent
        radius: face.corners
        color: face.black ? "#000000" : "#b508090c"
        border.color: face.activeFocus ? face.ink : "#54ffffff"
        border.width: 1
        antialiasing: true
    }
    Item {
        id: card
        transform: PressFeedback { targetItem: card; pushed: clockTap.pressed; motion: face.motion }
        readonly property real u: Math.min(face.width / 384, face.height / 208)
        width: u * 384
        height: u * 208
        anchors.centerIn: parent
        Item {
            anchors.fill: parent
            visible: !face.calendar

            Repeater {
                model: 175
                delegate: Rectangle {
                    id: dot
                    required property int index
                    readonly property int row: Math.floor(index / 25)
                    readonly property int col: index % 25
                    readonly property int digitPosition: col < 6 ? 0 : col < 12 ? 1 : col < 13 ? 2 : col < 19 ? 3 : 4
                    readonly property int bit: col - [0,6,12,14,20][digitPosition]
                    visible: {
                        if (col === 12) return row === 2 || row === 4
                        if (bit < 0 || bit > 4) return false
                        const number = Number(face.clockText.charAt(digitPosition))
                        return (face.digits[number][row] & (16 >> bit)) !== 0
                    }
                    x: (36 + 13 * col) * card.u - width / 2
                    y: (39 + 13 * row) * card.u - height / 2
                    width: card.u * (col === 12 ? 11.6 : 10.25)
                    height: width
                    color: col === 12 ? face.ink : "#f3f5f7"
                    radius: width / 2
                    antialiasing: true
                }
            }
            Rectangle {
                x: 31 * card.u
                y: 145 * card.u
                width: 322 * card.u
                height: 1
                color: "#22ffffff"
            }
            Text {
                x: 31 * card.u
                y: 146 * card.u
                width: 180 * card.u
                height: 48 * card.u
                color: "#f3f5f7"
                font.family: "Geist"; font.pixelSize: Math.max(1, 17 * card.u)
                font.weight: Font.Medium
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                verticalAlignment: Text.AlignVCenter
                text: face.dayName
            }
            Text {
                x: 212 * card.u
                y: 146 * card.u
                width: 141 * card.u
                height: 48 * card.u
                color: "#c5c9d0"
                font.family: "Geist"; font.pixelSize: Math.max(1, 14 * card.u)
                font.weight: Font.Medium
                font.letterSpacing: 1.3 * card.u
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                text: face.dateText
            }
        }

        Loader {
            anchors.fill: parent
            active: face.calendar
            sourceComponent: Item {
                Text {
                    x: card.u * 31
                    y: card.u * 13
                    color: "#f3f5f7"
                    font.family: "Geist"; font.pixelSize: Math.max(1, 17 * card.u)
                    font.weight: Font.DemiBold
                    width: 235 * card.u
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 8
                    text: face.monthName + " " + face.now.getFullYear()
                }
                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: card.u * 31
                    y: card.u * 13
                    color: face.ink
                    font.family: "Geist"; font.pixelSize: Math.max(1, 17 * card.u)
                    font.weight: Font.DemiBold
                    text: face.clockText
                }
                Repeater {
                    model: 7 * (face.weeks + 1)
                    delegate: Item {
                        required property int index
                        readonly property int col: index % 7
                        readonly property int row: Math.floor(index / 7)
                        readonly property int day: index - 6 - face.firstDay
                        readonly property bool today: day === face.now.getDate()
                        x: (24 + col * 48) * card.u
                        y: (39 + row * (132 / face.weeks)) * card.u
                        width: 48 * card.u
                        height: 22 * card.u
                        visible: row === 0 || (day >= 1 && day <= face.monthLength)
                        Rectangle {
                            anchors.centerIn: parent
                            visible: parent.today
                            width: 32 * card.u
                            height: 21 * card.u
                            radius: height / 2
                            color: face.ink
                        }
                        Text {
                            anchors.centerIn: parent
                            font.family: "Geist"; font.pixelSize: Math.max(1, (parent.row === 0 ? 11 : 14) * card.u)
                            font.weight: parent.today ? Font.Bold : Font.Medium
                            color: parent.today ? (face.brightness > 0.55 ? "#101113" : "white")
                                : (parent.row === 0 ? "#a5a9ae" : "#f3f5f7")
                            text: parent.row === 0 ? face.language.standaloneDayName((parent.col + 1) % 7, Locale.ShortFormat).replace(".", "").toUpperCase().slice(0, 3) : parent.day
                        }
                    }
                }
            }
        }
        TapHandler { id: clockTap; acceptedButtons: Qt.LeftButton; onTapped: face.flip() }
    }
}
