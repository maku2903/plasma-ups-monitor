.pragma library

var Mains = "mains"
var OnBattery = "battery"
var Low = "low"
var Charging = "charging"
var Alarm = "alarm"
var Unavailable = "unavailable"

var AlarmEvent = 1
var ReplacementEvent = 2

function hasFlag(info, flag) {
    return String(info.status || "").split(/\s+/).includes(flag)
}

function incidentFlags(info) {
    if (!info.ok)
        return 0

    return (hasFlag(info, "ALARM") || String(info.alarm || "").trim() ? AlarmEvent : 0)
        | (hasFlag(info, "RB") ? ReplacementEvent : 0)
}

function presentation(info, config) {
    if (!info.ok)
        return Unavailable

    const onBattery = info.onBattery || hasFlag(info, "OB")
    const lowCharge = config.stateUseChargeThreshold && Number.isFinite(info.batteryPercent)
        && info.batteryPercent >= 0 && info.batteryPercent <= config.stateChargeThreshold
    const lowRuntime = config.stateUseRuntimeThreshold && Number.isFinite(info.runtimeSeconds)
        && info.runtimeSeconds >= 0 && info.runtimeSeconds <= config.stateRuntimeThreshold * 60
    if (hasFlag(info, "LB") || (onBattery && (lowCharge || lowRuntime)))
        return Low
    if (incidentFlags(info))
        return Alarm
    if (onBattery)
        return OnBattery
    if (hasFlag(info, "CHRG") || info.chargerStatus === "charging")
        return Charging
    return Mains
}

function readingKey(info, preference) {
    const hasCharge = Number.isFinite(info.batteryPercent) && info.batteryPercent >= 0
    const hasRuntime = Number.isFinite(info.runtimeSeconds) && info.runtimeSeconds >= 0
    if (preference === 1)
        return hasRuntime ? "pinnedRuntimeText" : hasCharge ? "percentText" : ""
    if (preference === 2)
        return hasCharge ? "percentText" : hasRuntime ? "pinnedRuntimeText" : ""
    return ""
}
