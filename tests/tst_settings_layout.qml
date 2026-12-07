import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import "../package/contents/ui" as UI

Rectangle {
    id: preview

    width: 690
    height: 610
    color: Kirigami.Theme.backgroundColor

    function i18n(message) { return message }

    Loader {
        id: settings
        width: preview.width
        height: preview.height
    }

    TestCase {
        name: "SettingsLayout"
        when: windowShown

        function test_page_data() {
            return [
                {tag: "general", name: "General", cards: 3},
                {tag: "tooltip", name: "Tooltip", cards: 2},
                {tag: "carousel", name: "Carousel", cards: 2},
                {tag: "battery", name: "Battery icon", file: "BatteryIcon", cards: 7}
            ]
        }

        function descendants(item, type) {
            const matches = item instanceof type ? [item] : []
            for (const child of item.children || [])
                matches.push(...descendants(child, type))
            return matches
        }

        function test_page(row) {
            preview.width = 690
            settings.source = "../package/contents/ui/config" + (row.file || row.name) + ".qml"
            compare(settings.status, Loader.Ready)
            const page = settings.item
            if (row.tag === "battery")
                page.cfg_stateBehaviorEnabled = true
            wait(40)

            compare(page.title, row.name)
            const heading = descendants(page, Kirigami.Heading)[0]
            compare(heading.text, row.name)
            const cards = descendants(page, UI.SettingsSection).filter(card => card.visible)
            compare(cards.length, row.cards)
            verify(cards[0].y > heading.height)
            const headingPosition = heading.mapToItem(page, 0, 0)
            verify(headingPosition.x >= page.gutter)
            verify(headingPosition.y >= page.gutter)
            for (const card of cards) {
                verify(card.leftPadding > 0)
                verify(card.height > card.padding * 2)
                verify(card.background.border.width > 0)
            }

            const grids = descendants(page, UI.SettingsGrid).filter(grid => grid.visible)
            verify(grids.length > 0)
            for (const grid of grids)
                compare(grid.columns, 2)
            preview.width = 350
            wait(40)
            for (const grid of grids)
                compare(grid.columns, 1)
            for (const card of cards)
                verify(card.width <= page.availableWidth)
        }
    }
}
