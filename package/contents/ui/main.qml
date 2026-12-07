import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support
import "UpsState.js" as UpsState
import "UpsIncidentHistory.js" as UpsIncidentHistory

PlasmoidItem {
    id: root

    WidgetLanguage {
        id: labels
        selection: Plasmoid.configuration.uiLanguage || "system"
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground
    Plasmoid.icon: iconName
    Plasmoid.title: info.ok && info.model ? info.model : labels.text("UPS Monitor")

    implicitWidth: Plasmoid.formFactor === PlasmaCore.Types.Planar ? Kirigami.Units.gridUnit * 24 : 0
    implicitHeight: Plasmoid.formFactor === PlasmaCore.Types.Planar ? Kirigami.Units.gridUnit * 15 : 0

    readonly property string helperPath: String(Qt.resolvedUrl("../scripts/nut-status.sh")).replace(/^file:\/\//, "")
    readonly property int refreshSeconds: Math.max(3, Number(Plasmoid.configuration.refreshSeconds || 10))
    readonly property string upsName: String(Plasmoid.configuration.upsName || "eaton@localhost")
    readonly property string sourceCommand: "/bin/sh -lc " + shellQuote(shellQuote(helperPath) + " " + shellQuote(upsName))
    readonly property bool verticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool showPanelIcon: Plasmoid.configuration.showPanelIcon
    readonly property bool showPanelCharge: Plasmoid.configuration.showPanelCharge
    readonly property bool showPanelPower: Plasmoid.configuration.showPanelPower
    readonly property bool showPanelRuntime: Plasmoid.configuration.showPanelRuntime
    readonly property size panelBatterySize: Plasmoid.configuration.panelBatteryFixedSize
        ? Qt.size(Math.max(20, Math.min(160, Plasmoid.configuration.panelBatteryWidth)),
                  Math.max(8, Math.min(64, Plasmoid.configuration.panelBatteryHeight)))
        : Qt.size(0, 0)
    readonly property bool stateBehaviorEnabled: Plasmoid.configuration.stateBehaviorEnabled
    readonly property string panelState: UpsState.presentation(info, Plasmoid.configuration)
    readonly property int incidentFlags: UpsState.incidentFlags(info)
    property int previousIncidentFlags: -1
    readonly property bool panelStateUnavailable: stateBehaviorEnabled && panelState === UpsState.Unavailable
    readonly property bool panelIconPulses: {
        const config = Plasmoid.configuration
        if (!stateBehaviorEnabled)
            return info.onBattery
        return panelState === UpsState.Low ? config.stateLowPulse
            : panelState === UpsState.OnBattery && config.stateOnBatteryPulse
    }
    readonly property color panelOutlineColor: {
        if (!stateBehaviorEnabled)
            return isCharging || hasAlarm || info.onBattery ? statusColor : Kirigami.Theme.textColor

        const config = Plasmoid.configuration
        if (panelState === UpsState.Alarm && config.stateAlarmEmphasis)
            return Kirigami.Theme.negativeTextColor
        if (panelState === UpsState.Charging && config.stateChargingOutline)
            return Kirigami.Theme.positiveTextColor

        const palette = [Kirigami.Theme.textColor, Kirigami.Theme.neutralTextColor,
            Kirigami.Theme.negativeTextColor, Kirigami.Theme.positiveTextColor]
        const colorIndex = panelState === UpsState.Low ? config.stateLowColor
            : panelState === UpsState.OnBattery ? config.stateOnBatteryColor : 0
        return palette[colorIndex] || palette[0]
    }
    readonly property bool panelPlugMarker: stateBehaviorEnabled && panelState === UpsState.Charging
        && Plasmoid.configuration.stateChargingPlug
    readonly property bool panelAlarmMarker: stateBehaviorEnabled
        && (panelState === UpsState.Low || (incidentFlags !== 0 && Plasmoid.configuration.stateAlarmEmphasis))
    readonly property string panelPinnedReadout: {
        if (!stateBehaviorEnabled)
            return ""
        const config = Plasmoid.configuration
        if (panelStateUnavailable)
            return config.stateUnavailableAge && lastSuccessfulReadMs > 0 ? carouselLastReadingText : ""

        const preference = panelState === UpsState.Low ? config.stateLowReading
            : panelState === UpsState.OnBattery ? config.stateOnBatteryReading : 0
        const key = UpsState.readingKey(info, preference)
        return key ? root[key] : ""
    }
    readonly property bool panelCarouselEnabled: Plasmoid.configuration.panelCarouselEnabled
    readonly property int panelCarouselSeconds: Math.max(1, Math.min(60, Plasmoid.configuration.panelCarouselSeconds || 3))
    readonly property int panelCarouselAnimation: Plasmoid.configuration.panelCarouselAnimation
    readonly property int panelCarouselFadeDuration: Math.max(100,
        Math.min(900, Plasmoid.configuration.panelCarouselFadeDuration || 700))
    readonly property string panelCarouselReadoutKeys: {
        const config = Plasmoid.configuration
        const available = [
            [config.panelCarouselCharge && info.ok && Number.isFinite(info.batteryPercent), "percentText"],
            [config.panelCarouselPower && info.ok && Number.isFinite(info.powerWatts), "powerText"],
            [config.panelCarouselRuntime && info.ok && info.runtimeSeconds > 0, "runtimeTextValue"],
            [config.panelCarouselLoad && info.ok && Number.isFinite(info.loadPercent), "carouselLoadText"],
            [config.panelCarouselInputVoltage && info.ok && Number.isFinite(info.inputVoltage), "carouselInputVoltageText"],
            [config.panelCarouselOutputVoltage && info.ok && Number.isFinite(info.outputVoltage), "carouselOutputVoltageText"],
            [config.panelCarouselBatteryStatus && info.ok && info.batteryStatus, "carouselBatteryStatusText"],
            [config.panelCarouselTestResult && info.ok && info.testResult, "carouselTestResultText"],
            [config.panelCarouselLastReading && lastSuccessfulReadMs > 0, "carouselLastReadingText"]
        ]
        return available.filter(readout => readout[0]).map(readout => readout[1]).join(",")
    }
    readonly property var panelCarouselReadouts: panelCarouselReadoutKeys ? panelCarouselReadoutKeys.split(",") : []
    readonly property real countdownProgress: {
        const totalMs = refreshSeconds * 1000
        if (totalMs <= 0) {
            return 0
        }
        return Math.max(0, Math.min(1, (refreshDeadlineMs - currentTimeMs) / totalMs))
    }
    readonly property int countdownSecondsRemaining: Math.max(0, Math.ceil((refreshDeadlineMs - currentTimeMs) / 1000))

    property string lastError: ""
    property double lastSuccessfulReadMs: 0
    property double currentTimeMs: Date.now()
    property double refreshDeadlineMs: Date.now() + (refreshSeconds * 1000)
    property var info: ({
        ok: false,
        upsName: upsName,
        model: "",
        status: "",
        onBattery: false,
        batteryPercent: null,
        powerWatts: null,
        outputVoltage: null,
        runtimeSeconds: null,
        loadPercent: null,
        alarm: "",
        lastPowerLoss: "",
        error: ""
    })

    property bool hasAlarm: info.ok && !!info.alarm && String(info.alarm).length > 0
    property bool isCharging: info.ok && hasStatusToken("CHRG")
    property string iconName: {
        if (!info.ok) {
            return "battery-missing"
        }

        const percent = Number(info.batteryPercent)
        let level = "missing"
        if (Number.isFinite(percent)) {
            if (percent >= 90) {
                level = "100"
            } else if (percent >= 70) {
                level = "080"
            } else if (percent >= 50) {
                level = "060"
            } else if (percent >= 30) {
                level = "040"
            } else if (percent >= 10) {
                level = "020"
            } else {
                level = "000"
            }
        }

        if (isCharging) {
            return "battery-" + level + "-charging"
        }

        return "battery-" + level
    }

    property color statusColor: {
        if (!info.ok) {
            return Kirigami.Theme.neutralTextColor
        }
        if (hasAlarm) {
            return Kirigami.Theme.negativeTextColor
        }
        if (info.onBattery) {
            return Kirigami.Theme.neutralTextColor
        }
        return Kirigami.Theme.positiveTextColor
    }

    property string percentText: formatPercent(info.batteryPercent)
    property string powerText: formatNumber(info.powerWatts, "W", 0)
    readonly property string inputVoltageText: formatNumber(info.inputVoltage, "V", 0)
    property string voltageText: formatNumber(info.outputVoltage, "V", 0)
    property string runtimeTextValue: formatRuntime(info.runtimeSeconds)
    readonly property string pinnedRuntimeText: info.runtimeSeconds === 0
        ? labels.contextual("@info:tooltip zero remaining time", "0 min") : runtimeTextValue
    property string loadText: formatNumber(info.loadPercent, "%", 0)
    property string lastPowerLossText: info.ok && info.lastPowerLoss ? info.lastPowerLoss : labels.text("Never")
    readonly property int lastReadingSeconds: lastSuccessfulReadMs > 0
        ? Math.max(0, Math.floor((currentTimeMs - lastSuccessfulReadMs) / 1000)) : 0
    readonly property string lastReadingAge: lastReadingSeconds < 60
        ? labels.contextual("@info elapsed time in seconds", "%1 s", lastReadingSeconds) : formatRuntime(lastReadingSeconds)
    readonly property string carouselLoadText: labels.contextual("@info compact UPS load", "%1 load", loadText)
    readonly property string carouselInputVoltageText: labels.contextual("@info compact input voltage", "In %1", inputVoltageText)
    readonly property string carouselOutputVoltageText: info.outputVoltageIsNominal
        ? labels.contextual("@info compact nominal output voltage", "Nom. %1", voltageText)
        : labels.contextual("@info compact output voltage", "Out %1", voltageText)
    readonly property string carouselBatteryStatusText: labels.contextual("@info compact battery status", "Battery: %1", info.batteryStatus ?? "")
    readonly property string carouselTestResultText: labels.contextual("@info compact battery self-test result", "Test: %1", info.testResult ?? "")
    readonly property string carouselLastReadingText: labels.contextual("@info compact age of last UPS reading", "%1 ago", lastReadingAge)
    property string statusLine: {
        if (!info.ok) {
            return labels.text("Unavailable")
        }
        if (stateBehaviorEnabled && panelState === UpsState.Low)
            return labels.text("Low battery")
        if (stateBehaviorEnabled && (incidentFlags & UpsState.ReplacementEvent))
            return labels.text("Replace battery")
        if (stateBehaviorEnabled && panelState === UpsState.Alarm && !hasAlarm)
            return labels.text("Alarm")
        if (hasAlarm) {
            if (info.onBattery) {
                return labels.text("Alarm • On battery")
            }
            return isCharging ? labels.text("Alarm • Charging") : labels.text("Alarm")
        }
        if (info.onBattery) {
            return labels.text("Running on battery")
        }
        if (isCharging || (stateBehaviorEnabled && panelState === UpsState.Charging)) {
            return labels.text("Online • Charging")
        }
        return labels.text("Online")
    }

    toolTipMainText: Plasmoid.title
    toolTipTextFormat: Text.PlainText
    toolTipSubText: {
        const config = Plasmoid.configuration
        const lastReading = config.showTooltipLastReading && lastSuccessfulReadMs > 0
            ? labels.contextual("@info:tooltip", "Last successful reading: %1 ago", lastReadingAge) : ""
        if (!info.ok) {
            return [config.showTooltipStatus ? lastError : "", lastReading].filter(Boolean).join("\n")
        }

        const lines = []
        if (config.showTooltipStatus) {
            lines.push(statusLine)
        }
        if (config.showTooltipRuntime) {
            lines.push(labels.contextual("@info:tooltip", "Estimated runtime: %1", runtimeTextValue))
        }
        if (config.showTooltipLastPowerLoss) {
            lines.push(labels.contextual("@info:tooltip", "Last power loss: %1", lastPowerLossText))
        }
        if (config.showTooltipAlarm || (stateBehaviorEnabled && config.stateAlarmEmphasis)) {
            if (hasAlarm) {
                lines.push(labels.contextual("@info:tooltip", "Alarm: %1", info.alarm))
            } else if (stateBehaviorEnabled && (incidentFlags & UpsState.AlarmEvent)) {
                lines.push(labels.text("UPS alarm"))
            }
            if (stateBehaviorEnabled && (incidentFlags & UpsState.ReplacementEvent)) {
                lines.push(labels.text("Battery replacement required"))
            }
        }
        if (config.showTooltipCharge && Number.isFinite(info.batteryPercent)) {
            lines.push(labels.contextual("@info:tooltip", "Battery charge: %1", percentText))
        }
        if (config.showTooltipPower && Number.isFinite(info.powerWatts)) {
            lines.push(labels.contextual("@info:tooltip", "Power: %1", powerText))
        }
        if (config.showTooltipLoad && Number.isFinite(info.loadPercent)) {
            lines.push(labels.contextual("@info:tooltip", "UPS load: %1", loadText))
        }
        if (config.showTooltipInputVoltage && Number.isFinite(info.inputVoltage)) {
            lines.push(labels.contextual("@info:tooltip", "Input voltage: %1", inputVoltageText))
        }
        if (config.showTooltipOutputVoltage && Number.isFinite(info.outputVoltage)) {
            lines.push(info.outputVoltageIsNominal
                ? labels.contextual("@info:tooltip", "Nominal output voltage: %1", voltageText)
                : labels.contextual("@info:tooltip", "Output voltage: %1", voltageText))
        }
        if (config.showTooltipBatteryStatus && info.batteryStatus) {
            lines.push(labels.contextual("@info:tooltip", "Battery health: %1", info.batteryStatus))
        }
        if (config.showTooltipTestResult && info.testResult) {
            lines.push(labels.contextual("@info:tooltip", "Last self-test: %1", info.testResult))
        }
        if (lastReading) {
            lines.push(lastReading)
        }
        return lines.join("\n")
    }

    switchWidth: -1
    switchHeight: -1
    compactRepresentation: CompactRepresentation { }
    fullRepresentation: FullRepresentation { }
    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : compactRepresentation

    onRefreshSecondsChanged: refreshDeadlineMs = Date.now() + (refreshSeconds * 1000)
    onUpsNameChanged: {
        lastSuccessfulReadMs = 0
        previousIncidentFlags = -1
    }

    Loader {
        id: alarmNotifier
        active: root.stateBehaviorEnabled && Plasmoid.configuration.stateNotifyAlarm
        source: "AlarmNotification.qml"
    }

    Timer {
        interval: 100
        running: true
        repeat: true
        onTriggered: root.currentTimeMs = Date.now()
    }

    function shellQuote(value) {
        return "'" + String(value).replace(/'/g, "'\"'\"'") + "'"
    }

    function commandLine() {
        return sourceCommand
    }

    function statusTokens() {
        return String(info.status || "").trim().split(/\s+/).filter(Boolean)
    }

    function hasStatusToken(token) {
        return statusTokens().indexOf(token) >= 0
    }

    function observeIncidents(info) {
        if (!info.ok)
            return

        const current = UpsState.incidentFlags(info)
        const raised = UpsIncidentHistory.observe(upsName.trim(), previousIncidentFlags, current, alarmNotifier.item !== null)
        previousIncidentFlags = current
        if (!raised)
            return

        const details = []
        if (raised & UpsState.AlarmEvent)
            details.push(String(info.alarm || "").trim() || labels.text("UPS alarm"))
        if (raised & UpsState.ReplacementEvent)
            details.push(labels.text("Battery replacement required"))
        alarmNotifier.item.send(labels.contextual("@title:notification UPS name", "UPS Monitor · %1", info.model || upsName),
            details.join("\n"))
    }

    function formatPercent(value) {
        if (value === null || value === undefined || value === "") {
            return labels.text("N/A")
        }
        return labels.contextual("@item:intext battery percent", "%1%", Number(value).toFixed(0))
    }

    function formatNumber(value, unit, decimals) {
        if (value === null || value === undefined || value === "") {
            return labels.text("N/A")
        }
        return Number(value).toFixed(decimals) + " " + unit
    }

    function formatRuntime(seconds) {
        const total = Number(seconds)
        if (!Number.isFinite(total) || total <= 0) {
            return labels.text("N/A")
        }

        const hours = Math.floor(total / 3600)
        const minutes = Math.floor((total % 3600) / 60)

        if (hours > 0) {
            if (minutes > 0) {
                return labels.contextual("@item:intext runtime", "%1 h %2 min", hours, minutes)
            }
            return labels.contextual("@item:intext runtime", "%1 h", hours)
        }

        return labels.contextual("@item:intext runtime", "%1 min", Math.max(1, minutes))
    }

    function extractPayload(data) {
        const namedKeys = ["stdout", "output", "data", "text"]
        for (let i = 0; i < namedKeys.length; ++i) {
            const value = data[namedKeys[i]]
            if (typeof value === "string" && value.trim().length > 0) {
                return value
            }
        }

        for (const key in data) {
            const value = data[key]
            if (typeof value === "string" && value.trim().startsWith("{")) {
                return value
            }
        }

        return ""
    }

    P5Support.DataSource {
        id: execSource
        engine: "executable"
        interval: root.refreshSeconds * 1000
        connectedSources: [root.sourceCommand]

        onNewData: function(sourceName, data) {
            if (sourceName !== root.sourceCommand) {
                return
            }

            const payload = root.extractPayload(data)

            if (!payload.length) {
                root.lastError = labels.text("No data returned by helper")
                root.info = {
                    ok: false,
                    upsName: root.upsName,
                    model: "",
                    status: "",
                    onBattery: false,
                    batteryPercent: null,
                    powerWatts: null,
                    outputVoltage: null,
                    runtimeSeconds: null,
                    loadPercent: null,
                    alarm: "",
                    lastPowerLoss: "",
                    error: root.lastError
                }
                root.refreshDeadlineMs = Date.now() + (root.refreshSeconds * 1000)
                return
            }

            try {
                const parsed = JSON.parse(payload)
                root.info = parsed
                root.lastError = parsed.ok ? "" : (parsed.error || labels.text("Unknown UPS error"))
                const readTime = Date.now()
                if (parsed.ok) {
                    root.lastSuccessfulReadMs = readTime
                    root.observeIncidents(parsed)
                }
                root.refreshDeadlineMs = readTime + (root.refreshSeconds * 1000)
            } catch (error) {
                root.lastError = labels.text("Invalid helper output")
                root.info = {
                    ok: false,
                    upsName: root.upsName,
                    model: "",
                    status: "",
                    onBattery: false,
                    batteryPercent: null,
                    powerWatts: null,
                    outputVoltage: null,
                    runtimeSeconds: null,
                    loadPercent: null,
                    alarm: "",
                    lastPowerLoss: "",
                    error: String(error)
                }
                root.refreshDeadlineMs = Date.now() + (root.refreshSeconds * 1000)
            }
        }
    }
}
