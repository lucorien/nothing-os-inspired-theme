import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page
    property alias cfg_monoTasks: mono.checked
    Controls.CheckBox {
        id: mono
        text: page.pl ? "Czarno-białe ikony na pasku zadań" : "Grayscale taskbar icons"
    }
    property alias cfg_adaptiveIcons: toggle.checked
    readonly property bool pl: Qt.locale().name.startsWith("pl")
    Controls.CheckBox {
        id: toggle
        text: page.pl ? "Dopasuj tła ikon do akcentu KDE" : "Match icon backgrounds to the KDE accent"
    }
    Controls.Label {
        text: page.pl ? "Aby śledzić tapetę, wybierz w KDE kolor akcentu z tapety."
                      : "To follow the wallpaper, select the wallpaper accent in KDE."
    }
}
