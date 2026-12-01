import QtQuick
import QtQuick.Layouts
import "../theme"

// One task: completion circle, editable title, due date / list line, and an
// info button (on hover) that opens the detail page.
//
// Checking a task does not hide it at once: the row shows as done for
// Tokens.completeDelay first (like Reminders), and a second click in that time
// undoes it.
Item {
    id: row

    required property var task
    property string todayIso
    property bool showList: false

    signal doneChanged(int id, bool done)
    signal openRequested(int id)
    signal titleEdited(int id, string title)

    // Drag to reorder (list pages only). The page moves the row in its model
    // while `lifted`; y values are in the ListView's content coordinates.
    property bool reorderable: false
    property bool lifted: false
    property Item dragTarget: parent
    signal dragStarted()
    signal dragMoved(real y)
    signal dragFinished()

    property bool pendingDone: false
    readonly property bool shownDone: task.done === 1 || pendingDone

    implicitHeight: Math.max(Tokens.rowHeight, textCol.implicitHeight + 14)

    HoverHandler { id: hover }

    z: lifted ? 10 : 0

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusRow
        color: row.lifted ? Tokens.tileBgHover
             : hover.hovered || titleField.activeFocus ? Tokens.rowBgHover : "transparent"
        border.width: row.lifted ? 1 : 0
        border.color: Tokens.sidebarBorder
        scale: row.lifted ? 1.02 : 1
        Behavior on color { ColorAnimation { duration: Tokens.fast } }
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }
    }

    Timer {
        id: completeTimer
        interval: Tokens.completeDelay
        onTriggered: row.doneChanged(row.task.id, true)
    }

    CheckCircle {
        id: check
        anchors.left: parent.left
        anchors.leftMargin: 8
        y: 11
        checked: row.shownDone
        color: row.task.listColor
        onToggled: {
            if (row.task.done === 1) {
                row.doneChanged(row.task.id, false);
            } else if (row.pendingDone) {
                row.pendingDone = false;
                completeTimer.stop();
            } else {
                row.pendingDone = true;
                completeTimer.restart();
            }
        }
    }

    ColumnLayout {
        id: textCol
        anchors.left: check.right
        anchors.leftMargin: 10
        anchors.right: grip.left
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        spacing: 1

        InlineField {
            id: titleField
            Layout.fillWidth: true
            text: row.task.title
            color: row.shownDone ? Tokens.textSecondary : Tokens.textColor
            font.strikeout: row.shownDone
            onCommitted: text => {
                if (text.trim() && text !== row.task.title)
                    row.titleEdited(row.task.id, text.trim());
                else
                    titleField.text = row.task.title;
            }
        }

        Text {
            Layout.fillWidth: true
            visible: row.task.notes.length > 0
            text: row.task.notes.split("\n")[0]
            elide: Text.ElideRight
            color: Tokens.textSecondary
            font.pixelSize: Tokens.subtitleSize
        }

        Row {
            visible: !!row.task.due || row.showList
            spacing: 4
            DueLabel {
                due: row.task.due
                todayIso: row.todayIso
                done: row.shownDone
            }
            Text {
                visible: !!row.task.due && row.showList
                text: "·"
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
            }
            Text {
                visible: row.showList
                text: row.task.listName
                color: Tokens.readable(row.task.listColor)
                font.pixelSize: Tokens.subtitleSize
            }
        }
    }

    DragGrip {
        id: grip
        anchors.right: info.left
        y: 6
        width: row.reorderable ? implicitWidth : 0
        target: row.dragTarget
        opacity: row.reorderable && (hover.hovered || pressed) ? 1 : 0
        enabled: row.reorderable
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
        onStarted: row.dragStarted()
        onMoved: y => row.dragMoved(y)
        onFinished: row.dragFinished()
    }

    IconButton {
        id: info
        anchors.right: parent.right
        anchors.rightMargin: 4
        y: 6
        source: "documentinfo-symbolic"
        color: Tokens.actionColor
        toolTip: i18n("Details")
        opacity: hover.hovered || titleField.activeFocus ? 1 : 0
        enabled: opacity > 0
        Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
        onClicked: row.openRequested(row.task.id)
    }
}
