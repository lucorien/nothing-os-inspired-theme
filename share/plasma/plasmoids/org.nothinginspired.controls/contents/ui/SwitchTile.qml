import QtQuick
import QtQuick.Controls.Basic as C

C.AbstractButton {
    id: tile
    property string glyph
    property string caption: ""
    property string detail: ""
    property bool active: false
    property bool tall: false
    property bool bare: false
    readonly property bool single: !caption
    hoverEnabled: true
    Accessible.name: text
    C.ToolTip.visible: hovered && text.length > 0
    C.ToolTip.delay: 600
    C.ToolTip.text: text
    opacity: enabled ? 1 : 0.43
    background: Rectangle {
        radius: tile.tall ? 28 : height/2
        color: tile.single && tile.active ? "#ffffff" : tile.down ? "#454545" :
               tile.hovered ? "#333336" : tile.bare ? "transparent" : "#1d1d1f"
        border.color: tile.visualFocus ? "white" : "transparent"
    }
    contentItem: Item {
        Rectangle {
            id: disc
            width: tile.single ? parent.height : Math.min(50,parent.height-12)
            height: width; radius: width/2
            x: tile.single ? (parent.width-width)/2 : 6
            y: tile.tall ? 8 : (parent.height-height)/2
            color: tile.single ? "transparent" : tile.active ? "white" : "#313134"
            Glyph {
                anchors.centerIn: parent
                width: Math.min(25,parent.width*0.55); height: width
                source: tile.glyph
                color: tile.active ? "#141416" : "#fafafa"
            }
        }
        Column {
            visible: !tile.single
            x: tile.tall ? 15 : disc.width + 15
            y: tile.tall ? parent.height-height-13 : (parent.height-height)/2
            width: parent.width-x-8
            Text { width: parent.width; color: "white"; text: tile.caption; font.family: "Geist"; font.pixelSize: 15; elide: Text.ElideRight }
            Text { width: parent.width; color: "#b9b9be"; textFormat: Text.PlainText; text: tile.detail; font.family: "Geist"; font.pixelSize: 13; elide: Text.ElideRight }
        }
    }
}
