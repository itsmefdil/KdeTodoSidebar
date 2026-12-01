# KdeTodoSidebar

A KDE Plasma 6 panel widget in the style of **macOS Reminders**: a to-do icon in the
panel opens a sidebar that slides in smoothly from the right edge of the screen, with
smart lists, your own colored lists, due dates and drag-to-reorder.

![Home, Today list and task details](docs/screenshots/overview.png)

<sub>Screenshots use made-up demo data (`scripts/screenshot.sh`).</sub>

## Features

- **Slide-in sidebar** from the right screen edge, full height, never covering a panel.
  Click the icon, press Esc or click outside to close it.
- **Smart lists**: Today (due today or overdue), Scheduled, All, Completed, each with a count.
- **Your own lists** with a name and one of 8 colors; drag to reorder.
- **Reminders**: add inline (Enter adds the next one), edit the title in place, check off
  (the row lingers a moment, a second click undoes it), notes, due date (presets and a
  month calendar), move to another list, drag to reorder, delete.
- **Search** across titles and notes.
- **Panel badge** with the number of reminders due today or overdue.
- **Backup**: export everything to a JSON file and import it back, merged or replacing.
- Smooth motion throughout; animations can be turned off.

## Install

**From GitHub**: download the `.plasmoid` from the
[latest release](https://github.com/itsmefdil/KdeTodoSidebar/releases/latest) and install it:

```bash
kpackagetool6 -t Plasma/Applet -i KdeTodoSidebar-*.plasmoid
```

Or build it yourself:

```bash
scripts/package.sh                                   # → build/KdeTodoSidebar-<version>.plasmoid
kpackagetool6 -t Plasma/Applet -i build/KdeTodoSidebar-*.plasmoid
```

Or from a checkout: `scripts/install.sh`. Then right-click the panel → *Add Widgets…* →
search for **Todo Sidebar** and drag it onto the panel.

Requirements: KDE Plasma 6.0+ (developed on 6.6, Wayland). Distribution packages, if your
distribution splits them: LayerShellQt QML module (`qml6-module-org-kde-layershell`),
`qml6-module-qtquick-localstorage`, Plasma5Support (for backup files). On X11 the sidebar
uses a plain always-on-top window (untested).

## Settings

- **General** — sidebar width (280–640 px), slide animation, arrow next to the icon,
  due-today badge. A global shortcut can be set under *Keyboard Shortcuts*.
- **Backup** — export to / import from a JSON file. *Merge* adds to your lists (lists with
  the same name are joined); *Replace* deletes your lists first. The file is checked before
  anything changes, and an import is all-or-nothing.

## Keyboard

| Key | Action |
|-----|--------|
| Enter | add the reminder and start the next one; save an edited title |
| Esc | undo the edit in a text field; otherwise close the sidebar |
| global shortcut | open / close the sidebar (set it in the widget settings) |

## Data

Reminders are stored in SQLite (`QtQuick.LocalStorage`) in
`~/.local/share/plasmashell/QML/OfflineStorage/Databases/`. Use *Backup* to move them to
another machine. Backup format:

```json
{
  "app": "KdeTodoSidebar", "format": 1, "exportedAt": "2026-12-01T10:00:00.000Z",
  "lists": [
    { "name": "Work", "color": "#ff9f0a",
      "tasks": [ { "title": "Write report", "notes": "", "due": "2026-12-02", "done": false,
                   "createdAt": "…", "completedAt": null } ] }
  ]
}
```

Only `app`, `format`, a list's `name` and a task's `title` are required; `due` is `YYYY-MM-DD`.

## Development

```bash
scripts/install.sh               # install / upgrade into ~/.local/share/plasma/plasmoids
scripts/reload.sh                # install + restart plasmashell (to see changes in the panel)
scripts/preview.sh               # open in its own window, the panel is untouched
scripts/test.sh                  # unit tests: data layer, backup, file I/O (own test database)
scripts/lint.sh                  # run qmllint on every QML file
scripts/screenshot.sh [page]     # render a page with demo data into build/ (home, today,
                                 #   scheduled, all, completed, list, detail, newlist, sync, backup)
scripts/package.sh               # build build/KdeTodoSidebar-<version>.plasmoid
```

README images: `QT_SCALE_FACTOR=2 SHOT_HEIGHT=660 scripts/screenshot.sh <page>`.

Releasing: bump `Version` in `package/metadata.json`, commit, then push a tag `v<version>`.
GitHub Actions builds the `.plasmoid` and attaches it to a GitHub Release. The KDE Store has no
upload API, so upload that file to store.kde.org by hand.

Layout:

- `package/contents/ui/theme/Tokens.qml` — every size, color and animation duration.
- `package/contents/ui/SidebarWindow*.qml` — the sidebar window (layer-shell on Wayland) and its slide.
- `package/contents/ui/pages/` — Home, task list, task details, list editor.
- `package/contents/ui/controls/` — building blocks (TaskRow, CheckCircle, MiniCalendar, …).
- `package/contents/ui/backends/` — `TaskStore` (all SQL), `RowModel` (incremental list
  updates), `FileIO` (backup files), `Dates.js`.
- `tests/` — qmltestrunner tests.

See [docs/DESIGN.md](docs/DESIGN.md) for the design, motion rules and implementation notes.

## License

GPL-3.0-or-later. See [LICENSE](LICENSE).
