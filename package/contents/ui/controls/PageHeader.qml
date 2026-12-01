import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../theme"

// Top bar of a page: an optional "‹ Back" link on the left and action buttons
// (children) on the right.
RowLayout {
    id: header

    property string backText
    default property alias actions: actionRow.data
    signal backClicked()

    Layout.fillWidth: true
    Layout.preferredHeight: Tokens.headerBarHeight
    spacing: Tokens.spacingSmall

    MouseArea {
        visible: header.backText.length > 0
        Layout.preferredHeight: Tokens.headerBarHeight
        Layout.preferredWidth: backRow.implicitWidth + Tokens.spacing
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: header.backClicked()
        Accessible.role: Accessible.Button
        Accessible.name: header.backText

        Row {
            id: backRow
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            opacity: parent.pressed ? 0.6 : 1
            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: Tokens.iconSize + 2
                height: width
                source: Tokens.icon("chevron-left")
                isMask: true
                color: Tokens.actionColor
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: header.backText
                color: Tokens.actionColor
                font.pixelSize: Tokens.titleSize + 1
            }
        }
    }

    Item { Layout.fillWidth: true }

    Row {
        id: actionRow
        spacing: Tokens.spacingSmall
    }
}
