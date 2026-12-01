import QtQuick
import QtQuick.Layouts
import "../theme"
import "../controls"
import "../backends/Dates.js" as Dates

// Edit one task: title, notes, due date and list. Every change is saved at once.
Item {
    id: page

    property var store
    property int taskId: -1
    signal back()

    readonly property var task: (store.revision, store.task(taskId))
    readonly property var lists: (store.revision, store.lists())
    readonly property string todayIso: store.todayIso

    // Deleted (here or from another widget instance).
    onTaskChanged: if (!task) back()

    function setDue(iso) { store.updateTask(taskId, { due: iso }) }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        spacing: Tokens.spacing

        PageHeader {
            backText: i18n("Back")
            onBackClicked: page.back()
        }

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentHeight: body.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: body
                width: parent.width
                spacing: Tokens.spacing + 4

                // Title + notes
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: fields.implicitHeight + 20
                    radius: Tokens.radiusTile
                    color: Tokens.tileBg

                    ColumnLayout {
                        id: fields
                        x: 12
                        y: 10
                        width: parent.width - 24
                        spacing: 8

                        InlineField {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 26
                            text: page.task ? page.task.title : ""
                            placeholder: i18n("Title")
                            font.pixelSize: Tokens.sectionSize
                            font.weight: Font.DemiBold
                            onCommitted: value => {
                                if (value.trim())
                                    page.store.updateTask(page.taskId, { title: value.trim() });
                                else
                                    text = page.task.title;
                            }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Tokens.separator }
                        TextEdit {
                            id: notes
                            Layout.fillWidth: true
                            Layout.minimumHeight: 48
                            text: page.task ? page.task.notes : ""
                            wrapMode: TextEdit.Wrap
                            color: Tokens.textColor
                            selectionColor: Tokens.accentColor
                            selectedTextColor: "white"
                            selectByMouse: true
                            font.pixelSize: Tokens.titleSize
                            onActiveFocusChanged: {
                                if (!activeFocus && page.task && text !== page.task.notes)
                                    page.store.updateTask(page.taskId, { notes: text });
                            }
                            Keys.onEscapePressed: event => { notes.focus = false; event.accepted = true; }

                            Text {
                                visible: notes.text.length === 0 && !notes.activeFocus
                                text: i18n("Notes")
                                color: Tokens.textSecondary
                                font: notes.font
                            }
                        }
                    }
                }

                // Due date
                Text {
                    Layout.leftMargin: 4
                    text: i18n("Date")
                    color: Tokens.textColor
                    font.pixelSize: Tokens.sectionSize
                    font.weight: Font.Bold
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    readonly property var due: page.task ? page.task.due : null
                    Chip { text: i18n("None"); selected: !parent.due; onClicked: page.setDue(null) }
                    Chip {
                        text: i18n("Today")
                        selected: parent.due === page.todayIso
                        onClicked: page.setDue(page.todayIso)
                    }
                    Chip {
                        text: i18n("Tomorrow")
                        selected: parent.due === Dates.addDays(page.todayIso, 1)
                        onClicked: page.setDue(Dates.addDays(page.todayIso, 1))
                    }
                    Chip {
                        text: i18n("Next Week")
                        selected: parent.due === Dates.addDays(page.todayIso, 7)
                        onClicked: page.setDue(Dates.addDays(page.todayIso, 7))
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: calendar.implicitHeight + 16
                    radius: Tokens.radiusTile
                    color: Tokens.tileBg
                    MiniCalendar {
                        id: calendar
                        x: 8
                        y: 8
                        width: parent.width - 16
                        selected: page.task ? page.task.due : null
                        todayIso: page.todayIso
                        color: page.task ? page.task.listColor : Tokens.accentColor
                        onPicked: iso => page.setDue(iso)
                    }
                }

                // List
                Text {
                    Layout.leftMargin: 4
                    text: i18n("List")
                    color: Tokens.textColor
                    font.pixelSize: Tokens.sectionSize
                    font.weight: Font.Bold
                }
                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    Repeater {
                        model: page.lists
                        Chip {
                            required property var modelData
                            text: modelData.name
                            color: modelData.color
                            showDot: true
                            selected: page.task && page.task.list_id === modelData.id
                            onClicked: page.store.updateTask(page.taskId, { list_id: modelData.id })
                        }
                    }
                }

                TextButton {
                    Layout.topMargin: Tokens.spacing
                    text: i18n("Delete Reminder")
                    icon: "edit-delete-symbolic"
                    color: Tokens.danger
                    onClicked: page.store.deleteTask(page.taskId)
                }
            }
        }
    }
}
