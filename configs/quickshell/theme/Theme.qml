pragma Singleton
import QtQuick

QtObject {
    // Pure monochrome
    readonly property color black: "#000000"
    readonly property color white: "#ffffff"
    readonly property color transparentBlack: "#CC000000"

    // Panel backgrounds
    readonly property color bg: black
    readonly property color bgAlt: black
    readonly property color bgTranslucent: transparentBlack
    readonly property color border: white

    // Text
    readonly property color textPrimary: white
    readonly property color textSecondary: white
    readonly property color textMuted: white

    // RAM ring / legend colors
    readonly property color ramApp: white
    readonly property color ramCached: white
    readonly property color ramOther: white
    readonly property color ramSwap: white

    // Layout
    readonly property int radiusPanel: 18
    readonly property int radiusCard: 12
    readonly property string fontFamily: "JetBrainsMono Nerd Font"

    // Panel dimensions
    readonly property int dashboardWidth: 300
    readonly property int dashboardHeight: 660
    readonly property int quickActionsWidth: 250
    readonly property int quickActionsHeight: 445
    readonly property int calendarWidth: 250
    readonly property int calendarHeight: 208
}
