import QtQuick
import org.kde.ksysguard.sensors as Sensors
Item {
    property alias key: sensor.sensorId
    readonly property string label: sensor.formattedValue || "—"
    readonly property real reading: Number(sensor.value)
    Sensors.Sensor { id: sensor; updateRateLimit: 1500 }
}
