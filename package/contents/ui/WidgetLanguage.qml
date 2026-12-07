import QtQuick
import "TranslationCatalogs.js" as Catalogs

QtObject {
    property string selection: typeof plasmoid !== "undefined" && plasmoid
        ? (plasmoid.configuration.uiLanguage || "system") : "system"

    function text(message) {
        return selection === "system" ? kdeText(message) : Catalogs.translated(selection, message)
    }

    function kdeText(message) {
        return typeof i18n === "function" ? i18n(message) : message
    }

    function contextual(context, message, first, second) {
        if (selection === "system" && typeof i18nc === "function") {
            if (second !== undefined)
                return i18nc(context, message, first, second)
            if (first !== undefined)
                return i18nc(context, message, first)
            return i18nc(context, message)
        }

        const values = [first, second]
        return Catalogs.translated(selection, message).replace(/%([12])/g, (placeholder, index) =>
            values[index - 1] === undefined ? placeholder : String(values[index - 1]))
    }
}
