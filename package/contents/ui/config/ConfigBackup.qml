import QtCore
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "../backends"
import "../backends/Dates.js" as Dates

// Settings → Backup: export all lists and reminders to a JSON file, or import one.
// This page opens the same SQLite database as the sidebar (same name, same
// process), so changes show up there the next time it opens.
KCM.SimpleKCM {
    id: page

    TaskStore {
        id: store
        Component.onCompleted: open()
    }
    FileIO { id: io }

    readonly property var counts: (store.revision, store.counts())
    readonly property int listCount: (store.revision, store.lists().length)

    property var pendingImport: null       // parsed backup waiting for confirmation
    property string pendingFile
    property string message
    property int messageType: Kirigami.MessageType.Positive

    function report(type, text) {
        messageType = type;
        message = text;
    }

    function backupSummary(data) {
        const tasks = data.lists.reduce((n, l) => n + l.tasks.length, 0);
        return i18np("%1 list", "%1 lists", data.lists.length) + ", " + i18np("%1 reminder", "%1 reminders", tasks);
    }

    function exportTo(url) {
        const path = io.localPath(url);
        io.writeText(path, io.asciiJson(store.exportData()), (ok, err) => {
            if (ok)
                report(Kirigami.MessageType.Positive, i18n("Exported to %1", path));
            else
                report(Kirigami.MessageType.Error, i18n("Could not write %1: %2", path, err));
        });
    }

    function readImport(url) {
        const path = io.localPath(url);
        pendingImport = null;
        io.readText(path, (ok, text, err) => {
            if (!ok) {
                report(Kirigami.MessageType.Error, i18n("Could not read %1: %2", path, err));
                return;
            }
            let data;
            try {
                data = JSON.parse(text);
            } catch (e) {
                report(Kirigami.MessageType.Error, i18n("%1 is not valid JSON.", path));
                return;
            }
            const problem = store.validateBackup(data);
            if (problem) {
                report(Kirigami.MessageType.Error, i18n("Cannot import %1: %2.", path, problem));
                return;
            }
            message = "";
            pendingFile = path;
            pendingImport = data;
            mergeButton.checked = true;
        });
    }

    function runImport() {
        const replace = replaceButton.checked;
        const r = store.importData(pendingImport, replace);
        pendingImport = null;
        if (r.error) {
            report(Kirigami.MessageType.Error, i18n("Import failed: %1.", r.error));
            return;
        }
        report(Kirigami.MessageType.Positive,
               (replace ? i18n("Replaced all data.") : i18n("Merged into your data."))
               + " " + i18np("%1 new list", "%1 new lists", r.lists) + ", "
               + i18np("%1 reminder imported.", "%1 reminders imported.", r.tasks));
    }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing

        Kirigami.InlineMessage {
            Layout.fillWidth: true
            visible: page.message.length > 0
            type: page.messageType
            text: page.message
            showCloseButton: true
            onVisibleChanged: if (!visible) page.message = ""
        }

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.Label {
                Kirigami.FormData.label: i18n("Your data:")
                text: i18np("%1 list", "%1 lists", page.listCount) + ", "
                      + i18np("%1 open reminder", "%1 open reminders", page.counts.all) + ", "
                      + i18np("%1 completed", "%1 completed", page.counts.completed)
            }

            Item { Kirigami.FormData.isSection: true }

            QQC2.Button {
                Kirigami.FormData.label: i18n("Export:")
                text: i18n("Export to File…")
                icon.name: "document-export"
                onClicked: saveDialog.open()
            }
            QQC2.Label {
                Layout.maximumWidth: Kirigami.Units.gridUnit * 22
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                text: i18n("Saves every list and reminder, including completed ones, as a JSON file.")
            }

            Item { Kirigami.FormData.isSection: true }

            QQC2.Button {
                Kirigami.FormData.label: i18n("Import:")
                text: i18n("Import from File…")
                icon.name: "document-import"
                onClicked: openDialog.open()
            }

            ColumnLayout {
                visible: page.pendingImport !== null
                Layout.maximumWidth: Kirigami.Units.gridUnit * 22

                QQC2.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: page.pendingImport
                          ? i18n("%1 contains %2.", page.pendingFile, page.backupSummary(page.pendingImport))
                          : ""
                }
                QQC2.RadioButton {
                    id: mergeButton
                    checked: true
                    text: i18n("Merge: add to my current lists")
                }
                QQC2.RadioButton {
                    id: replaceButton
                    text: i18n("Replace: delete my current lists first")
                }
                Kirigami.InlineMessage {
                    Layout.fillWidth: true
                    visible: replaceButton.checked
                    type: Kirigami.MessageType.Warning
                    text: i18n("All current lists and reminders will be deleted. Export them first if you may need them.")
                }
                RowLayout {
                    QQC2.Button {
                        text: replaceButton.checked ? i18n("Replace and Import") : i18n("Import")
                        icon.name: "document-import"
                        onClicked: page.runImport()
                    }
                    QQC2.Button {
                        text: i18n("Cancel")
                        onClicked: page.pendingImport = null
                    }
                }
            }
        }
    }

    FileDialog {
        id: saveDialog
        title: i18n("Export Reminders")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "json"
        nameFilters: [i18n("JSON files (*.json)")]
        currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
        selectedFile: currentFolder + "/todo-sidebar-backup-" + Dates.today() + ".json"
        onAccepted: page.exportTo(selectedFile)
    }

    FileDialog {
        id: openDialog
        title: i18n("Import Reminders")
        fileMode: FileDialog.OpenFile
        nameFilters: [i18n("JSON files (*.json)"), i18n("All files (*)")]
        currentFolder: StandardPaths.writableLocation(StandardPaths.DocumentsLocation)
        onAccepted: page.readImport(selectedFile)
    }
}
