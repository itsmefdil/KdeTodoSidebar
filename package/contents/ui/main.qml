import QtQuick
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kwindowsystem
import "theme"
import "backends"
import "backends/Dates.js" as Dates

// The widget has no Plasma popup. The panel icon toggles `sidebarOpen`, and a
// separate window (SidebarWindow*.qml) slides in from the right screen edge.
PlasmoidItem {
    id: root

    property bool sidebarOpen: false
    // Set when the sidebar closes because it lost focus. A click on the panel icon
    // first deactivates the sidebar and then arrives as a "toggle"; without this
    // guard that click would reopen the sidebar it just closed.
    property double closedByFocusAt: 0

    function toggleSidebar() {
        if (!sidebarOpen && Date.now() - closedByFocusAt < 300)
            return;
        if (!sidebarOpen) {
            store.revision++;   // pick up changes made elsewhere (e.g. an import)
            const s = panelScreen();
            if (s && sidebarLoader.item && sidebarLoader.item.screen !== s)
                sidebarLoader.item.screen = s;
        }
        sidebarOpen = !sidebarOpen;
    }

    TaskStore {
        id: store
        Component.onCompleted: open()
        // The sidebar is created only once the store is ready, and gets the store
        // as an initial property, so its pages never see an unset store.
        onReadyChanged: if (ready) sidebarLoader.setSource(
            KWindowSystem.isPlatformWayland ? "SidebarWindowWayland.qml" : "SidebarWindowX11.qml",
            { store: store })
    }

    // Due-today counts and "Today" lists must roll over at midnight.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: {
            if (store.todayIso !== Dates.today())
                store.todayIso = Dates.today();
            // The settings' Backup page writes through its own TaskStore; re-read
            // now and then so the badge follows. (Opening the sidebar re-reads too.)
            if (!root.sidebarOpen)
                store.revision++;
        }
    }

    readonly property int todayCount: (store.revision, store.todayIso, store.counts().today)

    Binding { target: Tokens; property: "animationsEnabled"; value: Plasmoid.configuration.animations }
    Binding { target: Tokens; property: "sidebarWidth"; value: Plasmoid.configuration.sidebarWidth }

    Plasmoid.icon: "view-task"   // only Plasma's own UI (widget explorer) shows this
    toolTipMainText: i18n("Todo")
    toolTipSubText: todayCount > 0 ? i18np("%1 reminder due today", "%1 reminders due today", todayCount)
                                   : i18n("Nothing due today")

    // Plasma never creates a compact representation for a widget without a full
    // one, so the panel icon *is* the full representation, shown inline in the
    // panel. There is no Plasma popup; the sidebar is our own window below.
    preferredRepresentation: fullRepresentation
    fullRepresentation: CompactRepresentation {
        open: root.sidebarOpen
        showArrow: Plasmoid.configuration.showArrow
        badge: Plasmoid.configuration.showBadge ? root.todayCount : 0
        onToggled: root.toggleSidebar()
    }

    // Global shortcut (set in the widget's settings → Keyboard Shortcuts).
    Connections {
        target: Plasmoid
        function onActivated() { root.toggleSidebar() }
    }

    Loader {
        id: sidebarLoader
        onLoaded: item.open = Qt.binding(() => root.sidebarOpen)
    }

    // The Qt screen that holds this widget's panel. Layer-shell surfaces are bound
    // to an output when first shown, so this must be set before the sidebar opens.
    function panelScreen() {
        const g = root.screenGeometry;
        if (g.width <= 0)   // not in a containment (e.g. plasmawindowed): let the compositor pick
            return null;
        const screens = Qt.application.screens;
        for (let i = 0; i < screens.length; ++i) {
            if (screens[i].virtualX === g.x && screens[i].virtualY === g.y)
                return screens[i];
        }
        return null;
    }

    Connections {
        target: sidebarLoader.item
        function onCloseRequested(byFocusLoss) {
            if (byFocusLoss)
                root.closedByFocusAt = Date.now();
            root.sidebarOpen = false;
        }
    }
}
