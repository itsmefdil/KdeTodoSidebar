import QtQuick
import org.kde.kirigami as Kirigami
import "../theme"

// One of the Today / Scheduled / All / Completed tiles on the home page.
MouseArea {
    id: tile

    property string title
    property string icon
    property color color
    property int count: 0
    property bool showCount: true

    implicitHeight: Tokens.smartTileHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Accessible.role: Accessible.Button
    Accessible.name: title

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radiusTile
        color: tile.containsMouse ? Tokens.tileBgHover : Tokens.tileBg
        scale: tile.pressed ? 0.97 : 1
        Behavior on color { ColorAnimation { duration: Tokens.fast } }
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }

        Rectangle {
            x: 10
            y: 10
            width: Tokens.listIconSize
            height: width
            radius: width / 2
            color: tile.color
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Tokens.iconSize
                height: width
                source: tile.icon
                isMask: true
                color: "white"
            }
        }

        Text {
            visible: tile.showCount
            anchors.right: parent.right
            anchors.rightMargin: 12
            y: 6
            text: tile.count
            color: Tokens.textColor
            font.pixelSize: Tokens.countSize
            font.weight: Font.Bold
        }

        Text {
            x: 12
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 9
            text: tile.title
            color: Tokens.textSecondary
            font.pixelSize: Tokens.titleSize
            font.weight: Font.DemiBold
        }
    }
}
