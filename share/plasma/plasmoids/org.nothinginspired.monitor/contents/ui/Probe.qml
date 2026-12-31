import QtQuick
import org.kde.ksysguard.sensors as Sensors
Item {
    property alias key: sensor.sensorId
    readonly property string label: sensor.formattedValue || "—"
    readonly property real reading: {
        const raw = Number(sensor.value)
        // Some backends expose localized labels even when the numeric variant is missing.
        if (Number.isFinite(raw) && raw > 0) return raw
        const part = label.replace(/[\s\u200e\u200f]/g,"").match(/^(\d+(?:[.,]\d+)?)([KMGT]?i?B(?:\/s)?|%)$/i)
        if (!part) return 0
        const unit = part[2].toUpperCase()
        const power = "KMGT".indexOf(unit[0]) + 1
        return Number(part[1].replace(",",".")) * Math.pow(unit.includes("I") ? 1024 : 1000, power)
    }
    Sensors.Sensor { id: sensor; updateRateLimit: 1500 }
}
