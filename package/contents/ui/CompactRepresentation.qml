import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: compact

    readonly property int padding: Kirigami.Units.smallSpacing
    readonly property int iconSize: Kirigami.Units.iconSizes.medium
    readonly property real stackedTextHeight: chargeLabel.implicitHeight + secondaryLabel.implicitHeight

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Math.max(iconSize, stackedTextHeight) + padding * 2
    Layout.preferredWidth: implicitWidth

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: compact.padding
        spacing: compact.padding

        Kirigami.Icon {
            source: root.iconName
            Layout.preferredWidth: Math.max(0, Math.min(compact.iconSize, row.height))
            Layout.preferredHeight: Layout.preferredWidth
            opacity: root.info.onBattery ? 0.75 : 1

            SequentialAnimation on opacity {
                running: root.info.onBattery
                loops: Animation.Infinite
                OpacityAnimator { from: 1; to: 0.45; duration: 700 }
                OpacityAnimator { from: 0.45; to: 1; duration: 700 }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: row.height >= compact.stackedTextHeight ? 1 : 2
            rowSpacing: 0
            columnSpacing: compact.padding

            QQC2.Label {
                id: chargeLabel
                Layout.fillWidth: true
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                text: root.info.ok ? root.percentText : i18n("UPS")
                color: root.statusColor
                elide: Text.ElideRight
            }

            QQC2.Label {
                id: secondaryLabel
                Layout.fillWidth: true
                Layout.preferredWidth: Math.min(implicitWidth, Kirigami.Units.gridUnit * 6)
                text: root.compactSecondaryText
                opacity: 0.75
                font.pointSize: Math.max(8, Kirigami.Theme.defaultFont.pointSize - 1)
                elide: Text.ElideRight
            }
        }
    }
}
