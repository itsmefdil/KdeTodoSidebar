import QtQuick

// X11 fallback: a frameless, always-on-top tool window placed on the right edge.
// Spike only: it covers the full screen height, panels included.
SidebarWindowBase {
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    x: screen ? screen.virtualX + screen.width - width : 0
    y: screen ? screen.virtualY : 0
    height: screen ? screen.height : 600
}
