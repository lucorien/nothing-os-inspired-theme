import QtQuick
Item {
    property string sensorId
    property int updateRateLimit
    property var value: 0
    property string formattedValue: "—"
    objectName: "mock-" + sensorId
}
