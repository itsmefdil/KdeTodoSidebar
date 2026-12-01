# KdeTodoSidebar — Design

A KDE Plasma 6 panel widget: a to-do icon in the panel opens a **macOS Reminders**-style
sidebar that slides in from the right edge of the screen. It is a sibling of
[KdeControlPanelTahoe](https://github.com/itsmefdil/KdeControlPanelTahoe) and follows the
same rules: **smooth** (one motion vocabulary, no stutter) and **tidy** (all sizes,
colors and durations come from `Tokens.qml`).

- Target: Plasma 6.0+ (developed on 6.6, Wayland), Qt 6, KF6. Pure QML, no compiled code.
- Plugin ID: `io.github.itsmefdil.kdetodosidebar`
- License: GPL-3.0-or-later

---

## 1. Panel icon

```
… [☑‹] …     closed: the arrow points where the sidebar will come from
… [☑›] …     open:   the arrow has turned around (rotation, same curve as the slide)
   ²         badge: reminders due today or overdue (optional)
```

Plasma never creates a compact representation for a widget without a full one, so the
icon (`CompactRepresentation.qml`) is used as the **full representation** and shown
inline in the panel (`preferredRepresentation: fullRepresentation`). There is no
Plasma popup at all; the sidebar is the widget's own window.

## 2. The sidebar window

```
┌────────────────────────────┬──────────────┐
│                            │ ┌──────────┐ │  ← 8 px gap to the screen edges
│          desktop           │ │  sheet   │ │
│                            │ │ (pages)  │ │  window: width = sidebarWidth + 2 × gap,
│                            │ │          │ │          height = screen minus panels
│                            │ └──────────┘ │
└────────────────────────────┴──────────────┘
```

| Platform | Window | Placement |
|----------|--------|-----------|
| Wayland | layer-shell surface (`org.kde.layershell`), layer *Top*, keyboard *OnDemand* | anchored top + bottom + right; `exclusionZone: 0` keeps it clear of panels and never pushes windows |
| X11 (untested) | frameless always-on-top `Qt.Tool` window | x/y from the screen geometry |

`SidebarWindowBase.qml` holds what both share. The window opens on the screen of the
panel that holds the widget (`PlasmoidItem.screenGeometry` → `Qt.application.screens`);
it is set before showing, because a layer surface is bound to its output when mapped.

**Closing**: icon click, Esc, or focus loss (click outside). A click on the icon first
deactivates the sidebar and then arrives as a toggle; a 300 ms guard after a focus-loss
close stops that click from reopening it.

## 3. Motion

The window never moves. It is mapped at its final place, transparent and clipped, and
the sheet inside slides from off-window to rest. The animation runs on the render
thread at full frame rate and does not depend on how the compositor moves windows.

| What | Duration | Curve |
|------|----------|-------|
| Sidebar in | 380 ms | OutQuint, opacity 0.3 → 1 |
| Sidebar out | 240 ms | InCubic, then the window hides |
| Page push / pop | 320 ms | OutQuint; the old page drifts 30 % and fades |
| Row add / remove / displace | 220 ms | OutCubic fade and glide |
| Check, press, hover | 120 ms | OutCubic |
| Checked row lingers | 650 ms | before it leaves a list that hides completed tasks; a second click undoes |

All durations become 0 when animations are off (widget setting or Plasma's global
animation speed).

## 4. Pages

```
Home ─┬─ Today / Scheduled / All / Completed ─┬─ Task details
      ├─ <your list> ──────────────────────────┤
      ├─ search results ───────────────────────┘
      └─ List editor (new / edit)
```

- **Home**: search field, four smart-list tiles with counts, "My Lists" (drag to reorder,
  edit on hover), "Add List".
- **Task list**: title and count in the list color, show/hide completed, "Clear"
  completed, rows, an inline "New Reminder" row (Enter adds and keeps focus for the next).
  Drag to reorder in user lists; smart lists are ordered by date.
- **Task details**: title, notes, date presets + month calendar, list picker, delete.
- **List editor**: name, 8 colors, delete with confirmation (the last list stays).

Colors: fills use Reminders blue `#0a84ff` or the list color with white on top. Small
text and icons on the sheet go through `Tokens.readable()`, which tints a color toward
white on dark themes; saturated colors are too dark there otherwise.

## 5. Data

SQLite through `QtQuick.LocalStorage`, database `KdeTodoSidebar`, in
`~/.local/share/plasmashell/QML/OfflineStorage/Databases/<md5>.sqlite`.

```sql
lists (id, name, color, position, created_at)
tasks (id, list_id, title, notes, due, done, position, created_at, completed_at)
```

- `due` is a local calendar day, `YYYY-MM-DD`: it sorts as text and never shifts with
  the time zone. `Dates.js` has the date helpers.
- Schema changes are steps in `TaskStore._migrations`, run by `changeVersion()`. A
  released step is never edited; a new one is added.
- **`TaskStore.qml` is the only place with SQL.** Every write bumps `revision`; views
  bind to `store.revision` and re-query. Replacing SQLite with a sync backend later only
  touches this file.
- **`RowModel.qml`** turns each query result into model changes (remove, insert, move,
  set), so delegates survive updates: scroll position, focus, the lingering check and
  drag state are kept, and add/remove/move transitions can play.
- The settings' Backup page opens its own `TaskStore` on the same database. The sidebar
  re-reads when it opens and once a minute while closed (for the badge and midnight).

### Backup

*Configure → Backup* exports JSON (format in the README) and imports it, merged or
replacing. `validateBackup()` checks the whole file first and `importData()` runs in one
transaction, so an import is all-or-nothing. QML cannot write files, so `FileIO.qml`
runs `cat` / `base64 -d` through Plasma5Support's `executable` engine; JSON is written
ASCII-only (`\uXXXX` escapes), which keeps base64 and shell quoting trivial.

## 6. Testing

- `scripts/test.sh` — qmltestrunner, headless: `TaskStore` (queries, counts, ordering,
  backup round trip, rejected files), `RowModel.sync`, `FileIO`, `Dates`. Uses the
  `KdeTodoSidebarTest` database.
- `scripts/screenshot.sh <page>` — runs the widget in `plasmawindowed` with the
  `KdeTodoSidebarDemo` database and neutral sample data, opens a page and renders the
  sheet with `grabToImage` (the image can never contain other windows). `sync` exercises
  live reorder / complete / add on an open page. `QT_SCALE_FACTOR=2 SHOT_HEIGHT=660` gives
  the README images.
