import QtQuick
import org.kde.ksysguard.sensors as Sensors
Item {
    property alias key: sensor.sensorId
    readonly property string label: sensor.formattedValue || "—"
    readonly property real fraction: sensor.maximum > 0 ? Math.min(1,Number(sensor.value)/sensor.maximum) : 0
    Sensors.Sensor { id: sensor; updateRateLimit: 1500 }
}
