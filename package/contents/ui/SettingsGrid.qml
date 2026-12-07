import QtQuick.Layouts
import org.kde.kirigami as Kirigami

GridLayout {
    Layout.fillWidth: true
    columns: width >= Kirigami.Units.gridUnit * 27 ? 2 : 1
    uniformCellWidths: true
    columnSpacing: Kirigami.Units.largeSpacing * 2
    rowSpacing: Kirigami.Units.smallSpacing * 2
}
