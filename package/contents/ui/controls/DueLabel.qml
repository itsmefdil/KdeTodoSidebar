import QtQuick
import "../theme"
import "../backends/Dates.js" as Dates

// Human due date: "Today", "Tomorrow", "Yesterday", a weekday within the next
// week, otherwise a short date. Red when overdue.
Text {
    id: label

    property var due: null          // "YYYY-MM-DD" or null
    property string todayIso
    property bool done: false

    function describe(due, todayIso) {
        if (!due)
            return "";
        const days = Dates.daysBetween(todayIso, due);
        if (days === 0) return i18n("Today");
        if (days === 1) return i18n("Tomorrow");
        if (days === -1) return i18n("Yesterday");
        const date = Dates.parse(due);
        if (days > 1 && days < 7)
            return Qt.locale().dayName(date.getDay(), Locale.LongFormat);
        const sameYear = due.slice(0, 4) === todayIso.slice(0, 4);
        return Qt.formatDate(date, sameYear ? "d MMM" : "d MMM yyyy");
    }

    visible: !!due
    text: describe(due, todayIso)
    color: !done && Dates.isOverdue(due, todayIso) ? Tokens.readable(Tokens.overdue) : Tokens.textSecondary
    font.pixelSize: Tokens.subtitleSize
}
