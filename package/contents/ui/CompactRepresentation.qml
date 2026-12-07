import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: compact

    WidgetLanguage {
        id: labels
    }

    enum CarouselAnimation { Instant, HorizontalSlide, VerticalSlide, Fade, ReverseHorizontalSlide, ReverseVerticalSlide }

    readonly property int padding: Kirigami.Units.smallSpacing
    readonly property bool showPlaceholder: !root.showPanelIcon && !root.showPanelCharge
        && !root.showPanelPower && !root.showPanelRuntime
    readonly property bool showSeparateCharge: (root.showPanelCharge && !root.showPanelIcon) || showPlaceholder
    readonly property real stackedTextHeight:
        (chargeLabel.visible ? chargeLabel.implicitHeight : 0)
        + (powerLabel.visible ? powerLabel.implicitHeight : 0)
        + (runtimeLabel.visible ? runtimeLabel.implicitHeight : 0)
    readonly property real panelIconSize: root.showPanelIcon ? batteryIcon.maximumHeight : 0
    readonly property bool readoutPinned: root.panelPinnedReadout !== ""
    readonly property bool carouselActive: !readoutPinned && root.panelCarouselEnabled && root.panelCarouselReadouts.length > 0
    readonly property string carouselText: carouselActive
        ? root[root.panelCarouselReadouts[carouselIndex]] ?? ""
        : ""
    readonly property bool dynamicReadout: readoutPinned || carouselActive
    readonly property string dynamicText: readoutPinned ? root.panelPinnedReadout : carouselText
    property int carouselIndex: 0
    property real transitionProgress: 0
    readonly property real horizontalSlide: root.panelCarouselAnimation === CompactRepresentation.HorizontalSlide
        ? transitionProgress
        : root.panelCarouselAnimation === CompactRepresentation.ReverseHorizontalSlide ? -transitionProgress : 0
    readonly property real verticalSlide: root.panelCarouselAnimation === CompactRepresentation.VerticalSlide
        ? transitionProgress
        : root.panelCarouselAnimation === CompactRepresentation.ReverseVerticalSlide ? -transitionProgress : 0
    readonly property real readoutOpacity: root.panelCarouselAnimation === CompactRepresentation.Fade
        ? 1 - Math.abs(transitionProgress) : 1
    readonly property int transitionDuration: root.panelCarouselAnimation === CompactRepresentation.Fade
        ? root.panelCarouselFadeDuration : 240

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: (root.verticalPanel ? row.implicitHeight
        : Math.max(panelIconSize, stackedTextHeight, carouselLabel.visible ? carouselLabel.implicitHeight : 0))
        + padding * 2
    Layout.preferredWidth: root.verticalPanel ? -1 : implicitWidth
    Layout.preferredHeight: root.verticalPanel ? implicitHeight : -1

    onCarouselActiveChanged: carouselIndex = 0

    function advanceReadout() {
        carouselIndex = (carouselIndex + 1) % root.panelCarouselReadouts.length
    }

    function cancelReadoutTransition() {
        readoutTransition.stop()
        transitionProgress = 0
    }

    Connections {
        target: root
        function onPanelCarouselReadoutsChanged() {
            compact.cancelReadoutTransition()
            compact.carouselIndex = 0
        }
        function onPanelCarouselAnimationChanged() {
            compact.cancelReadoutTransition()
        }
        function onPanelCarouselFadeDurationChanged() {
            if (root.panelCarouselAnimation === CompactRepresentation.Fade)
                compact.cancelReadoutTransition()
        }
    }

    Timer {
        id: carouselTimer

        interval: root.panelCarouselSeconds * 1000
        running: compact.visible && compact.carouselActive && root.panelCarouselReadouts.length > 1
        repeat: true
        onRunningChanged: {
            if (!running)
                compact.cancelReadoutTransition()
        }
        onTriggered: {
            if (root.panelCarouselAnimation >= CompactRepresentation.HorizontalSlide
                && root.panelCarouselAnimation <= CompactRepresentation.ReverseVerticalSlide) {
                readoutTransition.start()
            } else {
                compact.advanceReadout()
            }
        }
    }

    SequentialAnimation {
        id: readoutTransition

        NumberAnimation {
            target: compact
            property: "transitionProgress"
            from: 0
            to: 1
            duration: Math.floor(compact.transitionDuration / 2)
            easing.type: Easing.InQuad
        }
        ScriptAction {
            script: {
                compact.transitionProgress = -1
                compact.advanceReadout()
            }
        }
        NumberAnimation {
            target: compact
            property: "transitionProgress"
            from: -1
            to: 0
            duration: Math.ceil(compact.transitionDuration / 2)
            easing.type: Easing.OutQuad
        }
    }

    GridLayout {
        id: row
        anchors.fill: parent
        anchors.margins: compact.padding
        columns: root.verticalPanel ? 1 : 2
        columnSpacing: compact.padding
        rowSpacing: compact.padding

        Item {
            id: batteryIcon

            readonly property var charge: root.info.batteryPercent
            readonly property bool hasCharge: root.info.ok && charge !== null && charge !== undefined
                && charge !== "" && Number.isFinite(Number(charge))
            readonly property real fillRatio: hasCharge ? Math.max(0, Math.min(1, Number(charge) / 100)) : 0
            readonly property real aspectRatio: compact.dynamicReadout && !root.panelStateUnavailable
                ? 4.5 : root.showPanelCharge ? 3 : 1.8
            readonly property bool fixedSize: root.panelBatterySize.width > 0
            readonly property int maximumHeight: fixedSize ? root.panelBatterySize.height
                : Math.round(Kirigami.Units.gridUnit * 0.72)
            readonly property real availableHeight: root.verticalPanel
                ? (fixedSize ? maximumHeight : row.width / aspectRatio)
                : row.height
            readonly property int batteryHeight: Math.max(0, Math.floor(Math.min(maximumHeight, availableHeight)))
            readonly property int requestedWidth: fixedSize ? root.panelBatterySize.width
                : Math.round(batteryHeight * aspectRatio)
            readonly property color outlineColor: root.panelOutlineColor
            property real pulseOpacity: 1

            visible: root.showPanelIcon
            Layout.preferredWidth: root.verticalPanel ? Math.min(requestedWidth, row.width) : requestedWidth
            Layout.preferredHeight: batteryHeight
            Layout.alignment: Qt.AlignHCenter
            Layout.rightMargin: stateBadge.visible && !root.verticalPanel ? stateBadge.width + 2 : 0
            Layout.bottomMargin: stateBadge.visible && root.verticalPanel ? stateBadge.height + 2 : 0
            opacity: iconPulse.running ? pulseOpacity : 1

            Rectangle {
                id: batteryBody

                visible: !root.panelStateUnavailable && (batteryIcon.hasCharge || compact.dynamicReadout)
                width: Math.max(0, batteryIcon.width - terminal.width)
                height: batteryIcon.height
                color: "transparent"
                border.width: 1
                border.color: batteryIcon.outlineColor

                Item {
                    anchors.fill: parent
                    anchors.margins: 2
                    clip: compact.carouselActive

                    Text {
                        id: batteryReadout

                        anchors.fill: parent
                        visible: compact.dynamicReadout || root.showPanelCharge
                        text: compact.dynamicReadout ? compact.dynamicText : root.percentText
                        textFormat: Text.PlainText
                        color: Kirigami.Theme.textColor
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        fontSizeMode: Text.HorizontalFit
                        minimumPixelSize: 5
                        elide: Text.ElideRight
                        font.bold: true
                        font.pixelSize: Math.max(1, Math.floor(batteryBody.height * 0.75))
                        opacity: compact.readoutOpacity
                        transform: Translate {
                            x: compact.horizontalSlide * batteryReadout.width
                            y: compact.verticalSlide * batteryReadout.height
                        }
                    }

                    Rectangle {
                        width: parent.width * batteryIcon.fillRatio
                        height: parent.height
                        color: batteryIcon.outlineColor
                        clip: true

                        Text {
                            width: batteryReadout.width
                            height: batteryReadout.height
                            visible: batteryReadout.visible
                            text: batteryReadout.text
                            textFormat: batteryReadout.textFormat
                            color: Kirigami.Theme.backgroundColor
                            horizontalAlignment: batteryReadout.horizontalAlignment
                            verticalAlignment: batteryReadout.verticalAlignment
                            fontSizeMode: batteryReadout.fontSizeMode
                            minimumPixelSize: batteryReadout.minimumPixelSize
                            elide: batteryReadout.elide
                            font: batteryReadout.font
                            opacity: batteryReadout.opacity
                            transform: Translate {
                                x: compact.horizontalSlide * batteryReadout.width
                                y: compact.verticalSlide * batteryReadout.height
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: terminal

                visible: batteryBody.visible
                anchors.left: batteryBody.right
                anchors.verticalCenter: batteryBody.verticalCenter
                width: 2
                height: Math.round(batteryBody.height / 3)
                color: batteryIcon.outlineColor
            }

            Kirigami.Icon {
                anchors.centerIn: parent
                width: height
                height: Math.min(parent.width, Kirigami.Units.iconSizes.medium)
                visible: !batteryBody.visible
                source: "battery-missing"
            }

            SequentialAnimation {
                id: iconPulse
                running: batteryIcon.visible && root.panelIconPulses
                loops: Animation.Infinite
                NumberAnimation { target: batteryIcon; property: "pulseOpacity"; from: 1; to: 0.45; duration: 700 }
                NumberAnimation { target: batteryIcon; property: "pulseOpacity"; from: 0.45; to: 1; duration: 700 }
            }

            Item {
                id: stateBadge

                visible: root.panelPlugMarker || root.panelAlarmMarker
                width: 10
                height: 10
                x: root.verticalPanel ? (parent.width - width) / 2 : parent.width + 2
                y: root.verticalPanel ? parent.height + 2 : (parent.height - height) / 2

                Kirigami.Icon {
                    anchors.fill: parent
                    visible: root.panelAlarmMarker
                    source: "emblem-warning"
                }

                Column {
                    anchors.centerIn: parent
                    visible: root.panelPlugMarker

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 2
                        Rectangle { width: 1; height: 2; color: batteryIcon.outlineColor }
                        Rectangle { width: 1; height: 2; color: batteryIcon.outlineColor }
                    }
                    Rectangle { width: 6; height: 4; radius: 1; color: batteryIcon.outlineColor }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 2
                        height: 2
                        color: batteryIcon.outlineColor
                    }
                }
            }
        }

        GridLayout {
            visible: !compact.dynamicReadout && (compact.showSeparateCharge || root.showPanelPower || root.showPanelRuntime)
            Layout.fillWidth: true
            columns: root.verticalPanel || row.height >= compact.stackedTextHeight ? 1 : 3
            rowSpacing: 0
            columnSpacing: compact.padding

            QQC2.Label {
                id: chargeLabel
                visible: compact.showSeparateCharge
                Layout.fillWidth: true
                font.bold: true
                horizontalAlignment: Text.AlignLeft
                text: root.showPanelCharge && root.info.ok ? root.percentText : labels.text("UPS")
                color: root.statusColor
                elide: Text.ElideRight
            }

            QQC2.Label {
                id: powerLabel
                visible: root.showPanelPower
                Layout.fillWidth: true
                text: root.info.ok ? root.powerText : labels.text("No data")
                opacity: 0.75
                font.pointSize: Math.max(8, Kirigami.Theme.defaultFont.pointSize - 1)
                elide: Text.ElideRight
            }

            QQC2.Label {
                id: runtimeLabel
                visible: root.showPanelRuntime
                Layout.fillWidth: true
                text: root.runtimeTextValue
                opacity: 0.75
                font.pointSize: Math.max(8, Kirigami.Theme.defaultFont.pointSize - 1)
                elide: Text.ElideRight
            }
        }

        Item {
            visible: compact.dynamicReadout && (!root.showPanelIcon || root.panelStateUnavailable)
            implicitHeight: carouselLabel.implicitHeight
            Layout.preferredWidth: Kirigami.Units.gridUnit * 4
            Layout.fillWidth: root.verticalPanel
            clip: true

            QQC2.Label {
                id: carouselLabel

                anchors.fill: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: compact.dynamicText
                textFormat: Text.PlainText
                elide: Text.ElideRight
                opacity: compact.readoutOpacity
                transform: Translate {
                    x: compact.horizontalSlide * carouselLabel.width
                    y: compact.verticalSlide * carouselLabel.height
                }
            }
        }
    }
}
