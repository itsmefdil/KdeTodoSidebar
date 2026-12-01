import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import "../theme"

// Round, borderless icon button with a hover circle.
MouseArea {
    id: button

    property string source
    property color color: Tokens.textSecondary
    property string toolTip
    property int iconSize: Tokens.iconSize

    implicitWidth: Tokens.iconButton
    implicitHeight: Tokens.iconButton
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Accessible.role: Accessible.Button
    Accessible.name: toolTip

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: button.containsMouse ? Tokens.tileBgHover : "transparent"
        Behavior on color { ColorAnimation { duration: Tokens.fast } }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: button.iconSize
        height: width
        source: button.source
        isMask: true
        color: button.color
        scale: button.pressed ? 0.88 : 1
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }
    }

    QQC2.ToolTip.visible: containsMouse && toolTip.length > 0
    QQC2.ToolTip.text: toolTip
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
}
