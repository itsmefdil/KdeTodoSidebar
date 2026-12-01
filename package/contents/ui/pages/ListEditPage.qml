import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../theme"
import "../controls"

// Create a list (listId = -1) or rename / recolor / delete one.
Item {
    id: page

    property var store
    property int listId: -1
    signal done(bool deleted)

    readonly property bool isNew: listId < 0
    readonly property var existing: isNew ? null : store.list(listId)
    property string chosenColor: existing ? existing.color : store.colors[0]
    readonly property bool canDelete: !isNew && (store.revision, store.lists().length > 1)

    function save() {
        const name = nameField.text.trim();
        if (!name)
            return;
        if (isNew)
            store.addList(name, chosenColor);
        else
            store.updateList(listId, name, chosenColor);
        done(false);
    }

    Component.onCompleted: nameField.forceActiveFocus()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Tokens.padding
        spacing: Tokens.spacing + 4

        PageHeader {
            backText: i18n("Cancel")
            onBackClicked: page.done(false)
            TextButton {
                text: i18n("Done")
                bold: true
                enabled: nameField.text.trim().length > 0
                opacity: enabled ? 1 : 0.4
                onClicked: page.save()
            }
        }

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Tokens.spacing
            Layout.preferredWidth: 64
            Layout.preferredHeight: 64
            radius: 32
            color: page.chosenColor
            Behavior on color { ColorAnimation { duration: Tokens.normal } }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 30
                height: 30
                source: "view-list-symbolic"
                isMask: true
                color: "white"
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            radius: 10
            color: Tokens.fieldBg
            InlineField {
                id: nameField
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                horizontalAlignment: TextInput.AlignHCenter
                text: page.existing ? page.existing.name : ""
                placeholder: i18n("List Name")
                color: page.chosenColor
                font.pixelSize: Tokens.sectionSize
                font.weight: Font.Bold
                onCommitted: page.save()
            }
        }

        Flow {
            Layout.fillWidth: true
            Layout.leftMargin: 4
            spacing: 10
            Repeater {
                model: page.store.colors
                MouseArea {
                    id: swatch
                    required property string modelData
                    width: 30
                    height: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: page.chosenColor = modelData
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: "transparent"
                        border.width: 2
                        border.color: Tokens.alpha(Tokens.textColor, 0.5)
                        visible: page.chosenColor === swatch.modelData
                    }
                    Rectangle {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        radius: 11
                        color: swatch.modelData
                        scale: swatch.containsMouse ? 1.08 : 1
                        Behavior on scale { NumberAnimation { duration: Tokens.fast } }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }

        TextButton {
            visible: page.canDelete
            text: i18n("Delete List")
            icon: "edit-delete-symbolic"
            color: Tokens.danger
            onClicked: confirm.visible = true
        }
        ColumnLayout {
            id: confirm
            visible: false
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: i18n("Delete “%1” and all of its reminders?", page.existing ? page.existing.name : "")
                color: Tokens.textColor
                font.pixelSize: Tokens.titleSize
            }
            RowLayout {
                TextButton {
                    text: i18n("Delete")
                    bold: true
                    color: Tokens.danger
                    onClicked: {
                        if (page.store.deleteList(page.listId))
                            page.done(true);
                    }
                }
                TextButton { text: i18n("Keep"); onClicked: confirm.visible = false }
            }
        }
    }
}
