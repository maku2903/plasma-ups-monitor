import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

SettingsPage {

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

    title: labels.text("Battery icon")

    SettingsSection {
        title: labels.text("Icon size")

        QQC2.CheckBox {
            id: fixedSizeCheckBox
            Layout.fillWidth: true
            text: labels.text("Use a fixed battery size")
        }

        SettingsGrid {
            enabled: fixedSizeCheckBox.checked

            ColumnLayout {
                Layout.fillWidth: true

                QQC2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: labels.text("Width (px)")
                }

                QQC2.SpinBox {
                    id: widthSpinBox
                    Accessible.name: labels.text("Width (px)")
                    from: 20
                    to: 160
                    editable: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true

                QQC2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: labels.text("Height (px)")
                }

                QQC2.SpinBox {
                    id: heightSpinBox
                    Accessible.name: labels.text("Height (px)")
                    from: 8
                    to: 64
                    editable: true
                }
            }
        }
    }

    SettingsSection {
        title: labels.text("Behavior by state")

        QQC2.CheckBox {
            id: stateBehavior
            Layout.fillWidth: true
            text: labels.text("Change icon behavior based on UPS state")
        }
    }

    SettingsSection {
        visible: stateBehavior.checked
        title: labels.text("On battery")

        BatteryStateProfile {
            id: onBattery
        }
    }

    SettingsSection {
        visible: stateBehavior.checked
        title: labels.text("Low battery")

        BatteryStateProfile {
            id: lowBattery
        }

        Kirigami.Separator {
            Layout.fillWidth: true
        }

        SettingsGrid {
            ColumnLayout {
                Layout.fillWidth: true

                QQC2.CheckBox {
                    id: useChargeThreshold
                    Layout.fillWidth: true
                    text: labels.text("Warn at or below battery charge threshold")
                }

                RowLayout {
                    Layout.fillWidth: true
                    enabled: useChargeThreshold.checked

                    QQC2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: labels.text("Battery charge (%)")
                    }

                    QQC2.SpinBox {
                        id: chargeThreshold
                        Accessible.name: labels.text("Battery charge (%)")
                        from: 1
                        to: 100
                        editable: true
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true

                QQC2.CheckBox {
                    id: useRuntimeThreshold
                    Layout.fillWidth: true
                    text: labels.text("Warn at or below runtime threshold")
                }

                RowLayout {
                    Layout.fillWidth: true
                    enabled: useRuntimeThreshold.checked

                    QQC2.Label {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        text: labels.text("Estimated runtime (minutes)")
                    }

                    QQC2.SpinBox {
                        id: runtimeThreshold
                        Accessible.name: labels.text("Estimated runtime (minutes)")
                        from: 1
                        to: 120
                        editable: true
                    }
                }
            }
        }
    }

    SettingsSection {
        visible: stateBehavior.checked
        title: labels.text("Charging")

        SettingsGrid {
            QQC2.CheckBox {
                id: chargingOutline
                Layout.fillWidth: true
                text: labels.text("Use a green outline")
            }

            QQC2.CheckBox {
                id: chargingPlug
                Layout.fillWidth: true
                text: labels.text("Show a plug marker")
            }
        }
    }

    SettingsSection {
        visible: stateBehavior.checked
        title: labels.text("Alarm and battery replacement")

        SettingsGrid {
            QQC2.CheckBox {
                id: alarmEmphasis
                Layout.fillWidth: true
                text: labels.text("Highlight the alarm on the panel")
            }

            QQC2.CheckBox {
                id: notifyAlarm
                Layout.fillWidth: true
                text: labels.text("Send a desktop notification for a new alarm")
            }
        }
    }

    SettingsSection {
        visible: stateBehavior.checked
        title: labels.text("No telemetry")

        QQC2.CheckBox {
            id: unavailableAge
            Layout.fillWidth: true
            text: labels.text("Show time since last successful reading")
        }
    }
}
