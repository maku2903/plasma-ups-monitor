import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

ColumnLayout {
    property alias cfg_panelBatteryFixedSize: fixedSizeCheckBox.checked
    property alias cfg_panelBatteryWidth: widthSpinBox.value
    property alias cfg_panelBatteryHeight: heightSpinBox.value

    QQC2.CheckBox {
        id: fixedSizeCheckBox
        text: i18n("Use a fixed battery size")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true
        enabled: fixedSizeCheckBox.checked

        QQC2.SpinBox {
            id: widthSpinBox
            Kirigami.FormData.label: i18n("Width (px)")
            from: 20
            to: 160
            editable: true
        }

        QQC2.SpinBox {
            id: heightSpinBox
            Kirigami.FormData.label: i18n("Height (px)")
            from: 8
            to: 64
            editable: true
        }
    }

    Item {
        Layout.fillHeight: true
    }
}
