#!/usr/bin/env bash
# Dev helper: render the sidebar on a given page into a PNG and print QML warnings.
#   scripts/screenshot.sh               # home
#   scripts/screenshot.sh today         # a smart list: today, scheduled, all, completed
#   scripts/screenshot.sh list          # the first user list
#   scripts/screenshot.sh detail        # details of the first task
#   scripts/screenshot.sh newlist       # the list editor
#   scripts/screenshot.sh sync          # a list page after live reorder/complete/add
#   BACKUP_FILE=x.json scripts/screenshot.sh backup   # the Settings → Backup page, x.json picked for import
#
# SHOT_HEIGHT=640 makes the sheet that tall instead of the full screen height.
#
# Runs the widget in plasmawindowed with a separate demo database
# ("KdeTodoSidebarDemo"), filled with sample tasks, so your real tasks are never
# touched. The sidebar renders itself with grabToImage, so the image can never
# contain other windows. Hooks go into the *installed* copy only; a clean install
# is restored afterwards.
source "$(dirname "$0")/common.sh"
PAGE="${1:-home}"
mkdir -p "$PROJECT_DIR/build"
OUT="$PROJECT_DIR/build/shot-$PAGE.png"
LOG="$PROJECT_DIR/build/shot-$PAGE.log"
rm -f "$OUT"

"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1
UI="$HOME/.local/share/plasma/plasmoids/$PLUGIN_ID/contents/ui"

PAGE="$PAGE" OUT="$OUT" BACKUP_FILE="${BACKUP_FILE:-}" SHOT_HEIGHT="${SHOT_HEIGHT:-0}" python3 - "$UI/main.qml" <<'PY'
import os, sys
path = sys.argv[1]
src = open(path).read()
anchor = "        Component.onCompleted: open()"
assert anchor in src, "main.qml changed: update scripts/screenshot.sh"
page, out = os.environ["PAGE"], os.environ["OUT"]
hook = f'''        databaseName: "KdeTodoSidebarDemo"
        Component.onCompleted: {{
            open();
            _write(tx => {{ tx.executeSql("DELETE FROM tasks"); tx.executeSql("DELETE FROM lists"); }});
            const t = Dates.today(), d = n => Dates.addDays(t, n);
            const inbox = addList("Reminders", "#0a84ff"), work = addList("Work", "#ff9f0a"), home = addList("Home", "#30d158");
            addTask(work, "Review pull request #42", d(-1));
            const spec = addTask(work, "Write design doc for Todo Sidebar", t);
            updateTask(spec, {{ notes: "Sections: storage, sidebar window, motion" }});
            addTask(work, "Prepare sprint demo", d(2));
            addTask(inbox, "Call the bank", t);
            addTask(inbox, "Renew passport", d(20));
            addTask(home, "Buy coffee beans", null);
            addTask(home, "Water the plants", d(1));
            setDone(addTask(home, "Take out the trash", null), true);
            setDone(addTask(work, "Send weekly report", d(-2)), true);
            shotTimer.start();
        }}'''
timers = f'''
    Timer {{
        id: shotTimer
        interval: 800
        onTriggered: {{
            root.toggleSidebar();
            const c = sidebarLoader.item.content;
            if ({os.environ.get("SHOT_HEIGHT", "0")} > 0)
                c.height = {os.environ.get("SHOT_HEIGHT", "0")};   // compact image for the README
            const page = "{page}";
            if (["today", "scheduled", "all", "completed"].indexOf(page) >= 0)
                c.openView({{ kind: page }}, page.charAt(0).toUpperCase() + page.slice(1), "#0a84ff");
            else if (page === "list")
                c.openView({{ kind: "list", listId: store.lists()[1].id }}, "", "#ff9f0a");
            else if (page === "sync") {{
                // Exercise RowModel.sync on a live page: reorder, complete, add.
                const work = store.lists()[1].id;
                c.openView({{ kind: "list", listId: work }}, "", "#ff9f0a");
                const ids = store.tasks({{ kind: "list", listId: work }}).map(t => t.id);
                store.reorderTasks(ids.slice().reverse());
                store.setDone(ids[0], true);
                store.addTask(work, "Added after opening", null);
                store.reorderLists(store.lists().map(l => l.id).reverse());
            }}
            else if (page === "detail")
                c.openTaskDetails(store.tasks({{ kind: "today" }})[1].id);
            else if (page === "newlist")
                c.editList(-1);
            else if (page === "backup") {{
                // The settings page, hosted inside the sidebar sheet just for the picture.
                const cmp = Qt.createComponent(Qt.resolvedUrl("config/ConfigBackup.qml"));
                if (cmp.status === Component.Error) console.log(cmp.errorString());
                const pg = cmp.createObject(c, {{ width: c.width, height: c.height }});
                pg.z = 100;
                pg.readImport("file://" + "{os.environ.get("BACKUP_FILE", "")}");
            }}
            grabTimer.start();
        }}
    }}
    Timer {{
        id: grabTimer
        interval: 1500
        onTriggered: sidebarLoader.item.content.grabToImage(r => {{ r.saveToFile("{out}"); console.log("SHOT saved"); }})
    }}
'''
src = src.replace(anchor, hook, 1)
end = src.rstrip().rfind("}")
src = src[:end] + timers + "}\n"
open(path, "w").write(src)
PY

timeout 5 plasmawindowed "$PLUGIN_ID" >"$LOG" 2>&1 || true
"$PROJECT_DIR/scripts/install.sh" >/dev/null 2>&1   # restore clean install
grep -E "qml|rror|arning" "$LOG" | grep -vE "KPackageStructure|SHOT saved" || true
if [ ! -f "$OUT" ]; then
    echo "no screenshot produced, see $LOG" >&2
    exit 1
fi
echo "$OUT"
