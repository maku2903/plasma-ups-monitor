import QtQuick
import QtTest
import "../package/contents/ui" as UI

Item {
    function i18n(message) { return "KDE: " + message }
    function i18nc(context, message, value) { return "KDE: " + message.replace("%1", value) }

    UI.WidgetLanguage {
        id: language
    }

    TestCase {
        name: "WidgetLanguage"

        function test_supportedChoices() {
            const names = {
                en: "Battery icon", de: "Batteriesymbol", fr: "Icône de batterie", pl: "Ikona baterii",
                it: "Icona della batteria", es: "Icono de batería", ja: "バッテリーアイコン", zh_CN: "电池图标"
            }
            for (const [locale, expected] of Object.entries(names)) {
                language.selection = locale
                compare(language.text("Battery icon"), expected)
                compare(language.text("Unlisted source text"), "Unlisted source text")
            }
        }

        function test_defaultAndArguments() {
            language.selection = "system"
            compare(language.text("Language"), "KDE: Language")
            compare(language.contextual("@info:tooltip", "Power: %1", "128 W"), "KDE: Power: 128 W")
            language.selection = "pl"
            compare(language.contextual("@item:intext runtime", "%1 h %2 min", 2, 9), "2 godz. 9 min")
            language.selection = "it"
            compare(language.text("Language"), "Lingua")
            compare(language.kdeText("Follow KDE language"), "KDE: Follow KDE language")
            language.selection = "unsupported"
            compare(language.contextual("@info:tooltip", "Power: %1", "128 W"), "Power: 128 W")
        }
    }
}
