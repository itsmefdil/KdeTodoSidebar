import QtQuick
import "../theme"

// Three-line drag handle. Reports the pointer's y in the coordinates of
// `target` while dragging; the owner decides where the row goes.
MouseArea {
    id: grip

    property Item target: parent
    signal started()
    signal moved(real y)
    signal finished()

    implicitWidth: Tokens.iconButton
    implicitHeight: Tokens.iconButton
    hoverEnabled: true
    preventStealing: true          // the list must not start flicking
    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

    Accessible.role: Accessible.Grip
    Accessible.name: i18n("Drag to reorder")

    onPressed: started()
    onPositionChanged: mouse => { if (pressed) moved(mapToItem(target, mouse.x, mouse.y).y) }
    onReleased: finished()
    onCanceled: finished()

    Column {
        anchors.centerIn: parent
        spacing: 3
        Repeater {
            model: 3
            Rectangle {
                width: 12
                height: 1.5
                radius: 1
                color: grip.containsMouse || grip.pressed ? Tokens.textColor : Tokens.textSecondary
            }
        }
    }
}
