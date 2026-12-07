import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

QQC2.ScrollView {
    id: page

    WidgetLanguage {
        id: labels
    }

    property alias cfg_panelBatteryFixedSize: fixedSizeCheckBox.checked
    property alias cfg_panelBatteryWidth: widthSpinBox.value
    property alias cfg_panelBatteryHeight: heightSpinBox.value
    property alias cfg_stateBehaviorEnabled: stateBehavior.checked
    property alias cfg_stateOnBatteryColor: onBattery.colorIndex
    property alias cfg_stateOnBatteryPulse: onBattery.pulse
    property alias cfg_stateOnBatteryReading: onBattery.readingIndex
    property alias cfg_stateLowColor: lowBattery.colorIndex
    property alias cfg_stateLowPulse: lowBattery.pulse
    property alias cfg_stateLowReading: lowBattery.readingIndex
    property alias cfg_stateUseChargeThreshold: useChargeThreshold.checked
    property alias cfg_stateChargeThreshold: chargeThreshold.value
    property alias cfg_stateUseRuntimeThreshold: useRuntimeThreshold.checked
    property alias cfg_stateRuntimeThreshold: runtimeThreshold.value
    property alias cfg_stateChargingOutline: chargingOutline.checked
    property alias cfg_stateChargingPlug: chargingPlug.checked
    property alias cfg_stateAlarmEmphasis: alarmEmphasis.checked
    property alias cfg_stateUnavailableAge: unavailableAge.checked
    property alias cfg_stateNotifyAlarm: notifyAlarm.checked

    contentWidth: availableWidth
    implicitHeight: Math.min(contentHeight, Kirigami.Units.gridUnit * 24)
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff
    QQC2.ScrollBar.vertical.policy: QQC2.ScrollBar.AlwaysOn

    ColumnLayout {
        width: page.availableWidth
        spacing: Kirigami.Units.largeSpacing

        QQC2.CheckBox {
            id: fixedSizeCheckBox
            text: labels.text("Use a fixed battery size")
        }

        Kirigami.FormLayout {
            Layout.fillWidth: true
            enabled: fixedSizeCheckBox.checked

            QQC2.SpinBox {
                id: widthSpinBox
                Kirigami.FormData.label: labels.text("Width (px)")
                from: 20
                to: 160
                editable: true
            }

            QQC2.SpinBox {
                id: heightSpinBox
                Kirigami.FormData.label: labels.text("Height (px)")
                from: 8
                to: 64
                editable: true
            }
        }

        QQC2.CheckBox {
            id: stateBehavior
            text: labels.text("Change icon behavior based on UPS state")
        }

        QQC2.GroupBox {
            Layout.fillWidth: true
            title: labels.text("On battery")
            enabled: stateBehavior.checked

            BatteryStateProfile {
                id: onBattery
                width: parent.width
            }
        }

        QQC2.GroupBox {
            Layout.fillWidth: true
            title: labels.text("Low battery")
            enabled: stateBehavior.checked

            ColumnLayout {
                width: parent.width

                BatteryStateProfile {
                    id: lowBattery
                    Layout.fillWidth: true
                }

                Kirigami.FormLayout {
                    Layout.fillWidth: true

                    QQC2.CheckBox {
                        id: useChargeThreshold
                        text: labels.text("Warn at or below battery charge threshold")
                    }

                    QQC2.SpinBox {
                        id: chargeThreshold
                        Kirigami.FormData.label: labels.text("Battery charge (%)")
                        enabled: useChargeThreshold.checked
                        from: 1
                        to: 100
                        editable: true
                    }

                    QQC2.CheckBox {
                        id: useRuntimeThreshold
                        text: labels.text("Warn at or below runtime threshold")
                    }

                    QQC2.SpinBox {
                        id: runtimeThreshold
                        Kirigami.FormData.label: labels.text("Estimated runtime (minutes)")
                        enabled: useRuntimeThreshold.checked
                        from: 1
                        to: 120
                        editable: true
                    }
                }
            }
        }

        QQC2.GroupBox {
            Layout.fillWidth: true
            title: labels.text("Charging")
            enabled: stateBehavior.checked

            ColumnLayout {
                width: parent.width
                QQC2.CheckBox {
                    id: chargingOutline
                    text: labels.text("Use a green outline")
                }
                QQC2.CheckBox {
                    id: chargingPlug
                    text: labels.text("Show a plug marker")
                }
            }
        }

        QQC2.GroupBox {
            Layout.fillWidth: true
            title: labels.text("Alarm and battery replacement")
            enabled: stateBehavior.checked

            ColumnLayout {
                width: parent.width
                QQC2.CheckBox {
                    id: alarmEmphasis
                    text: labels.text("Highlight the alarm on the panel")
                }
                QQC2.CheckBox {
                    id: notifyAlarm
                    text: labels.text("Send a desktop notification for a new alarm")
                }
            }
        }

        QQC2.GroupBox {
            Layout.fillWidth: true
            title: labels.text("No telemetry")
            enabled: stateBehavior.checked

            QQC2.CheckBox {
                id: unavailableAge
                text: labels.text("Show time since last successful reading")
            }
        }
    }
}
