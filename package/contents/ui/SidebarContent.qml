pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC2
import "theme"
import "pages"

// The sidebar panel: a rounded sheet with a page stack
// (Home → task list → task details / list editor).
Rectangle {
    id: panel

    property var store
    signal closeRequested()

    radius: Tokens.radiusSidebar
    color: Tokens.sidebarBg
    border.width: 1
    border.color: Tokens.sidebarBorder
    clip: true

    function openView(view, title, color) {
        stack.push(listPage, { view: view, title: title, color: color });
    }
    function openTaskDetails(id) { stack.push(detailPage, { taskId: id }) }
    function editList(id) { stack.push(listEditPage, { listId: id }) }

    QQC2.StackView {
        id: stack
        anchors.fill: parent
        anchors.margins: 1
        clip: true
        initialItem: homePage

        // Pages move sideways like in Tahoe's detail pages: the new page slides in
        // from the right while the old one drifts left and fades.
        pushEnter: Transition {
            NumberAnimation { property: "x"; from: stack.width; to: 0; duration: Tokens.page; easing.type: Easing.OutQuint }
        }
        pushExit: Transition {
            NumberAnimation { property: "x"; from: 0; to: -stack.width * 0.3; duration: Tokens.page; easing.type: Easing.OutQuint }
            NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Tokens.page; easing.type: Easing.OutCubic }
        }
        popEnter: Transition {
            NumberAnimation { property: "x"; from: -stack.width * 0.3; to: 0; duration: Tokens.page; easing.type: Easing.OutQuint }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Tokens.page; easing.type: Easing.OutCubic }
        }
        popExit: Transition {
            NumberAnimation { property: "x"; from: 0; to: stack.width; duration: Tokens.page; easing.type: Easing.OutQuint }
        }
    }

    Component {
        id: homePage
        HomePage {
            store: panel.store
            onOpenView: (view, title, color) => panel.openView(view, title, color)
            onOpenTask: id => panel.openTaskDetails(id)
            onEditList: id => panel.editList(id)
        }
    }

    Component {
        id: listPage
        TaskListPage {
            store: panel.store
            onBack: stack.pop()
            onOpenTask: id => panel.openTaskDetails(id)
            onEditList: id => panel.editList(id)
        }
    }

    Component {
        id: detailPage
        TaskDetailPage {
            store: panel.store
            onBack: stack.pop()
        }
    }

    Component {
        id: listEditPage
        ListEditPage {
            store: panel.store
            // A deleted list's page is gone too: go all the way home.
            onDone: deleted => deleted ? stack.pop(null) : stack.pop()
        }
    }
}
