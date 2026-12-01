.pragma library

// Every icon the widget draws, as SVG markup ("C" stands for the color).
// They are drawn by Glyph.qml through a data: URL, never through Kirigami.Icon:
// Kirigami sends even a file path through the icon-theme loader, which probes
// thousands of theme folders before it reads the file (and a plain "search.svg"
// would even resolve to the theme's own search icon).

var icons = {
    "calendar-today": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2\" y=\"3\" width=\"12\" height=\"11\" rx=\"2.5\"/><path d=\"M2 6.5h12M5.5 1.6v2.6M10.5 1.6v2.6\"/></g><rect x=\"5.6\" y=\"8.3\" width=\"4.8\" height=\"3.8\" rx=\"1\" fill=\"C\"/>"],
    "calendar": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><rect x=\"2\" y=\"3\" width=\"12\" height=\"11\" rx=\"2.5\"/><path d=\"M2 6.5h12M5.5 1.6v2.6M10.5 1.6v2.6\"/></g><g fill=\"C\"><circle cx=\"5.2\" cy=\"9.2\" r=\"1\"/><circle cx=\"8\" cy=\"9.2\" r=\"1\"/><circle cx=\"10.8\" cy=\"9.2\" r=\"1\"/><circle cx=\"5.2\" cy=\"11.8\" r=\"1\"/><circle cx=\"8\" cy=\"11.8\" r=\"1\"/></g>"],
    "check": [16, "<path d=\"M3 8.4l3.2 3.1L13 4.6\" fill=\"none\" stroke=\"C\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"],
    "chevron-left": [16, "<path d=\"M10.25 3.25L5.5 8l4.75 4.75\" fill=\"none\" stroke=\"C\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"],
    "chevron-right": [16, "<path d=\"M5.75 3.25L10.5 8l-4.75 4.75\" fill=\"none\" stroke=\"C\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"],
    "clear": [16, "<path fill=\"C\" fill-rule=\"evenodd\" d=\"M8 1.5a6.5 6.5 0 1 1 0 13a6.5 6.5 0 1 1 0-13zM5.6 4.6L4.6 5.6L7 8L4.6 10.4L5.6 11.4L8 9L10.4 11.4L11.4 10.4L9 8L11.4 5.6L10.4 4.6L8 7z\"/>"],
    "edit": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M10.6 2.6a1.7 1.7 0 0 1 2.4 2.4L5.6 12.4 2.5 13.5l1.1-3.1z\"/><path d=\"M9.4 3.8l2.8 2.8\"/></g>"],
    "eye-off": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M6.3 3.6A6.6 6.6 0 0 1 8 3.4c4.1 0 6.5 4.6 6.5 4.6a11 11 0 0 1-1.9 2.4M10.2 11.9a6 6 0 0 1-2.2.7C3.9 12.6 1.5 8 1.5 8a11.3 11.3 0 0 1 2.6-3.1M6.5 6.5a2.1 2.1 0 0 0 3 3M2.2 2.2l11.6 11.6\"/></g>"],
    "eye": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M1.5 8s2.4-4.6 6.5-4.6S14.5 8 14.5 8s-2.4 4.6-6.5 4.6S1.5 8 1.5 8z\"/><circle cx=\"8\" cy=\"8\" r=\"2.1\"/></g>"],
    "info": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"8\" cy=\"8\" r=\"6.2\"/><path d=\"M8 7.3v3.9\"/></g><circle cx=\"8\" cy=\"4.9\" r=\"1\" fill=\"C\"/>"],
    "list": [16, "<g fill=\"C\"><circle cx=\"3\" cy=\"4\" r=\"1.35\"/><circle cx=\"3\" cy=\"8\" r=\"1.35\"/><circle cx=\"3\" cy=\"12\" r=\"1.35\"/></g><path d=\"M6.5 4h7M6.5 8h7M6.5 12h7\" fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"],
    "panel": [24, "<g fill=\"C\" fill-rule=\"evenodd\"> <path d=\"M5 1.5a3 3 0 1 1 0 6a3 3 0 1 1 0-6z M2.95 5L4.5 6.55L7.1 3.75L6.3 3L4.5 4.95L3.75 4.2z\"/> <rect x=\"10.5\" y=\"3.5\" width=\"11.5\" height=\"2\" rx=\"1\"/> <path d=\"M5 9a3 3 0 1 1 0 6a3 3 0 1 1 0-6z M5 10.3a1.7 1.7 0 1 0 0 3.4a1.7 1.7 0 1 0 0-3.4z\"/> <rect x=\"10.5\" y=\"11\" width=\"11.5\" height=\"2\" rx=\"1\"/> <path d=\"M5 16.5a3 3 0 1 1 0 6a3 3 0 1 1 0-6z M5 17.8a1.7 1.7 0 1 0 0 3.4a1.7 1.7 0 1 0 0-3.4z\"/> <rect x=\"10.5\" y=\"18.5\" width=\"7.5\" height=\"2\" rx=\"1\"/> </g>"],
    "plus": [16, "<path d=\"M8 3v10M3 8h10\" fill=\"none\" stroke=\"C\" stroke-width=\"1.9\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"],
    "search": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><circle cx=\"7\" cy=\"7\" r=\"4.6\"/><path d=\"M10.5 10.5l3.3 3.3\"/></g>"],
    "trash": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M2.5 4.2h11M6.2 4.2V2.8a.8.8 0 0 1 .8-.8h2a.8.8 0 0 1 .8.8v1.4\"/><path d=\"M3.8 4.2l.7 8.6a1.4 1.4 0 0 0 1.4 1.2h4.2a1.4 1.4 0 0 0 1.4-1.2l.7-8.6M6.7 7v4.2M9.3 7v4.2\"/></g>"],
    "tray": [16, "<g fill=\"none\" stroke=\"C\" stroke-width=\"1.6\" stroke-linecap=\"round\" stroke-linejoin=\"round\"><path d=\"M2 9.5l1.7-5.6a1.5 1.5 0 0 1 1.4-1.1h5.8a1.5 1.5 0 0 1 1.4 1.1L14 9.5v2.5a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 2 12z\"/><path d=\"M2 9.5h3.3l.9 1.6h3.6l.9-1.6H14\"/></g>"]
};

function hex(v) { return ("0" + Math.round(v * 255).toString(16)).slice(-2) }

// data: URL of icon `name` filled with `c` (a QML color; its alpha becomes opacity).
function url(name, c) {
    const icon = icons[name];
    if (!icon) {
        console.warn("Glyph: unknown icon", name);
        return "";
    }
    const fill = "#" + hex(c.r) + hex(c.g) + hex(c.b);
    const svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ' + icon[0] + " " + icon[0] + '">'
        + '<g opacity="' + c.a + '">' + icon[1].replace(/"C"/g, '"' + fill + '"') + "</g></svg>";
    return "data:image/svg+xml;utf8," + encodeURIComponent(svg);
}
