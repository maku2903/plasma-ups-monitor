import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC2.Control {
    id: card

    property string title
    default property alias fields: fieldLayout.data

    Layout.fillWidth: true
    padding: Kirigami.Units.largeSpacing * 2
    leftPadding: padding
    rightPadding: padding
    topPadding: padding
    bottomPadding: padding

    background: Rectangle {
        radius: Kirigami.Units.smallSpacing * 2
        color: Kirigami.Theme.alternateBackgroundColor
        border.color: Qt.alpha(Kirigami.Theme.textColor, 0.22)
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        QQC2.Label {
            Layout.fillWidth: true
            text: card.title
            font.bold: true
            wrapMode: Text.Wrap
        }

        ColumnLayout {
            id: fieldLayout

            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing * 2
        }
    }
}
