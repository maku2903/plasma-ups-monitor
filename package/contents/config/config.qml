import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "configure"
        source: "../ui/configGeneral.qml"
    }

    ConfigCategory {
        name: i18n("Tooltip")
        icon: "dialog-information"
        source: "../ui/configTooltip.qml"
    }

    ConfigCategory {
        name: i18n("Carousel")
        icon: "media-playlist-repeat"
        source: "../ui/configCarousel.qml"
    }

    ConfigCategory {
        name: i18n("Battery icon")
        icon: "battery-100"
        source: "../ui/configBatteryIcon.qml"
    }
}
