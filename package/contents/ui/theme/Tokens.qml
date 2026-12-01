pragma Singleton

import QtQuick
import org.kde.kirigami as Kirigami

// Single source of truth for sizes, colors and motion (same idea as Control Panel Tahoe).
// Components must never hardcode a size/color/duration — add a token here instead.
QtObject {
    id: tk

    // ── Inputs (bound from main.qml) ──────────────────────────────────────
    property bool animationsEnabled: true
    property int sidebarWidth: 360

    readonly property color textColor: Kirigami.Theme.textColor
    readonly property color backgroundColor: Kirigami.Theme.backgroundColor
    // Fills (check circles, selected chips, calendar day): Reminders blue, white on top.
    readonly property color accentColor: "#0a84ff"

    // ── Helpers ───────────────────────────────────────────────────────────
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }
    function luminance(c) { return 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b }
    // A color used for *small text or icons* on the sidebar background. Saturated
    // list colors are too dark on a dark sheet, so they are tinted toward white.
    // Every icon is a bundled SVG from contents/icons, never the icon theme, so the
    // widget looks the same everywhere. The "tds-" prefix matters: Kirigami looks a
    // file name up in the icon theme first, so a plain "search.svg" gets the theme icon.
    // Use with isMask: true to tint it.
    function icon(name) { return Qt.resolvedUrl("../../icons/tds-" + name + ".svg") }
    function readable(c) { return dark ? Qt.tint(c, Qt.rgba(1, 1, 1, 0.35)) : Qt.darker(c, 1.15) }

    readonly property bool dark: luminance(backgroundColor) < 0.5

    // ── Size ──────────────────────────────────────────────────────────────
    readonly property int edgeGap: 8              // gap between the sidebar and the screen edges
    readonly property int padding: 16
    readonly property int radiusSidebar: 22
    readonly property int radiusRow: 10
    readonly property int rowHeight: 40
    readonly property int checkSize: 20
    readonly property int spacing: 8
    readonly property int spacingSmall: 4
    readonly property int radiusTile: 14
    readonly property int smartTileHeight: 76
    readonly property int listIconSize: 28
    readonly property int iconButton: 28
    readonly property int iconSize: 16
    readonly property int headerBarHeight: 32

    // ── Typography ────────────────────────────────────────────────────────
    readonly property int titleSize: 13
    readonly property int subtitleSize: 11
    readonly property int headerSize: 24
    readonly property int sectionSize: 15
    readonly property int countSize: 22

    // ── Color ─────────────────────────────────────────────────────────────
    // Text actions ("‹ Lists", "New Reminder", "Done", info buttons).
    readonly property color actionColor: readable(accentColor)
    readonly property color textSecondary: alpha(textColor, dark ? 0.6 : 0.55)
    readonly property color sidebarBg: Qt.rgba(backgroundColor.r, backgroundColor.g, backgroundColor.b, 1)
    readonly property color sidebarBorder: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color rowBgHover: dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)
    readonly property color separator: alpha(textColor, 0.10)
    readonly property color tileBg: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.04)
    readonly property color tileBgHover: dark ? Qt.rgba(1, 1, 1, 0.11) : Qt.rgba(0, 0, 0, 0.07)
    readonly property color fieldBg: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.05)
    readonly property color danger: "#ff453a"
    readonly property color overdue: "#ff453a"
    readonly property color badgeBg: "#ff453a"

    // Smart list colors (macOS Reminders).
    readonly property color todayColor: "#0a84ff"
    readonly property color scheduledColor: "#ff453a"
    readonly property color allColor: "#8e8e93"
    readonly property color completedColor: "#8e8e93"

    // ── Motion ────────────────────────────────────────────────────────────
    // Open: decelerate into place (OutQuint). Close: accelerate out (InCubic), a bit faster.
    readonly property bool motion: animationsEnabled && Kirigami.Units.longDuration > 0
    readonly property int fast: motion ? 120 : 0
    readonly property int slideIn: motion ? 380 : 0
    readonly property int slideOut: motion ? 240 : 0
    readonly property int normal: motion ? 220 : 0
    readonly property int page: motion ? 320 : 0
    readonly property int completeDelay: motion ? 650 : 0   // checked rows linger before they leave the list
}
