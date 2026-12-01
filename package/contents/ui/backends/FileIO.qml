import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Read and write small text files. QML cannot do file I/O itself, so this runs
// `cat` / `base64 -d` through Plasma's "executable" data engine.
//
// writeText() takes ASCII only (base64 keeps the shell quoting trivial); use
// asciiJson() to turn any object into ASCII-only JSON.
P5Support.DataSource {
    id: io

    engine: "executable"

    property var _callbacks: ({})

    function _quote(s) { return "'" + String(s).replace(/'/g, "'\\''") + "'" }

    function _run(cmd, callback) {
        _callbacks[cmd] = callback;
        connectSource(cmd);
    }

    onNewData: (source, data) => {
        const cb = _callbacks[source];
        delete _callbacks[source];
        disconnectSource(source);
        if (cb)
            cb(data["exit code"] === 0, data["stdout"] || "", (data["stderr"] || "").trim());
    }

    // JSON with every non-ASCII character escaped as \uXXXX: still valid JSON,
    // and safe to pass through base64 and the shell.
    function asciiJson(value) {
        return JSON.stringify(value, null, 2).replace(/[\u007f-￿]/g,
            c => "\\u" + ("0000" + c.charCodeAt(0).toString(16)).slice(-4));
    }

    // callback(ok, errorMessage)
    function writeText(path, asciiText, callback) {
        const cmd = "printf %s " + _quote(Qt.btoa(asciiText)) + " | base64 -d > " + _quote(path);
        _run(cmd, (ok, out, err) => callback(ok, err));
    }

    // callback(ok, text, errorMessage)
    function readText(path, callback) {
        _run("cat -- " + _quote(path), callback);
    }

    // "file:///home/x/a.json" → "/home/x/a.json"
    function localPath(url) {
        const s = String(url);
        return s.startsWith("file://") ? decodeURIComponent(s.slice(7)) : s;
    }
}
