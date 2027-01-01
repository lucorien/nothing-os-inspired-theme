import QtQuick
import org.kde.kirigami as K

Rectangle {
    id: root
    property bool motion: true
    property color themeAccent: "#328bff"
    implicitWidth: 400; implicitHeight: 590
    radius: 24; color: "#c908090c"; border.color: "#54ffffff"
    signal openModule(string name)
    signal power()
    property bool pl: Qt.locale().name.startsWith("pl")
    property bool services: visible
    property date now: new Date()
    function tr2(polish, english) { return pl ? polish : english }
    function status(device) {
        if (!device?.available) return tr2("Ustawienia","Settings")
        return device.on ? tr2("Włączone","On") : tr2("Wyłączone","Off")
    }
    Timer { interval: 60000 - root.now.getSeconds()*1000 - root.now.getMilliseconds(); running: root.visible; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }
    Loader { id: wifi; active: root.services; source: "Wireless.qml" }
    Loader { id: bt; active: root.services; source: "Bluetooth.qml" }
    Loader { id: volume; active: root.services; source: "Sound.qml" }
    Loader { id: light; active: root.services; source: "Brightness.qml" }
    Loader { id: quiet; active: root.services; source: "Quiet.qml" }
    Loader { id: music; active: root.services; source: "Music.qml" }
    readonly property var player: music.item?.player ?? null
    Item {
        width: 400; height: 590
        anchors.centerIn: parent
        scale: Math.min(root.width/width,root.height/height)
        Text { x: 24; y: 13; text: Qt.formatTime(root.now,"hh:mm"); font.family: "Geist"; font.pixelSize: 30; font.bold: true; color: "white" }
        Text { x: 25; y: 49; text: root.now.toLocaleDateString(Qt.locale(root.pl ? "pl_PL" : "en_US"),"ddd, d MMM"); font.family: "Geist"; font.pixelSize: 15; color: "#e5e5e5" }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 20; y: 84; width: 173; height: 66
            glyph: "network-wireless-symbolic"; caption: "Wi-Fi"
            active: wifi.item?.on ?? false
            detail: active && wifi.item.info ? wifi.item.info.split("\n")[0] : root.status(wifi.item)
            text: "Wi-Fi · " + detail
            onClicked: wifi.item?.available ? wifi.item.toggle() : root.openModule("kcm_networkmanagement")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 207; y: 84; width: 173; height: 146; tall: true
            glyph: "preferences-system-bluetooth-symbolic"; caption: "Bluetooth"
            active: bt.item?.on ?? false; detail: root.status(bt.item)
            text: caption + " · " + detail
            onClicked: bt.item?.available ? bt.item.toggle() : root.openModule("kcm_bluetooth")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 20; y: 164; width: 66; height: 66; glyph: "notifications-disabled"
            text: root.tr2("Nie przeszkadzać","Do not disturb"); active: quiet.item?.on ?? false
            onClicked: quiet.item ? quiet.item.toggle() : root.openModule("kcm_notifications")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 127; y: 164; width: 66; height: 66; glyph: "view-grid"
            text: root.tr2("Ustawienia sieci","Network settings")
            onClicked: root.openModule("kcm_networkmanagement")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 20; y: 244; width: 66; height: 66; glyph: "video-display"
            text: root.tr2("Ekrany","Displays"); onClicked: root.openModule("kcm_kscreen")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 127; y: 244; width: 66; height: 66; glyph: "audio-headphones"
            text: root.tr2("Urządzenia audio","Audio devices"); onClicked: root.openModule("kcm_pulseaudio")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 207; y: 244; width: 173; height: 66
            active: !!volume.item?.available && !volume.item.muted
            glyph: active ? "audio-volume-high" : "audio-volume-muted"
            caption: root.tr2("Dźwięk","Sound"); text: root.tr2("Wyciszenie","Mute")
            detail: !volume.item?.available ? root.tr2("Ustawienia","Settings") : active ? Math.round(volume.item.level * 100)+"%" : root.tr2("Wyciszony","Muted")
            onClicked: volume.item?.available ? volume.item.toggle() : root.openModule("kcm_pulseaudio")
        }
        Level {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 20; y: 326; width: 360; height: 40; glyph: "video-display-brightness"
            label: root.tr2("Jasność","Brightness"); service: light.item
        }
        Level {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 20; y: 378; width: 360; height: 40; glyph: "audio-volume-high"
            label: root.tr2("Głośność","Volume"); service: volume.item
        }
        Rectangle {
            x: 20; y: 434; width: 360; height: 94; radius: 22
            color: cover.status === Image.Ready ? Qt.tint(palette.dominant,"#ad000000") : "#202023"
            K.ImageColors { id: palette; source: cover }
            Image {
                id: cover; x: 12; y: 14; width: 66; height: 66
                asynchronous: true; fillMode: Image.PreserveAspectCrop
                source: root.player?.artUrl ?? ""
                visible: status === Image.Ready
            }
            Column {
                x: cover.visible ? 88 : 16; width: 222-x
                anchors.verticalCenter: parent.verticalCenter; spacing: 4
                Text { width: parent.width; textFormat: Text.PlainText; text: root.player?.track || root.player?.identity || root.tr2("Brak odtwarzania","No media"); font.family: "Geist"; font.pixelSize: 15; font.bold: true; color: "white"; elide: Text.ElideRight }
                Text { width: parent.width; textFormat: Text.PlainText; text: root.player?.artist ?? ""; font.pixelSize: 13; color: "#eee"; elide: Text.ElideRight }
            }
            SwitchTile {
                motion: root.motion
                themeAccent: root.themeAccent
                x: 224; y: 29; width: 36; height: 36; bare: true; glyph: "media-skip-backward"
                text: root.tr2("Poprzedni","Previous"); enabled: root.player?.canGoPrevious ?? false
                onClicked: root.player.Previous()
            }
            SwitchTile {
                motion: root.motion
                themeAccent: root.themeAccent
                x: 262; y: 24; width: 46; height: 46; active: true
                glyph: music.item?.playing ? "media-playback-pause" : "media-playback-start"
                text: root.tr2("Odtwórz / pauza","Play / pause")
                enabled: (music.item?.playing ? root.player?.canPause : root.player?.canPlay) ?? false
                onClicked: music.item.toggle()
            }
            SwitchTile {
                motion: root.motion
                themeAccent: root.themeAccent
                x: 310; y: 29; width: 36; height: 36; bare: true; glyph: "media-skip-forward"
                text: root.tr2("Następny","Next"); enabled: root.player?.canGoNext ?? false
                onClicked: root.player.Next()
            }
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 283; y: 535; width: 44; height: 44; bare: true; glyph: "configure"
            text: root.tr2("Ustawienia Bluetooth","Bluetooth settings")
            onClicked: root.openModule("kcm_bluetooth")
        }
        SwitchTile {
            motion: root.motion
            themeAccent: root.themeAccent
            x: 336; y: 535; width: 44; height: 44; bare: true; glyph: "system-shutdown"
            text: root.tr2("Wyłącz","Shut down"); onClicked: root.power()
        }
    }
}
