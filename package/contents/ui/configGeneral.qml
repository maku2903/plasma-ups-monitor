import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

SettingsPage {
    id: root

    WidgetLanguage {
        id: labels
    }

    property string cfg_uiLanguage: "system"
    property alias cfg_upsName: upsNameField.text
    property alias cfg_refreshSeconds: refreshSpin.value
    property alias cfg_showPanelIcon: panelIconCheckBox.checked
    property alias cfg_showPanelCharge: panelChargeCheckBox.checked
    property alias cfg_showPanelPower: panelPowerCheckBox.checked
    property alias cfg_showPanelRuntime: panelRuntimeCheckBox.checked

    ListModel {
        id: detectedUpsModel
    }

    function extractPayload(data) {
        const namedKeys = ["stdout", "output", "data", "text"]
        for (let i = 0; i < namedKeys.length; ++i) {
            const value = data[namedKeys[i]]
            if (typeof value === "string" && value.length > 0) {
                return value
            }
        }

        for (const key in data) {
            const value = data[key]
            if (typeof value === "string" && value.length > 0) {
                return value
            }
        }

        return ""
    }

    function setDetectedUps(payload) {
        detectedUpsModel.clear()

        const lines = payload.split(/\r?\n/)
        for (let i = 0; i < lines.length; ++i) {
            const name = lines[i].trim()
            if (!name.length) {
                continue
            }
            detectedUpsModel.append({
                value: name + "@localhost",
                label: name + "@localhost"
            })
        }

        detectedUpsCombo.currentIndex = -1
        for (let i = 0; i < detectedUpsModel.count; ++i) {
            if (detectedUpsModel.get(i).value === upsNameField.text) {
                detectedUpsCombo.currentIndex = i
                break
            }
        }
    }

    readonly property string detectCommand: "/bin/sh -lc 'upsc -l 2>/dev/null'"

    P5Support.DataSource {
        id: detectSource
        engine: "executable"
        connectedSources: [root.detectCommand]

        onNewData: function(sourceName, data) {
            if (sourceName !== root.detectCommand) {
                return
            }
            root.setDetectedUps(root.extractPayload(data))
        }
    }

    title: labels.text("General")

    SettingsSection {
        title: labels.text("Language")

        QQC2.ComboBox {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 16
            Accessible.name: labels.text("Language")
            textRole: "name"
            valueRole: "code"
            model: [
                {name: labels.kdeText("Follow KDE language"), code: "system"},
                {name: "English", code: "en"},
                {name: "Deutsch", code: "de"},
                {name: "Français", code: "fr"},
                {name: "Polski", code: "pl"},
                {name: "Italiano", code: "it"},
                {name: "Español", code: "es"},
                {name: "日本語", code: "ja"},
                {name: "简体中文", code: "zh_CN"}
            ]
            currentIndex: {
                const index = model.findIndex(option => option.code === root.cfg_uiLanguage)
                return index < 0 ? 1 : index
            }
            onActivated: root.cfg_uiLanguage = currentValue
        }
    }

    SettingsSection {
        title: labels.text("UPS connection")

        QQC2.Label {
            text: labels.text("UPS name")
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.ComboBox {
                id: detectedUpsCombo
                Accessible.name: labels.text("Detected local UPS")
                Layout.fillWidth: true
                model: detectedUpsModel
                textRole: "label"
                enabled: detectedUpsModel.count > 0
                displayText: currentIndex >= 0 ? currentText : labels.text("Detected local UPS")

                onActivated: {
                    if (currentIndex >= 0) {
                        upsNameField.text = detectedUpsModel.get(currentIndex).value
                    }
                }
            }

            QQC2.Button {
                text: labels.text("Refresh")
                onClicked: {
                    detectSource.connectedSources = []
                    detectSource.connectedSources = [root.detectCommand]
                }
            }
        }

        QQC2.TextField {
            id: upsNameField
            Accessible.name: labels.text("UPS name")
            Layout.fillWidth: true
            placeholderText: "eaton@localhost"

            onTextChanged: {
                detectedUpsCombo.currentIndex = -1
                for (let i = 0; i < detectedUpsModel.count; ++i) {
                    if (detectedUpsModel.get(i).value === text) {
                        detectedUpsCombo.currentIndex = i
                        break
                    }
                }
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: detectedUpsModel.count > 0
                ? labels.text("Choose a detected local UPS or enter a custom NUT target below.")
                : labels.text("No local UPS detected. Enter a custom NUT target below, for example eaton@localhost.")
            opacity: 0.7
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true

            QQC2.Label {
                Layout.maximumWidth: Math.max(0, parent.width - refreshSpin.implicitWidth - parent.spacing * 2)
                wrapMode: Text.Wrap
                text: labels.text("Refresh interval (seconds)")
            }

            QQC2.SpinBox {
                id: refreshSpin
                Accessible.name: labels.text("Refresh interval (seconds)")
                from: 3
                to: 3600
                editable: true
            }

            Item {
                Layout.fillWidth: true
            }
        }
    }

    SettingsSection {
        title: labels.text("Show in panel")

        SettingsGrid {
            QQC2.CheckBox {
                id: panelIconCheckBox
                Layout.fillWidth: true
                text: labels.text("Battery icon")
            }

            QQC2.CheckBox {
                id: panelChargeCheckBox
                Layout.fillWidth: true
                text: labels.text("Battery charge (%)")
            }

            QQC2.CheckBox {
                id: panelPowerCheckBox
                Layout.fillWidth: true
                text: labels.text("Power (W)")
            }

            QQC2.CheckBox {
                id: panelRuntimeCheckBox
                Layout.fillWidth: true
                text: labels.text("Estimated runtime")
            }
        }
    }
}
