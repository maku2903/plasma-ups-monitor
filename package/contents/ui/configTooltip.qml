import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

ColumnLayout {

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

    QQC2.CheckBox {
        id: statusCheckBox
        text: labels.text("Status")
    }

    QQC2.CheckBox {
        id: runtimeCheckBox
        text: labels.text("Estimated runtime")
    }

    QQC2.CheckBox {
        id: powerLossCheckBox
        text: labels.text("Last power loss")
    }

    QQC2.CheckBox {
        id: alarmCheckBox
        text: labels.text("Alarm details")
    }

    QQC2.CheckBox {
        id: chargeCheckBox
        text: labels.text("Battery charge (%)")
    }

    QQC2.CheckBox {
        id: powerCheckBox
        text: labels.text("Power (W)")
    }

    QQC2.CheckBox {
        id: loadCheckBox
        text: labels.text("UPS load (%)")
    }

    QQC2.CheckBox {
        id: inputVoltageCheckBox
        text: labels.text("Input voltage")
    }

    QQC2.CheckBox {
        id: outputVoltageCheckBox
        text: labels.text("Output voltage")
    }

    QQC2.CheckBox {
        id: batteryStatusCheckBox
        text: labels.text("Battery health")
    }

    QQC2.CheckBox {
        id: testResultCheckBox
        text: labels.text("Last self-test result")
    }

    QQC2.CheckBox {
        id: lastReadingCheckBox
        text: labels.text("Time since last successful reading")
    }

    Item {
        Layout.fillHeight: true
    }
}
