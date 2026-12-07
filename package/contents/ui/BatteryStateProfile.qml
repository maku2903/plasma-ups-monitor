import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

ColumnLayout {
    Layout.fillWidth: true

    WidgetLanguage {
        id: labels
    }

    property alias colorIndex: colorPicker.currentIndex
    property alias pulse: pulseCheckBox.checked
    property alias readingIndex: readingPicker.currentIndex

    SettingsGrid {
        ColumnLayout {
            Layout.fillWidth: true

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: labels.text("Color")
            }

            QQC2.ComboBox {
                id: colorPicker
                Layout.fillWidth: true
                Accessible.name: labels.text("Color")
                model: [labels.text("Theme default"), labels.text("Warning"), labels.text("Critical"), labels.text("Positive")]
            }
        }

        ColumnLayout {
            Layout.fillWidth: true

            QQC2.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: labels.text("Panel reading")
            }

            QQC2.ComboBox {
                id: readingPicker
                Layout.fillWidth: true
                Accessible.name: labels.text("Panel reading")
                model: [labels.text("Keep normal readings"), labels.text("Show estimated runtime"), labels.text("Show battery charge")]
            }
        }
    }

    QQC2.CheckBox {
        id: pulseCheckBox
        Layout.fillWidth: true
        text: labels.text("Pulse the icon")
    }
}
