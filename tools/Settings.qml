import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts

ApplicationWindow {
    id: win
    visible: true
    title: "Nothing Settings"
    width: 540; height: 740
    minimumWidth: 450; minimumHeight: 420
    color: "#08090c"
    palette.windowText: "white"; palette.text: "white"; palette.buttonText: "white"
    palette.highlight: win.tint; palette.button: "#252933"
    property string initialAccent: /*ACCENT*/"#328bff"
    readonly property color tint: hexInput.acceptableInput ? hexInput.text : initialAccent
    property var fields: /*OPTIONS*/[]
    property var options: { const values = {accent:initialAccent}; for (const f of fields) values[f[0]] = f[2]; return values }
    function change(key,value) {
        const updated = Object.assign({},options)
        updated[key] = value
        options = updated
    }
    ColumnLayout {
        anchors.fill: parent; anchors.margins: 20; spacing: 12
        Label { text: "Nothing Settings"; font.pixelSize: 24; color: "white" }
        Rectangle {
            Layout.fillWidth: true; Layout.preferredHeight: 148
            radius: 22
            gradient: Gradient {
                GradientStop { position: 0; color: "#0f172a" }
                GradientStop { position: 0.6; color: "#296ccd" }
                GradientStop { position: 1; color: "#562940" }
            }
            Rectangle {
                x: 14; y: 10; width: 148; height: 79; radius: win.options.radius ?? 24
                color: win.options.amoled ? "black" : Qt.rgba(0.03,0.04,0.05,1-(win.options.popup ?? 45)/100)
                border.color: "#54ffffff"
                Label { anchors.centerIn: parent; text: "Nothing Start"; color: "white" }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 97; height: 42; width: win.options.fit ? icons.width+34 : parent.width-20
                radius: win.options.radius ?? 24; border.color: "#54ffffff"
                color: win.options.amoled ? "black" : Qt.rgba(0.03,0.04,0.05,1-(win.options.panel ?? 42)/100)
                Row {
                    id: icons; anchors.centerIn: parent; spacing: 7+2*(win.options.spacing ?? 4)
                    Repeater {
                        model: 6
                        Rectangle {
                            required property int index
                            width: 23; height: 23; radius: 12
                            color: index===0 ? Qt.darker(win.tint,1.3) : "#20ffffff"
                            Label { anchors.centerIn: parent; color: "white"; text: ["✦","⌂","✉","▶","⚙","☾"][index] }
                        }
                    }
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 7
            Label { text: "Accent"; color: "white" }
            Repeater {
                model: ["#328bff","#d71920","#ff8533","#ffcf47","#35d682","#27cbd5","#a575ff","#ff69b4"]
                delegate: AbstractButton {
                    required property string modelData
                    implicitWidth: 26; implicitHeight: 26
                    Accessible.name: modelData
                    background: Rectangle {
                        color: parent.modelData; radius: width/2
                        border.color: "white"
                        border.width: parent.visualFocus || (!win.options.wallpaper && Qt.colorEqual(win.tint,color)) ? 2 : 0
                    }
                    onClicked: {
                        hexInput.text = modelData
                        win.change("accent",modelData)
                        win.change("wallpaper",0)
                    }
                }
            }
            Item { Layout.fillWidth: true }
            TextField {
                id: hexInput
                Layout.preferredWidth: 100
                text: win.initialAccent
                Accessible.name: "Accent HEX"
                validator: RegularExpressionValidator { regularExpression: /#[a-fA-F0-9]{6}/ }
                color: acceptableInput ? "white" : "#ff7777"
                background: Rectangle { radius: 12; color: "#22252c" }
                onTextEdited: {
                    if (acceptableInput) {
                        win.change("accent",text)
                        win.change("wallpaper",0)
                    }
                }
            }
        }
        ListView {
            id: settings
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            model: win.fields; spacing: 2
            ScrollBar.vertical: ScrollBar {}
            delegate: Rectangle {
                required property var modelData
                readonly property bool binary: modelData[4]===1
                width: settings.width-10; height: 46; radius: 10; color: "#191b20"
                Label { x: 12; anchors.verticalCenter: parent.verticalCenter; text: modelData[1]; color: "white" }
                Slider {
                    visible: !parent.binary
                    Accessible.name: modelData[1]
                    width: parent.width*0.35; anchors.right: parent.right; anchors.rightMargin: 42
                    anchors.verticalCenter: parent.verticalCenter
                    from: modelData[3]; to: modelData[4]; stepSize: 1; value: win.options[modelData[0]]
                    onMoved: win.change(modelData[0],Math.round(value))
                }
                Label {
                    visible: !parent.binary; color: "white"; text: win.options[modelData[0]]
                    anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter
                }
                Switch {
                    Accessible.name: modelData[1]
                    visible: parent.binary; checked: !!win.options[modelData[0]]
                    anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                    onToggled: win.change(modelData[0],checked ? 1 : 0)
                }
            }
        }
        RowLayout {
            Item { Layout.fillWidth: true }
            Button { text: "Cancel"; onClicked: Qt.quit() }
            Button { text: "Apply"; enabled: hexInput.acceptableInput; highlighted: true; onClicked: { console.log("NOTHING_PROFILE="+JSON.stringify(win.options)); Qt.quit() } }
        }
    }
}
