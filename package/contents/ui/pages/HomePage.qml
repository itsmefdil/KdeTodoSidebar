import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../theme"
import "../controls"
import "../backends"

// Start page, like the Reminders sidebar: search, the four smart lists and
// the user's lists. Typing in the search field swaps the tiles for results.
Item {
    id: page

    property var store
    signal openView(var view, string title, color color)
    signal openTask(int id)
    signal editList(int id)          // -1 = create a new list

    readonly property var counts: (store.revision, store.todayIso, store.counts())
    readonly property var lists: (store.revision, store.lists())
    readonly property int listRowHeight: 44

    // "My Lists" shows `listModel`, which follows `lists` row by row and can be
    // reordered by dragging; syncing pauses during a drag.
    property bool dragging: false
    onListsChanged: if (!dragging) listModel.sync(lists)
    Component.onCompleted: listModel.sync(lists)
    RowModel { id: listModel }

    function dragListTo(from, y) {
        const to = Math.max(0, Math.min(Math.floor(y / listRowHeight), listModel.count - 1));
        if (to !== from)
            listModel.move(from, to, 1);
    }
    readonly property bool searching: search.text.trim().length > 0
    readonly property var results: searching ? (store.revision, store.tasks({ kind: "search", text: search.text.trim() }, true)) : []

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        spacing: Tokens.spacing + 4

        // Search field
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            radius: 10
            color: Tokens.fieldBg

            Kirigami.Icon {
                id: searchIcon
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: Tokens.iconSize
                height: width
                source: Tokens.icon("search")
                isMask: true
                color: Tokens.textSecondary
            }
            InlineField {
                id: search
                anchors.left: searchIcon.right
                anchors.leftMargin: 8
                anchors.right: clearSearch.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                placeholder: i18n("Search")
                Keys.onEscapePressed: event => {
                    if (text.length > 0) {
                        text = "";
                    } else {
                        event.accepted = false;
                    }
                }
            }
            IconButton {
                id: clearSearch
                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                visible: search.text.length > 0
                source: Tokens.icon("clear")
                toolTip: i18n("Clear search")
                onClicked: search.text = ""
            }
        }

        // Search results
        ListView {
            visible: page.searching
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 2
            model: page.results
            delegate: TaskRow {
                required property var modelData
                width: ListView.view.width
                task: modelData
                todayIso: page.store.todayIso
                showList: true
                onDoneChanged: (id, done) => page.store.setDone(id, done)
                onTitleEdited: (id, title) => page.store.updateTask(id, { title: title })
                onOpenRequested: id => page.openTask(id)
            }
            Text {
                anchors.centerIn: parent
                visible: page.results.length === 0
                text: i18n("No results")
                color: Tokens.textSecondary
                font.pixelSize: Tokens.titleSize
            }
        }

        // Smart lists + my lists
        Flickable {
            visible: !page.searching
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentHeight: body.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            interactive: !page.dragging

            ColumnLayout {
                id: body
                width: parent.width
                spacing: Tokens.spacing

                GridLayout {
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Tokens.spacing
                    columnSpacing: Tokens.spacing

                    SmartTile {
                        Layout.fillWidth: true
                        title: i18n("Today")
                        icon: Tokens.icon("calendar-today")
                        color: Tokens.todayColor
                        count: page.counts.today
                        onClicked: page.openView({ kind: "today" }, title, color)
                    }
                    SmartTile {
                        Layout.fillWidth: true
                        title: i18n("Scheduled")
                        icon: Tokens.icon("calendar")
                        color: Tokens.scheduledColor
                        count: page.counts.scheduled
                        onClicked: page.openView({ kind: "scheduled" }, title, color)
                    }
                    SmartTile {
                        Layout.fillWidth: true
                        title: i18n("All")
                        icon: Tokens.icon("tray")
                        color: Tokens.allColor
                        count: page.counts.all
                        onClicked: page.openView({ kind: "all" }, title, color)
                    }
                    SmartTile {
                        Layout.fillWidth: true
                        title: i18n("Completed")
                        icon: Tokens.icon("check")
                        color: Tokens.completedColor
                        count: page.counts.completed
                        onClicked: page.openView({ kind: "completed" }, title, color)
                    }
                }

                Text {
                    Layout.topMargin: Tokens.spacing
                    Layout.leftMargin: 4
                    text: i18n("My Lists")
                    color: Tokens.textColor
                    font.pixelSize: Tokens.sectionSize
                    font.weight: Font.Bold
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: listColumn.implicitHeight
                    radius: Tokens.radiusTile
                    color: Tokens.tileBg

                    Column {
                        id: listColumn
                        width: parent.width

                        move: Transition {
                            NumberAnimation { property: "y"; duration: Tokens.normal; easing.type: Easing.OutCubic }
                        }

                        Repeater {
                            model: listModel
                            delegate: MouseArea {
                                id: listRow
                                required property var model
                                required property int index
                                readonly property var modelData: model
                                property bool lifted: false
                                z: lifted ? 10 : 0
                                width: listColumn.width
                                height: page.listRowHeight
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.openView({ kind: "list", listId: modelData.id }, modelData.name, modelData.color)

                                Rectangle {
                                    anchors.fill: parent
                                    radius: Tokens.radiusTile
                                    color: listRow.lifted ? Tokens.tileBgHover
                                         : listRow.containsMouse ? Tokens.rowBgHover : "transparent"
                                    border.width: listRow.lifted ? 1 : 0
                                    border.color: Tokens.sidebarBorder
                                    scale: listRow.lifted ? 1.02 : 1
                                    Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }
                                }
                                Rectangle {
                                    id: dot
                                    x: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Tokens.listIconSize
                                    height: width
                                    radius: width / 2
                                    color: listRow.modelData.color
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        width: Tokens.iconSize
                                        height: width
                                        source: Tokens.icon("list")
                                        isMask: true
                                        color: "white"
                                    }
                                }
                                Text {
                                    anchors.left: dot.right
                                    anchors.leftMargin: 10
                                    anchors.right: listGrip.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: listRow.modelData.name
                                    elide: Text.ElideRight
                                    color: Tokens.textColor
                                    font.pixelSize: Tokens.titleSize
                                }
                                DragGrip {
                                    id: listGrip
                                    anchors.right: edit.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: listModel.count > 1
                                    target: listColumn
                                    opacity: listRow.containsMouse || pressed ? 1 : 0
                                    Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
                                    onStarted: { page.dragging = true; listRow.lifted = true; }
                                    onMoved: y => page.dragListTo(listRow.index, y)
                                    onFinished: {
                                        listRow.lifted = false;
                                        page.dragging = false;
                                        page.store.reorderLists(listModel.keys());
                                    }
                                }
                                IconButton {
                                    id: edit
                                    anchors.right: countText.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    source: Tokens.icon("edit")
                                    toolTip: i18n("Edit list")
                                    opacity: listRow.containsMouse ? 1 : 0
                                    enabled: opacity > 0
                                    Behavior on opacity { NumberAnimation { duration: Tokens.fast } }
                                    onClicked: page.editList(listRow.modelData.id)
                                }
                                Text {
                                    id: countText
                                    anchors.right: chevron.left
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: listRow.modelData.openCount
                                    color: Tokens.textSecondary
                                    font.pixelSize: Tokens.titleSize
                                }
                                Kirigami.Icon {
                                    id: chevron
                                    anchors.right: parent.right
                                    anchors.rightMargin: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: Tokens.iconSize
                                    height: width
                                    source: Tokens.icon("chevron-right")
                                    isMask: true
                                    color: Tokens.textSecondary
                                }
                                Rectangle {
                                    visible: listRow.index > 0
                                    x: dot.x + dot.width + 10
                                    width: parent.width - x
                                    height: 1
                                    color: Tokens.separator
                                }
                            }
                        }
                    }
                }
            }
        }

        TextButton {
            visible: !page.searching
            text: i18n("Add List")
            icon: Tokens.icon("plus")
            onClicked: page.editList(-1)
        }
    }
}
