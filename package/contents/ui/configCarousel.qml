import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2

ColumnLayout {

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

    QQC2.CheckBox {
        id: enableCarousel
        text: labels.text("Rotate panel readings")
    }

    QQC2.CheckBox {
        id: carouselCharge
        enabled: enableCarousel.checked
        text: labels.text("Battery charge (%)")
    }

    QQC2.CheckBox {
        id: carouselPower
        enabled: enableCarousel.checked
        text: labels.text("Power (W)")
    }

    QQC2.CheckBox {
        id: carouselRuntime
        enabled: enableCarousel.checked
        text: labels.text("Estimated runtime")
    }

    QQC2.CheckBox {
        id: carouselLoad
        enabled: enableCarousel.checked
        text: labels.text("UPS load (%)")
    }

    QQC2.CheckBox {
        id: carouselInputVoltage
        enabled: enableCarousel.checked
        text: labels.text("Input voltage")
    }

    QQC2.CheckBox {
        id: carouselOutputVoltage
        enabled: enableCarousel.checked
        text: labels.text("Output voltage")
    }

    QQC2.CheckBox {
        id: carouselBatteryStatus
        enabled: enableCarousel.checked
        text: labels.text("Battery health")
    }

    QQC2.CheckBox {
        id: carouselTestResult
        enabled: enableCarousel.checked
        text: labels.text("Last self-test result")
    }

    QQC2.CheckBox {
        id: carouselLastReading
        enabled: enableCarousel.checked
        text: labels.text("Time since last successful reading")
    }

    QQC2.Label {
        enabled: enableCarousel.checked
        text: labels.text("Time per reading (seconds)")
    }

    QQC2.SpinBox {
        id: carouselSeconds
        enabled: enableCarousel.checked
        from: 1
        to: 60
        editable: true
    }

    QQC2.Label {
        enabled: enableCarousel.checked
        text: labels.text("Transition")
    }

    QQC2.ComboBox {
        id: carouselAnimation
        enabled: enableCarousel.checked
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
        visible: fadeDuration.visible
        enabled: fadeDuration.enabled
        text: labels.text("Fade out and in duration (ms)")
    }

    QQC2.SpinBox {
        id: fadeDuration
        visible: carouselAnimation.currentIndex === CompactRepresentation.Fade
        enabled: enableCarousel.checked
        from: 100
        to: 900
        stepSize: 20
        editable: true
    }

    Item {
        Layout.fillHeight: true
    }
}
