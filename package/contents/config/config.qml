import QtQuick
import org.kde.plasma.configuration
import "../ui" as UI

ConfigModel {
    property QtObject labels: UI.WidgetLanguage {}

    ConfigCategory {
        name: labels.text("General")
        icon: "configure"
        source: "../ui/configGeneral.qml"
    }

    ConfigCategory {
        name: labels.text("Tooltip")
        icon: "dialog-information"
        source: "../ui/configTooltip.qml"
    }

    ConfigCategory {
        name: labels.text("Carousel")
        icon: "media-playlist-repeat"
        source: "../ui/configCarousel.qml"
    }

    ConfigCategory {
        name: labels.text("Battery icon")
        icon: "battery-100"
        source: "../ui/configBatteryIcon.qml"
    }
}
