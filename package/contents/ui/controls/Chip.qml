import QtQuick
import "../theme"

// Pill-shaped choice button (due date presets, list picker, colors).
MouseArea {
    id: chip

    property string text
    property bool selected: false
    property color color: Tokens.accentColor
    property bool showDot: false

    implicitWidth: label.implicitWidth + (showDot ? 26 : 20)
    implicitHeight: 28
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: selected

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: chip.selected ? chip.color : (chip.containsMouse ? Tokens.tileBgHover : Tokens.tileBg)
        scale: chip.pressed ? 0.95 : 1
        Behavior on color { ColorAnimation { duration: Tokens.fast } }
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }
    }

    Rectangle {
        visible: chip.showDot
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        width: 8
        height: 8
        radius: 4
        color: chip.selected ? "white" : chip.color
    }

    Text {
        id: label
        anchors.verticalCenter: parent.verticalCenter
        x: chip.showDot ? 22 : 10
        text: chip.text
        color: chip.selected ? "white" : Tokens.textColor
        font.pixelSize: Tokens.subtitleSize + 1
    }
}
