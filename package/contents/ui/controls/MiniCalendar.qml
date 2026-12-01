import QtQuick
import QtQuick.Layouts
import "../theme"
import "../backends/Dates.js" as Dates

// Compact month grid for picking a due date. Weeks start on the locale's first day.
ColumnLayout {
    id: cal

    property var selected: null        // "YYYY-MM-DD" or null
    property string todayIso: Dates.today()
    property color color: Tokens.accentColor
    signal picked(string iso)

    // First day of the month on display.
    property date month: {
        const d = selected ? Dates.parse(selected) : Dates.parse(todayIso);
        return new Date(d.getFullYear(), d.getMonth(), 1);
    }

    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7   // 0 = Sunday
    readonly property var cells: {
        const first = new Date(month.getFullYear(), month.getMonth(), 1);
        const offset = (first.getDay() - firstDay + 7) % 7;
        const out = [];
        for (let i = 0; i < 42; ++i) {
            const d = new Date(first.getFullYear(), first.getMonth(), 1 - offset + i);
            out.push({ iso: Dates.iso(d), day: d.getDate(), inMonth: d.getMonth() === first.getMonth() });
        }
        return out;
    }

    function shift(n) { month = new Date(month.getFullYear(), month.getMonth() + n, 1) }

    spacing: Tokens.spacingSmall

    RowLayout {
        Layout.fillWidth: true
        Text {
            Layout.fillWidth: true
            text: Qt.formatDate(cal.month, "MMMM yyyy")
            color: Tokens.textColor
            font.pixelSize: Tokens.titleSize
            font.weight: Font.DemiBold
        }
        IconButton { source: Tokens.icon("chevron-left"); toolTip: i18n("Previous month"); onClicked: cal.shift(-1) }
        IconButton { source: Tokens.icon("chevron-right"); toolTip: i18n("Next month"); onClicked: cal.shift(1) }
    }

    Grid {
        id: grid
        Layout.fillWidth: true
        columns: 7
        readonly property real cellWidth: width / 7

        Repeater {
            model: 7
            Text {
                required property int index
                width: grid.cellWidth
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().dayName((cal.firstDay + index) % 7, Locale.NarrowFormat)
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
            }
        }

        Repeater {
            model: cal.cells
            MouseArea {
                id: cell
                required property var modelData
                readonly property bool isSelected: modelData.iso === cal.selected
                readonly property bool isToday: modelData.iso === cal.todayIso
                width: grid.cellWidth
                height: 30
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: cal.picked(modelData.iso)

                Rectangle {
                    anchors.centerIn: parent
                    width: 26
                    height: 26
                    radius: 13
                    color: cell.isSelected ? cal.color : (cell.containsMouse ? Tokens.tileBgHover : "transparent")
                }
                Text {
                    anchors.centerIn: parent
                    text: cell.modelData.day
                    font.pixelSize: Tokens.subtitleSize + 1
                    font.weight: cell.isToday ? Font.Bold : Font.Normal
                    color: cell.isSelected ? "white"
                         : cell.isToday ? cal.color
                         : cell.modelData.inMonth ? Tokens.textColor : Tokens.alpha(Tokens.textColor, 0.3)
                }
            }
        }
    }
}
