import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// Reminders-style completion circle: an outlined ring that fills with the list
// color and pops a checkmark when checked.
MouseArea {
    id: check

    property bool checked: false
    property color color: Tokens.accentColor
    signal toggled()

    implicitWidth: Tokens.checkSize
    implicitHeight: Tokens.checkSize
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: toggled()

    Accessible.role: Accessible.CheckBox
    Accessible.checked: checked

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: check.checked ? check.color : "transparent"
        border.width: check.checked ? 0 : 1.5
        border.color: check.containsMouse ? check.color : Tokens.textSecondary
        scale: check.pressed ? 0.85 : 1
        Behavior on color { ColorAnimation { duration: Tokens.fast } }
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }

        Kirigami.Icon {
            anchors.centerIn: parent
            width: parent.width * 0.7
            height: width
            source: Tokens.icon("check")
            isMask: true
            color: "white"
            scale: check.checked ? 1 : 0
            Behavior on scale { NumberAnimation { duration: Tokens.normal; easing.type: Easing.OutBack } }
        }
    }
}
