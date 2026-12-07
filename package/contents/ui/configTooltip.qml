import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

ColumnLayout {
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

    QQC2.CheckBox {
        id: statusCheckBox
        text: i18n("Status")
    }

    QQC2.CheckBox {
        id: runtimeCheckBox
        text: i18n("Estimated runtime")
    }

    QQC2.CheckBox {
        id: powerLossCheckBox
        text: i18n("Last power loss")
    }

    QQC2.CheckBox {
        id: alarmCheckBox
        text: i18n("Alarm details")
    }

    QQC2.CheckBox {
        id: chargeCheckBox
        text: i18n("Battery charge (%)")
    }

    QQC2.CheckBox {
        id: powerCheckBox
        text: i18n("Power (W)")
    }

    QQC2.CheckBox {
        id: loadCheckBox
        text: i18n("UPS load (%)")
    }

    QQC2.CheckBox {
        id: inputVoltageCheckBox
        text: i18n("Input voltage")
    }

    QQC2.CheckBox {
        id: outputVoltageCheckBox
        text: i18n("Output voltage")
    }

    QQC2.CheckBox {
        id: batteryStatusCheckBox
        text: i18n("Battery health")
    }

    QQC2.CheckBox {
        id: testResultCheckBox
        text: i18n("Last self-test result")
    }

    QQC2.CheckBox {
        id: lastReadingCheckBox
        text: i18n("Time since last successful reading")
    }

    Item {
        Layout.fillHeight: true
    }
}
