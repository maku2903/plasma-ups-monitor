import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {

    WidgetLanguage {
        id: labels
    }
    property alias colorIndex: colorPicker.currentIndex
    property alias pulse: pulseCheckBox.checked
    property alias readingIndex: readingPicker.currentIndex

    QQC2.ComboBox {
        id: colorPicker
        Kirigami.FormData.label: labels.text("Color")
        model: [labels.text("Theme default"), labels.text("Warning"), labels.text("Critical"), labels.text("Positive")]
    }

    QQC2.CheckBox {
        id: pulseCheckBox
        text: labels.text("Pulse the icon")
    }

    QQC2.ComboBox {
        id: readingPicker
        Kirigami.FormData.label: labels.text("Panel reading")
        model: [labels.text("Keep normal readings"), labels.text("Show estimated runtime"), labels.text("Show battery charge")]
    }
}
