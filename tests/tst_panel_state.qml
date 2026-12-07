import QtQuick
import QtTest
import "../package/contents/ui" as UI

Item {
    id: root
    width: 500
    height: 420

    function i18n(message) { return message }

    property bool verticalPanel: false
    property size panelBatterySize: Qt.size(42, 13)
    property bool showPanelIcon: true
    property bool showPanelCharge: true
    property bool showPanelPower: true
    property bool showPanelRuntime: false
    property bool panelCarouselEnabled: true
    property int panelCarouselSeconds: 1
    property int panelCarouselAnimation: UI.CompactRepresentation.Fade
    property int panelCarouselFadeDuration: 100
    property var panelCarouselReadouts: ["percentText", "powerText"]
    property var info: ({ok: true, onBattery: false, batteryPercent: 42})
    property string percentText: "42%"
    property string powerText: "120 W"
    property string runtimeTextValue: "4 min"
    property color statusColor: "green"
    property string panelPinnedReadout: ""
    property bool panelIconPulses: false
    property color panelOutlineColor: "white"
    property bool panelStateUnavailable: false
    property bool panelAlarmMarker: false
    property bool panelPlugMarker: false

    UI.CompactRepresentation {
        id: compact
        width: root.verticalPanel ? 52 : implicitWidth
        height: root.verticalPanel ? implicitHeight : 24
    }

    Loader {
        id: settingsLoader
        y: 30
        width: 360
        height: 340
        source: "../package/contents/ui/configBatteryIcon.qml"
    }

    TestCase {
        name: "PanelState"
        when: windowShown

        function test_pinAndResume() {
            const grid = compact.children.filter(child => child.columns !== undefined)[0]
            const icon = grid.children[0]
            const batteryBody = icon.children[0]
            const batteryText = batteryBody.children[0].children[0]
            const standaloneText = grid.children[2].children[0]

            compare(batteryText.text, "42%")
            tryCompare(icon, "width", 42)
            compare(icon.height, 13)
            root.info = {ok: true, onBattery: true, batteryPercent: 42}
            root.panelIconPulses = true
            tryVerify(() => icon.opacity < 1)
            verify(compact.carouselActive)
            root.panelPinnedReadout = "4 min"
            root.panelAlarmMarker = true
            compare(batteryText.text, "4 min")
            compare(compact.carouselActive, false)
            compare(icon.width, 42)
            compare(icon.height, 13)
            wait(1100)
            compare(batteryText.text, "4 min")

            root.showPanelIcon = false
            compare(standaloneText.text, "4 min")
            compare(standaloneText.visible, true)
            root.showPanelIcon = true
            root.verticalPanel = true
            tryCompare(icon, "height", 13)
            root.info = {ok: false, onBattery: false}
            root.panelStateUnavailable = true
            root.panelAlarmMarker = false
            root.panelPinnedReadout = "14 s ago"
            compare(batteryBody.visible, false)
            compare(standaloneText.visible, true)
            compare(standaloneText.text, "14 s ago")

            root.info = {ok: true, onBattery: false, batteryPercent: 42}
            root.panelStateUnavailable = false
            root.panelIconPulses = false
            root.panelPinnedReadout = ""
            compare(icon.opacity, 1)
            compare(batteryText.text, "42%")
            tryCompare(batteryText, "text", "120 W", 1500)
            tryCompare(compact, "transitionProgress", 0)
        }

        function test_settingsRoundTripAndScrolling() {
            compare(settingsLoader.status, Loader.Ready)
            const settings = settingsLoader.item
            settings.cfg_stateBehaviorEnabled = true
            settings.cfg_stateOnBatteryColor = 3
            settings.cfg_stateOnBatteryPulse = false
            settings.cfg_stateOnBatteryReading = 2
            settings.cfg_stateLowReading = 1
            settings.cfg_stateChargeThreshold = 25
            settings.cfg_stateRuntimeThreshold = 7
            settings.cfg_stateChargingPlug = false
            settings.cfg_stateUnavailableAge = true
            settings.cfg_stateNotifyAlarm = true
            tryVerify(() => settings.contentHeight > settings.height * 2)
            verify(settings.contentItem.contentHeight > settings.contentItem.height)
            const expandedHeight = settings.contentHeight
            settings.cfg_stateBehaviorEnabled = false
            compare(settings.cfg_stateOnBatteryColor, 3)
            compare(settings.cfg_stateOnBatteryPulse, false)
            compare(settings.cfg_stateOnBatteryReading, 2)
            compare(settings.cfg_stateLowReading, 1)
            compare(settings.cfg_stateChargeThreshold, 25)
            compare(settings.cfg_stateRuntimeThreshold, 7)
            compare(settings.cfg_stateChargingPlug, false)
            compare(settings.cfg_stateUnavailableAge, true)
            compare(settings.cfg_stateNotifyAlarm, true)
            tryVerify(() => settings.contentHeight < expandedHeight)
        }
    }
}
