import QtQuick

ListModel {
    enum GroupMode { GroupDisabled }
    property int groupMode
    Component.onCompleted: append({IsActive:true,IsFullScreen:false})
}
