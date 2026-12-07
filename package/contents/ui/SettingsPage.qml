import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC2.ScrollView {
    id: page

    property string title
    default property alias sections: sectionLayout.data

    readonly property int gutter: Kirigami.Units.largeSpacing * 2

    contentWidth: availableWidth
    contentHeight: sectionLayout.implicitHeight + gutter * 2
    implicitWidth: Kirigami.Units.gridUnit * 32
    implicitHeight: Math.min(contentHeight + topPadding + bottomPadding, Kirigami.Units.gridUnit * 28)
    QQC2.ScrollBar.horizontal.policy: QQC2.ScrollBar.AlwaysOff

    contentItem: Flickable {
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        ColumnLayout {
            id: sectionLayout

            width: Math.max(0, Math.min(page.availableWidth - page.gutter * 2, Kirigami.Units.gridUnit * 43))
            x: Math.max(0, (page.availableWidth - width) / 2)
            y: page.gutter
            spacing: Kirigami.Units.largeSpacing * 2

            Kirigami.Heading {
                Layout.fillWidth: true
                level: 1
                text: page.title
                wrapMode: Text.Wrap
            }
        }
    }
}
