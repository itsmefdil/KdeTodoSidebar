import QtQuick
import QtQuick.Layouts
import "../theme"
import "../controls"
import "../backends"

// The tasks of one view (a smart list or a user list), with an inline
// "New Reminder" row at the bottom.
Item {
    id: page

    property var store
    property var view                       // see TaskStore.qml
    property string title
    property color color: Tokens.accentColor
    property bool showCompleted: false

    signal back()
    signal openTask(int id)
    signal editList(int id)

    readonly property bool isList: view.kind === "list"
    readonly property bool isCompletedView: view.kind === "completed"
    readonly property var listInfo: isList ? (store.revision, store.list(view.listId)) : null
    readonly property var rows: (store.revision, store.todayIso,
                                 store.tasks(view, showCompleted || isCompletedView))
    readonly property int openCount: rows.filter(t => t.done === 0).length
    readonly property int doneCount: rows.length - openCount

    // The list was deleted while this page was open.
    onListInfoChanged: if (isList && !listInfo) back()

    // The view shows `rowModel`, which follows `rows` row by row (see RowModel.qml).
    // While a row is being dragged the model order is the user's, so syncing waits.
    property bool dragging: false
    onRowsChanged: if (!dragging) rowModel.sync(rows)
    Component.onCompleted: rowModel.sync(rows)
    RowModel { id: rowModel }

    // Move the dragged row to the slot under the pointer. Only open tasks can be
    // reordered, and only among themselves (completed ones stay at the bottom).
    function dragTo(from, y) {
        let to = listView.indexAt(listView.width / 2, y);
        if (to < 0)
            to = y < 0 ? 0 : openCount - 1;
        to = Math.max(0, Math.min(to, openCount - 1));
        if (to !== from)
            rowModel.move(from, to, 1);
    }

    function saveOrder() {
        const ids = [];
        for (let i = 0; i < rowModel.count; ++i) {
            if (rowModel.get(i).done === 0)
                ids.push(rowModel.get(i).id);
        }
        store.reorderTasks(ids);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        spacing: Tokens.spacing

        PageHeader {
            backText: i18n("Lists")
            onBackClicked: page.back()

            IconButton {
                visible: !page.isCompletedView
                source: page.showCompleted ? "view-hidden-symbolic" : "view-visible-symbolic"
                toolTip: page.showCompleted ? i18n("Hide completed") : i18n("Show completed")
                onClicked: page.showCompleted = !page.showCompleted
            }
            IconButton {
                visible: page.isList
                source: "document-edit-symbolic"
                toolTip: i18n("Edit list")
                onClicked: page.editList(page.view.listId)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Text {
                Layout.fillWidth: true
                text: page.listInfo ? page.listInfo.name : page.title
                elide: Text.ElideRight
                color: page.listInfo ? page.listInfo.color : page.color
                font.pixelSize: Tokens.headerSize
                font.weight: Font.Bold
            }
            Text {
                text: page.isCompletedView ? page.rows.length : page.openCount
                color: page.listInfo ? page.listInfo.color : page.color
                font.pixelSize: Tokens.headerSize
                font.weight: Font.Bold
            }
        }

        RowLayout {
            visible: page.doneCount > 0
            Layout.fillWidth: true
            Layout.leftMargin: 4
            Text {
                Layout.fillWidth: true
                text: i18np("%1 Completed", "%1 Completed", page.doneCount)
                color: Tokens.textSecondary
                font.pixelSize: Tokens.subtitleSize
            }
            TextButton {
                implicitHeight: 20
                text: i18n("Clear")
                onClicked: page.isList ? page.store.clearCompleted(page.view.listId) : page.store.clearCompleted()
            }
        }

        Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Tokens.separator }

        ListView {
            id: listView
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            boundsBehavior: Flickable.StopAtBounds
            interactive: !page.dragging
            model: rowModel

            // New rows fade in, removed rows fade out, the rest glide into place.
            add: Transition {
                NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.normal; easing.type: Easing.OutCubic }
            }
            remove: Transition {
                NumberAnimation { property: "opacity"; to: 0; duration: Tokens.normal; easing.type: Easing.OutCubic }
            }
            move: Transition {
                NumberAnimation { property: "y"; duration: Tokens.normal; easing.type: Easing.OutCubic }
            }
            displaced: Transition {
                NumberAnimation { property: "y"; duration: Tokens.normal; easing.type: Easing.OutCubic }
                NumberAnimation { property: "opacity"; to: 1; duration: Tokens.normal }
            }

            delegate: TaskRow {
                id: taskRow
                required property var model
                required property int index
                width: ListView.view.width
                task: model
                todayIso: page.store.todayIso
                showList: !page.isList
                reorderable: page.isList && model.done === 0
                dragTarget: ListView.view.contentItem
                onDoneChanged: (id, done) => page.store.setDone(id, done)
                onTitleEdited: (id, title) => page.store.updateTask(id, { title: title })
                onOpenRequested: id => page.openTask(id)
                onDragStarted: { page.dragging = true; taskRow.lifted = true; }
                onDragMoved: y => page.dragTo(taskRow.index, y)
                onDragFinished: {
                    taskRow.lifted = false;
                    page.dragging = false;
                    page.saveOrder();
                }
            }

            footer: Item {
                function focusField() { newTask.forceActiveFocus() }
                visible: !page.isCompletedView
                width: ListView.view.width
                height: page.isCompletedView ? 0 : Tokens.rowHeight

                Rectangle {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: Tokens.checkSize
                    height: width
                    radius: width / 2
                    color: "transparent"
                    border.width: 1.5
                    border.color: Tokens.alpha(Tokens.textSecondary, 0.5)
                }
                InlineField {
                    id: newTask
                    x: 8 + Tokens.checkSize + 10
                    width: parent.width - x - 8
                    height: parent.height
                    placeholder: i18n("New Reminder")
                    onCommitted: text => {
                        if (text.trim()) {
                            page.store.addTaskToView(page.view, text);
                            newTask.text = "";
                            newTask.forceActiveFocus();   // keep typing the next one
                            listView.positionViewAtEnd();
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: page.rows.length === 0 && page.isCompletedView
                text: i18n("No completed reminders")
                color: Tokens.textSecondary
                font.pixelSize: Tokens.titleSize
            }
        }

        TextButton {
            visible: !page.isCompletedView
            text: i18n("New Reminder")
            icon: "list-add-symbolic"
            color: page.listInfo ? page.listInfo.color : page.color
            onClicked: listView.footerItem.focusField()
        }
    }
}
