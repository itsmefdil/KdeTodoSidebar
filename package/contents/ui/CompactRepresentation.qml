import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "theme"

// Panel icon: our own to-do glyph plus a "‹" arrow (bundled in contents/icons,
// so it looks the same under every icon theme). The arrow turns into "›" while the
// sidebar is open, so it always points the way the sidebar will move.
MouseArea {
    id: compact

    property bool open: false
    property bool showArrow: true
    property int badge: 0          // due-today count; 0 hides the badge
    signal toggled()

    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property int glyph: Math.max(8, 2 * Math.round(Math.min(width, height) * 0.62 / 2))
    readonly property int arrowGlyph: Math.round(glyph * 0.7)

    Layout.minimumWidth: vertical ? -1 : (showArrow ? height * 1.5 : height)
    Layout.minimumHeight: vertical ? (showArrow ? width * 1.5 : width) : -1

    hoverEnabled: true
    acceptedButtons: Qt.LeftButton
    onClicked: toggled()

    Accessible.role: Accessible.Button
    Accessible.name: open ? i18n("Close the to-do sidebar") : i18n("Open the to-do sidebar")

    Grid {
        anchors.centerIn: parent
        columns: compact.vertical ? 1 : 2
        spacing: 0
        verticalItemAlignment: Grid.AlignVCenter
        horizontalItemAlignment: Grid.AlignHCenter
        scale: compact.pressed ? 0.9 : 1
        Behavior on scale { NumberAnimation { duration: Tokens.fast; easing.type: Easing.OutCubic } }

        Kirigami.Icon {
            width: compact.glyph
            height: width
            source: Qt.resolvedUrl("../icons/todo-sidebar.svg")
            isMask: true
            color: Kirigami.Theme.textColor
            active: compact.containsMouse || compact.open

            Rectangle {
                visible: compact.badge > 0
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: -width * 0.35
                anchors.topMargin: -height * 0.3
                height: Math.max(10, Math.round(compact.glyph * 0.55))
                width: Math.max(height, badgeText.implicitWidth + 4)
                radius: height / 2
                color: Tokens.badgeBg
                Text {
                    id: badgeText
                    anchors.centerIn: parent
                    text: compact.badge > 99 ? "99+" : compact.badge
                    color: "white"
                    font.pixelSize: Math.round(parent.height * 0.72)
                    font.bold: true
                }
            }
        }

        Kirigami.Icon {
            visible: compact.showArrow
            width: compact.arrowGlyph
            height: width
            source: Qt.resolvedUrl("../icons/chevron-left.svg")
            isMask: true
            color: Kirigami.Theme.textColor
            opacity: 0.8
            rotation: compact.open ? 180 : 0
            Behavior on rotation { NumberAnimation { duration: Tokens.slideIn; easing.type: Easing.OutQuint } }
        }
    }
}
