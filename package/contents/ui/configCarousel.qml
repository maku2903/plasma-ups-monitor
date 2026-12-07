import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

SettingsPage {

    WidgetLanguage {
        id: labels
    }
    property alias cfg_panelCarouselEnabled: enableCarousel.checked
    property alias cfg_panelCarouselCharge: carouselCharge.checked
    property alias cfg_panelCarouselPower: carouselPower.checked
    property alias cfg_panelCarouselRuntime: carouselRuntime.checked
    property alias cfg_panelCarouselLoad: carouselLoad.checked
    property alias cfg_panelCarouselInputVoltage: carouselInputVoltage.checked
    property alias cfg_panelCarouselOutputVoltage: carouselOutputVoltage.checked
    property alias cfg_panelCarouselBatteryStatus: carouselBatteryStatus.checked
    property alias cfg_panelCarouselTestResult: carouselTestResult.checked
    property alias cfg_panelCarouselLastReading: carouselLastReading.checked
    property alias cfg_panelCarouselSeconds: carouselSeconds.value
    property alias cfg_panelCarouselAnimation: carouselAnimation.currentIndex
    property alias cfg_panelCarouselFadeDuration: fadeDuration.value

    title: labels.text("Carousel")

    SettingsSection {
        title: labels.text("Live readings")

        QQC2.CheckBox {
            id: enableCarousel
            Layout.fillWidth: true
            text: labels.text("Rotate panel readings")
        }

        SettingsGrid {
            enabled: enableCarousel.checked

            QQC2.CheckBox {
                id: carouselCharge
                Layout.fillWidth: true
                text: labels.text("Battery charge (%)")
            }

            QQC2.CheckBox {
                id: carouselPower
                Layout.fillWidth: true
                text: labels.text("Power (W)")
            }

            QQC2.CheckBox {
                id: carouselRuntime
                Layout.fillWidth: true
                text: labels.text("Estimated runtime")
            }

            QQC2.CheckBox {
                id: carouselLoad
                Layout.fillWidth: true
                text: labels.text("UPS load (%)")
            }

            QQC2.CheckBox {
                id: carouselInputVoltage
                Layout.fillWidth: true
                text: labels.text("Input voltage")
            }

            QQC2.CheckBox {
                id: carouselOutputVoltage
                Layout.fillWidth: true
                text: labels.text("Output voltage")
            }

            QQC2.CheckBox {
                id: carouselBatteryStatus
                Layout.fillWidth: true
                text: labels.text("Battery health")
            }

            QQC2.CheckBox {
                id: carouselTestResult
                Layout.fillWidth: true
                text: labels.text("Last self-test result")
            }

            QQC2.CheckBox {
                id: carouselLastReading
                Layout.fillWidth: true
                text: labels.text("Time since last successful reading")
            }
        }
    }

    SettingsSection {
        title: labels.text("Timing and transition")

        SettingsGrid {
            enabled: enableCarousel.checked

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: labels.text("Time per reading (seconds)")
            }

            QQC2.SpinBox {
                id: carouselSeconds
                Accessible.name: labels.text("Time per reading (seconds)")
                from: 1
                to: 60
                editable: true
            }

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: labels.text("Transition")
            }

            QQC2.ComboBox {
                id: carouselAnimation
                Layout.fillWidth: true
                Accessible.name: labels.text("Transition")
                model: [
                    labels.text("Instant"),
                    labels.text("Slide left to right"),
                    labels.text("Slide top to bottom"),
                    labels.text("Fade out and in"),
                    labels.text("Slide right to left"),
                    labels.text("Slide bottom to top")
                ]
            }

            QQC2.Label {
                Layout.fillWidth: true
                visible: fadeDuration.visible
                wrapMode: Text.Wrap
                text: labels.text("Fade out and in duration (ms)")
            }

            QQC2.SpinBox {
                id: fadeDuration
                Accessible.name: labels.text("Fade out and in duration (ms)")
                visible: carouselAnimation.currentIndex === CompactRepresentation.Fade
                from: 100
                to: 900
                stepSize: 20
                editable: true
            }
        }
    }
}
