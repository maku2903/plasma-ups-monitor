import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

SettingsPage {

    WidgetLanguage {
        id: labels
    }
    property alias cfg_showTooltipStatus: statusCheckBox.checked
    property alias cfg_showTooltipRuntime: runtimeCheckBox.checked
    property alias cfg_showTooltipLastPowerLoss: powerLossCheckBox.checked
    property alias cfg_showTooltipAlarm: alarmCheckBox.checked
    property alias cfg_showTooltipCharge: chargeCheckBox.checked
    property alias cfg_showTooltipPower: powerCheckBox.checked
    property alias cfg_showTooltipLoad: loadCheckBox.checked
    property alias cfg_showTooltipInputVoltage: inputVoltageCheckBox.checked
    property alias cfg_showTooltipOutputVoltage: outputVoltageCheckBox.checked
    property alias cfg_showTooltipBatteryStatus: batteryStatusCheckBox.checked
    property alias cfg_showTooltipTestResult: testResultCheckBox.checked
    property alias cfg_showTooltipLastReading: lastReadingCheckBox.checked

    title: labels.text("Tooltip")

    SettingsSection {
        title: labels.text("Status and history")

        SettingsGrid {
            QQC2.CheckBox {
                id: statusCheckBox
                Layout.fillWidth: true
                text: labels.text("Status")
            }

            QQC2.CheckBox {
                id: alarmCheckBox
                Layout.fillWidth: true
                text: labels.text("Alarm details")
            }

            QQC2.CheckBox {
                id: powerLossCheckBox
                Layout.fillWidth: true
                text: labels.text("Last power loss")
            }

            QQC2.CheckBox {
                id: batteryStatusCheckBox
                Layout.fillWidth: true
                text: labels.text("Battery health")
            }

            QQC2.CheckBox {
                id: testResultCheckBox
                Layout.fillWidth: true
                text: labels.text("Last self-test result")
            }

            QQC2.CheckBox {
                id: lastReadingCheckBox
                Layout.fillWidth: true
                text: labels.text("Time since last successful reading")
            }
        }
    }

    SettingsSection {
        title: labels.text("Live readings")

        SettingsGrid {
            QQC2.CheckBox {
                id: chargeCheckBox
                Layout.fillWidth: true
                text: labels.text("Battery charge (%)")
            }

            QQC2.CheckBox {
                id: runtimeCheckBox
                Layout.fillWidth: true
                text: labels.text("Estimated runtime")
            }

            QQC2.CheckBox {
                id: powerCheckBox
                Layout.fillWidth: true
                text: labels.text("Power (W)")
            }

            QQC2.CheckBox {
                id: loadCheckBox
                Layout.fillWidth: true
                text: labels.text("UPS load (%)")
            }

            QQC2.CheckBox {
                id: inputVoltageCheckBox
                Layout.fillWidth: true
                text: labels.text("Input voltage")
            }

            QQC2.CheckBox {
                id: outputVoltageCheckBox
                Layout.fillWidth: true
                text: labels.text("Output voltage")
            }
        }
    }
}
