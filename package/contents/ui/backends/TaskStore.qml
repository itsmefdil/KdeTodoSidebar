import QtQuick
import QtQuick.LocalStorage
import "Dates.js" as Dates

// All task data, in one SQLite database (QtQuick.LocalStorage).
//
// The UI never runs SQL. It calls the functions below and re-reads whenever
// `revision` changes: every write bumps it, so a binding such as
//     readonly property var rows: store.revision, store.tasks(view)
// refreshes by itself. Swapping SQLite for a sync backend later only touches
// this file.
//
// Views (the `view` argument of tasks() and addTask()):
//     { kind: "today" }      not done, due today or earlier
//     { kind: "scheduled" }  has a due date
//     { kind: "all" }        everything
//     { kind: "completed" }  done, newest first
//     { kind: "list", listId: N }
//     { kind: "search", text: "..." }
QtObject {
    id: store

    property string databaseName: "KdeTodoSidebar"
    property int revision: 0
    // True once the database is open and migrated; queries before that return nothing.
    property bool ready: false
    // Bumped by a timer in main.qml when the day changes, so "today" queries refresh.
    property string todayIso: Dates.today()

    readonly property var colors: ["#0a84ff", "#ff453a", "#ff9f0a", "#ffd60a", "#30d158", "#64d2ff", "#bf5af2", "#ac8e68"]

    property var _db: null

    function open() {
        if (_db)
            return;
        _db = LocalStorage.openDatabaseSync(databaseName, "", "Todo Sidebar tasks", 5000000);
        _migrate();
        ready = true;
        revision++;
    }

    // ── Schema ────────────────────────────────────────────────────────────
    // Each step moves the database one version up. Never edit a released step;
    // add a new one instead.
    readonly property var _migrations: [
        function (tx) {   // "" → "1"
            tx.executeSql(`CREATE TABLE IF NOT EXISTS lists (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                color TEXT NOT NULL,
                position INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL)`);
            tx.executeSql(`CREATE TABLE IF NOT EXISTS tasks (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                list_id INTEGER NOT NULL,
                title TEXT NOT NULL,
                notes TEXT NOT NULL DEFAULT '',
                due TEXT,
                done INTEGER NOT NULL DEFAULT 0,
                position INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL,
                completed_at TEXT)`);
            tx.executeSql("CREATE INDEX IF NOT EXISTS tasks_list ON tasks(list_id, done, position)");
            tx.executeSql("CREATE INDEX IF NOT EXISTS tasks_due ON tasks(due, done)");
            tx.executeSql("INSERT INTO lists (name, color, position, created_at) VALUES (?, ?, 0, ?)",
                          ["Reminders", "#0a84ff", _now()]);
        }
    ]

    function _migrate() {
        let version = _db.version === "" ? 0 : Number(_db.version);
        while (version < _migrations.length) {
            const step = _migrations[version];
            _db.changeVersion(_db.version, String(version + 1), step);
            _db = LocalStorage.openDatabaseSync(databaseName, "", "Todo Sidebar tasks", 5000000);
            version++;
        }
    }

    // ── Helpers ───────────────────────────────────────────────────────────
    function _now() { return new Date().toISOString() }

    function _rows(rs) {
        const out = [];
        for (let i = 0; i < rs.rows.length; ++i)
            out.push(rs.rows.item(i));
        return out;
    }

    function _read(sql, args) {
        if (!_db)
            return [];
        let out = [];
        _db.readTransaction(tx => { out = _rows(tx.executeSql(sql, args || [])); });
        return out;
    }

    function _write(fn) {
        let result;
        _db.transaction(tx => { result = fn(tx); });
        revision++;
        return result;
    }

    // ── Lists ─────────────────────────────────────────────────────────────
    function lists() {
        return _read(`SELECT l.*, (SELECT COUNT(*) FROM tasks t WHERE t.list_id = l.id AND t.done = 0) AS openCount
                      FROM lists l ORDER BY l.position, l.id`);
    }

    function list(id) {
        const r = _read("SELECT * FROM lists WHERE id = ?", [id]);
        return r.length ? r[0] : null;
    }

    function defaultListId() {
        const r = _read("SELECT id FROM lists ORDER BY position, id LIMIT 1");
        return r.length ? r[0].id : -1;
    }

    function addList(name, color) {
        return _write(tx => {
            const pos = tx.executeSql("SELECT COALESCE(MAX(position), -1) + 1 AS p FROM lists").rows.item(0).p;
            return Number(tx.executeSql("INSERT INTO lists (name, color, position, created_at) VALUES (?, ?, ?, ?)",
                                        [name, color, pos, _now()]).insertId);
        });
    }

    function updateList(id, name, color) {
        _write(tx => tx.executeSql("UPDATE lists SET name = ?, color = ? WHERE id = ?", [name, color, id]));
    }

    // Deletes the list and its tasks. The last remaining list cannot be deleted.
    function deleteList(id) {
        if (lists().length <= 1)
            return false;
        _write(tx => {
            tx.executeSql("DELETE FROM tasks WHERE list_id = ?", [id]);
            tx.executeSql("DELETE FROM lists WHERE id = ?", [id]);
        });
        return true;
    }

    // ── Tasks ─────────────────────────────────────────────────────────────
    readonly property string _taskColumns: `t.*, l.name AS listName, l.color AS listColor`

    function tasks(view, showCompleted) {
        const doneFilter = showCompleted ? "" : " AND t.done = 0";
        const base = `SELECT ${_taskColumns} FROM tasks t JOIN lists l ON l.id = t.list_id WHERE 1`;
        switch (view.kind) {
        case "today":
            return _read(`${base} AND t.due IS NOT NULL AND t.due <= ?${doneFilter}
                          ORDER BY t.done, t.due, l.position, t.position`, [todayIso]);
        case "scheduled":
            return _read(`${base} AND t.due IS NOT NULL${doneFilter}
                          ORDER BY t.done, t.due, l.position, t.position`);
        case "all":
            return _read(`${base}${doneFilter} ORDER BY t.done, l.position, t.position`);
        case "completed":
            return _read(`${base} AND t.done = 1 ORDER BY t.completed_at DESC`);
        case "list":
            return _read(`${base} AND t.list_id = ?${doneFilter} ORDER BY t.done, t.position`, [view.listId]);
        case "search":
            if (!view.text)
                return [];
            return _read(`${base} AND (t.title LIKE ? OR t.notes LIKE ?)
                          ORDER BY t.done, l.position, t.position`, ["%" + view.text + "%", "%" + view.text + "%"]);
        }
        return [];
    }

    function task(id) {
        const r = _read(`SELECT ${_taskColumns} FROM tasks t JOIN lists l ON l.id = t.list_id WHERE t.id = ?`, [id]);
        return r.length ? r[0] : null;
    }

    function counts() {
        const r = _read(`SELECT
            SUM(CASE WHEN done = 0 AND due IS NOT NULL AND due <= ? THEN 1 ELSE 0 END) AS today,
            SUM(CASE WHEN done = 0 AND due IS NOT NULL THEN 1 ELSE 0 END) AS scheduled,
            SUM(CASE WHEN done = 0 THEN 1 ELSE 0 END) AS open,
            SUM(CASE WHEN done = 1 THEN 1 ELSE 0 END) AS completed
            FROM tasks`, [todayIso])[0] || {};
        return { today: r.today || 0, scheduled: r.scheduled || 0, all: r.open || 0, completed: r.completed || 0 };
    }

    // Adds a task the way the given view expects it: "today" and "scheduled"
    // get today's date, a list view puts it in that list, the rest go to the
    // first list.
    function addTaskToView(view, title) {
        const listId = view.kind === "list" ? view.listId : defaultListId();
        const due = (view.kind === "today" || view.kind === "scheduled") ? todayIso : null;
        return addTask(listId, title, due);
    }

    function addTask(listId, title, due) {
        title = title.trim();
        if (!title)
            return -1;
        return _write(tx => {
            const pos = tx.executeSql("SELECT COALESCE(MAX(position), -1) + 1 AS p FROM tasks WHERE list_id = ?",
                                      [listId]).rows.item(0).p;
            return Number(tx.executeSql(`INSERT INTO tasks (list_id, title, due, position, created_at)
                                         VALUES (?, ?, ?, ?, ?)`, [listId, title, due || null, pos, _now()]).insertId);
        });
    }

    // fields: any of { title, notes, due, list_id }. due: "YYYY-MM-DD" or null.
    function updateTask(id, fields) {
        const allowed = ["title", "notes", "due", "list_id"];
        const keys = Object.keys(fields).filter(k => allowed.indexOf(k) >= 0);
        if (!keys.length)
            return;
        if (fields.title !== undefined && !String(fields.title).trim())
            return;
        _write(tx => {
            if (fields.list_id !== undefined) {
                const pos = tx.executeSql("SELECT COALESCE(MAX(position), -1) + 1 AS p FROM tasks WHERE list_id = ?",
                                          [fields.list_id]).rows.item(0).p;
                tx.executeSql("UPDATE tasks SET position = ? WHERE id = ? AND list_id != ?", [pos, id, fields.list_id]);
            }
            const sets = keys.map(k => k + " = ?").join(", ");
            const values = keys.map(k => fields[k] === undefined ? null : fields[k]);
            tx.executeSql(`UPDATE tasks SET ${sets} WHERE id = ?`, values.concat([id]));
        });
    }

    function setDone(id, done) {
        _write(tx => tx.executeSql("UPDATE tasks SET done = ?, completed_at = ? WHERE id = ?",
                                   [done ? 1 : 0, done ? _now() : null, id]));
    }

    function deleteTask(id) {
        _write(tx => tx.executeSql("DELETE FROM tasks WHERE id = ?", [id]));
    }

    // Saves a new order: each id gets its index in `ids` as position. Used after a
    // drag. Ids not in the array keep their position.
    function reorderTasks(ids) {
        _write(tx => ids.forEach((id, i) => tx.executeSql("UPDATE tasks SET position = ? WHERE id = ?", [i, id])));
    }

    function reorderLists(ids) {
        _write(tx => ids.forEach((id, i) => tx.executeSql("UPDATE lists SET position = ? WHERE id = ?", [i, id])));
    }

    // ── Backup ────────────────────────────────────────────────────────────
    // Format (format 1):
    //   { app: "KdeTodoSidebar", format: 1, exportedAt: ISO,
    //     lists: [ { name, color, tasks: [ { title, notes, due, done, createdAt, completedAt } ] } ] }
    // Lists and tasks are in display order; ids are not exported.
    readonly property int backupFormat: 1

    function exportData() {
        const out = { app: "KdeTodoSidebar", format: backupFormat, exportedAt: _now(), lists: [] };
        lists().forEach(l => {
            const tasks = _read("SELECT * FROM tasks WHERE list_id = ? ORDER BY done, position, id", [l.id]);
            out.lists.push({
                name: l.name,
                color: l.color,
                tasks: tasks.map(t => ({
                    title: t.title, notes: t.notes, due: t.due, done: t.done === 1,
                    createdAt: t.created_at, completedAt: t.completed_at
                }))
            });
        });
        return out;
    }

    // Returns an error message, or "" when `data` can be imported.
    function validateBackup(data) {
        if (!data || typeof data !== "object" || !Array.isArray(data.lists))
            return "not a Todo Sidebar backup";
        if (data.app !== "KdeTodoSidebar")
            return "not a Todo Sidebar backup";
        if (typeof data.format !== "number" || data.format > backupFormat)
            return "made by a newer version of Todo Sidebar";
        for (const l of data.lists) {
            if (typeof l.name !== "string" || !l.name.trim() || !Array.isArray(l.tasks))
                return "a list has no name or tasks";
            for (const t of l.tasks) {
                if (typeof t.title !== "string" || !t.title.trim())
                    return "a reminder has no title";
                if (t.due && !/^\d{4}-\d{2}-\d{2}$/.test(t.due))
                    return "a reminder has an invalid date: " + t.due;
            }
        }
        return "";
    }

    // replace = true: delete everything first. Otherwise merge: tasks of a list
    // whose name already exists are added to that list, other lists are created.
    // Returns { lists, tasks } counts, or { error }. All or nothing.
    function importData(data, replace) {
        const error = validateBackup(data);
        if (error)
            return { error: error };
        const result = { lists: 0, tasks: 0 };
        _write(tx => {
            if (replace) {
                tx.executeSql("DELETE FROM tasks");
                tx.executeSql("DELETE FROM lists");
            }
            let listPos = tx.executeSql("SELECT COALESCE(MAX(position), -1) + 1 AS p FROM lists").rows.item(0).p;
            data.lists.forEach(l => {
                const name = l.name.trim();
                const existing = tx.executeSql("SELECT id FROM lists WHERE name = ? ORDER BY position LIMIT 1", [name]);
                let listId;
                if (existing.rows.length) {
                    listId = existing.rows.item(0).id;
                } else {
                    const color = /^#[0-9a-fA-F]{6}$/.test(l.color || "") ? l.color : colors[0];
                    listId = Number(tx.executeSql("INSERT INTO lists (name, color, position, created_at) VALUES (?, ?, ?, ?)",
                                                  [name, color, listPos++, _now()]).insertId);
                    result.lists++;
                }
                let pos = tx.executeSql("SELECT COALESCE(MAX(position), -1) + 1 AS p FROM tasks WHERE list_id = ?",
                                        [listId]).rows.item(0).p;
                l.tasks.forEach(t => {
                    tx.executeSql(`INSERT INTO tasks (list_id, title, notes, due, done, position, created_at, completed_at)
                                   VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
                                  [listId, t.title.trim(), t.notes || "", t.due || null, t.done ? 1 : 0, pos++,
                                   t.createdAt || _now(), t.done ? (t.completedAt || _now()) : null]);
                    result.tasks++;
                });
            });
            // A replace with an empty backup must still leave one list.
            if (tx.executeSql("SELECT COUNT(*) AS n FROM lists").rows.item(0).n === 0) {
                tx.executeSql("INSERT INTO lists (name, color, position, created_at) VALUES (?, ?, 0, ?)",
                              ["Reminders", colors[0], _now()]);
            }
        });
        return result;
    }

    function clearCompleted(listId) {
        _write(tx => {
            if (listId === undefined)
                tx.executeSql("DELETE FROM tasks WHERE done = 1");
            else
                tx.executeSql("DELETE FROM tasks WHERE done = 1 AND list_id = ?", [listId]);
        });
    }
}
