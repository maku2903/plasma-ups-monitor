import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    property alias colorIndex: colorPicker.currentIndex
    property alias pulse: pulseCheckBox.checked
    property alias readingIndex: readingPicker.currentIndex

    QQC2.ComboBox {
        id: colorPicker
        Kirigami.FormData.label: i18n("Color")
        model: [i18n("Theme default"), i18n("Warning"), i18n("Critical"), i18n("Positive")]
    }

    QQC2.CheckBox {
        id: pulseCheckBox
        text: i18n("Pulse the icon")
    }

    QQC2.ComboBox {
        id: readingPicker
        Kirigami.FormData.label: i18n("Panel reading")
        model: [i18n("Keep normal readings"), i18n("Show estimated runtime"), i18n("Show battery charge")]
    }
}
