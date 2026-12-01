import QtQuick
import QtTest
import "../package/contents/ui/backends"
import "../package/contents/ui/backends/Dates.js" as Dates

TestCase {
    name: "TaskStore"

    TaskStore {
        id: store
        databaseName: "KdeTodoSidebarTest"
    }

    function init() {
        store.open();
        // Start every test from a clean database with only the default list.
        store._write(tx => {
            tx.executeSql("DELETE FROM tasks");
            tx.executeSql("DELETE FROM lists WHERE id != (SELECT MIN(id) FROM lists)");
        });
        store.todayIso = "2026-12-01";
    }

    function test_defaultList() {
        const lists = store.lists();
        compare(lists.length, 1);
        compare(lists[0].name, "Reminders");
        compare(store.defaultListId(), lists[0].id);
    }

    function test_addAndCount() {
        const l = store.defaultListId();
        store.addTask(l, "overdue", "2026-11-30");
        store.addTask(l, "today", "2026-12-01");
        store.addTask(l, "later", "2026-12-05");
        store.addTask(l, "no date", null);
        compare(store.addTask(l, "   ", null), -1, "blank titles are ignored");
        const c = store.counts();
        compare(c.today, 2);
        compare(c.scheduled, 3);
        compare(c.all, 4);
        compare(c.completed, 0);
        compare(store.tasks({ kind: "today" }).map(t => t.title), ["overdue", "today"]);
        compare(store.tasks({ kind: "scheduled" }).map(t => t.title), ["overdue", "today", "later"]);
    }

    function test_doneAndCompleted() {
        const l = store.defaultListId();
        const a = store.addTask(l, "a", null);
        const b = store.addTask(l, "b", null);
        store.setDone(a, true);
        compare(store.tasks({ kind: "list", listId: l }).map(t => t.title), ["b"]);
        compare(store.tasks({ kind: "list", listId: l }, true).map(t => t.title), ["b", "a"]);
        compare(store.tasks({ kind: "completed" }).length, 1);
        verify(store.task(a).completed_at);
        store.setDone(a, false);
        compare(store.task(a).completed_at, null);
        store.setDone(b, true);
        store.clearCompleted(l);
        compare(store.tasks({ kind: "all" }, true).map(t => t.title), ["a"]);
    }

    function test_updateMoveAndSearch() {
        const l = store.defaultListId();
        const work = store.addList("Work", "#ff453a");
        const id = store.addTask(l, "Write report", null);
        store.updateTask(id, { title: "Write the report", notes: "Q4 numbers", due: "2026-12-02", list_id: work });
        const t = store.task(id);
        compare(t.title, "Write the report");
        compare(t.listName, "Work");
        compare(t.due, "2026-12-02");
        store.updateTask(id, { title: "  " });
        compare(store.task(id).title, "Write the report", "blank title is rejected");
        store.updateTask(id, { due: null });
        compare(store.task(id).due, null);
        compare(store.tasks({ kind: "search", text: "q4" }).length, 1);
        compare(store.tasks({ kind: "search", text: "" }).length, 0);
    }

    function test_addToView() {
        const work = store.addList("Work", "#ff453a");
        const a = store.addTaskToView({ kind: "today" }, "x");
        compare(store.task(a).due, "2026-12-01");
        compare(store.task(a).list_id, store.defaultListId());
        const b = store.addTaskToView({ kind: "list", listId: work }, "y");
        compare(store.task(b).list_id, work);
        compare(store.task(b).due, null);
    }

    function test_deleteList() {
        const work = store.addList("Work", "#ff453a");
        store.addTask(work, "w", null);
        verify(store.deleteList(work));
        compare(store.tasks({ kind: "all" }).length, 0, "tasks go with their list");
        verify(!store.deleteList(store.defaultListId()), "the last list stays");
    }

    function test_revisionBumps() {
        const r = store.revision;
        store.addTask(store.defaultListId(), "r", null);
        verify(store.revision > r);
    }

    function test_reorder() {
        const l = store.defaultListId();
        const a = store.addTask(l, "a", null), b = store.addTask(l, "b", null), c = store.addTask(l, "c", null);
        store.reorderTasks([c, a, b]);
        compare(store.tasks({ kind: "list", listId: l }).map(t => t.title), ["c", "a", "b"]);
        const work = store.addList("Work", "#ff453a");
        store.reorderLists([work, l]);
        compare(store.lists().map(x => x.name), ["Work", "Reminders"]);
        compare(store.defaultListId(), work, "the top list becomes the default");
    }

    function test_rowModelSync() {
        const m = Qt.createQmlObject('import "../package/contents/ui/backends"; RowModel {}', this);
        m.sync([{ id: 1, title: "a", due: null }, { id: 2, title: "b", due: "2026-12-01" }]);
        compare(m.count, 2);
        compare(m.get(0).due, "", "null becomes an empty string");
        m.sync([{ id: 2, title: "B", due: "2026-12-01" }, { id: 3, title: "c", due: null }, { id: 1, title: "a", due: null }]);
        compare(m.count, 3);
        compare([m.get(0).id, m.get(1).id, m.get(2).id], [2, 3, 1]);
        compare(m.get(0).title, "B");
        m.sync([{ id: 3, title: "c", due: null }]);
        compare(m.count, 1);
        compare(m.get(0).id, 3);
        m.sync([]);
        compare(m.count, 0);
        m.destroy();
    }

    function test_exportImportRoundTrip() {
        const l = store.defaultListId();
        const work = store.addList("Work", "#ff9f0a");
        store.addTask(l, "Call the bank", "2026-12-01");
        const n = store.addTask(work, "Write report — ünïcödé 🚀", null);
        store.updateTask(n, { notes: "line 1\nline 2" });
        store.setDone(store.addTask(work, "Done thing", null), true);

        const data = JSON.parse(JSON.stringify(store.exportData()));
        compare(data.format, 1);
        compare(data.lists.map(x => x.name), ["Reminders", "Work"]);
        compare(data.lists[1].tasks.length, 2);

        const r = store.importData(data, true);
        compare(r.lists, 2);
        compare(r.tasks, 3);
        compare(store.lists().map(x => x.name), ["Reminders", "Work"]);
        const all = store.tasks({ kind: "all" }, true);
        compare(all.length, 3);
        const report = all.filter(t => t.title.indexOf("report") >= 0)[0];
        compare(report.title, "Write report — ünïcödé 🚀");
        compare(report.notes, "line 1\nline 2");
        compare(store.counts().completed, 1);
        compare(store.task(all.filter(t => t.title === "Call the bank")[0].id).due, "2026-12-01");
    }

    function test_importMerge() {
        const l = store.defaultListId();
        store.addTask(l, "existing", null);
        const r = store.importData({ app: "KdeTodoSidebar", format: 1, lists: [
            { name: "Reminders", color: "#0a84ff", tasks: [{ title: "merged" }] },
            { name: "Groceries", color: "bogus", tasks: [{ title: "milk", due: "2026-12-03" }] }
        ] }, false);
        compare(r.lists, 1, "Reminders already exists");
        compare(r.tasks, 2);
        compare(store.tasks({ kind: "list", listId: l }).map(t => t.title), ["existing", "merged"]);
        const groceries = store.lists().filter(x => x.name === "Groceries")[0];
        compare(groceries.color, store.colors[0], "invalid colors fall back");
    }

    function test_importRejectsBadData() {
        verify(store.importData(null, true).error);
        verify(store.importData({ lists: [] }, true).error, "app marker is required");
        verify(store.importData({ app: "KdeTodoSidebar", format: 99, lists: [] }, true).error);
        verify(store.importData({ app: "KdeTodoSidebar", format: 1, lists: [{ name: "x", tasks: [{ title: "" }] }] }, true).error);
        verify(store.importData({ app: "KdeTodoSidebar", format: 1, lists: [{ name: "x", tasks: [{ title: "a", due: "tomorrow" }] }] }, true).error);
        compare(store.lists().length, 1, "nothing changed");
    }

    function test_importEmptyReplaceKeepsAList() {
        store.importData({ app: "KdeTodoSidebar", format: 1, lists: [] }, true);
        compare(store.lists().length, 1);
    }

    function test_dates() {
        compare(Dates.addDays("2026-12-31", 1), "2027-01-01");
        compare(Dates.daysBetween("2026-12-01", "2026-12-08"), 7);
        verify(Dates.isOverdue("2026-11-30", "2026-12-01"));
        verify(!Dates.isOverdue(null, "2026-12-01"));
    }
}
