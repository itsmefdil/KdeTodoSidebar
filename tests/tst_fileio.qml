import QtQuick
import QtTest
import "../package/contents/ui/backends"

TestCase {
    name: "FileIO"

    FileIO { id: io }

    readonly property string dir: "/tmp/kdetodosidebar-test-" + Date.now()

    function cleanupTestCase() {
        let done = false;
        io._run("rm -f -- " + io._quote(dir) + "*", () => { done = true; });
        tryVerify(() => done, 5000);
    }

    function test_roundTrip() {
        const path = dir + "-it's \"quoted\".json";
        const value = { title: "ünïcödé 🚀 — 'quotes' $HOME `x`", notes: "a\nb" };
        let written = null, read = null;
        io.writeText(path, io.asciiJson(value), ok => { written = ok; });
        tryVerify(() => written !== null, 5000);
        verify(written);
        io.readText(path, (ok, text) => { read = ok ? JSON.parse(text) : false; });
        tryVerify(() => read !== null, 5000);
        compare(read.title, value.title);
        compare(read.notes, value.notes);
    }

    function test_readMissing() {
        let result = null;
        io.readText(dir + "/does-not-exist.json", (ok, text, err) => { result = { ok: ok, err: err }; });
        tryVerify(() => result !== null, 5000);
        verify(!result.ok);
        verify(result.err.length > 0);
    }

    function test_localPath() {
        compare(io.localPath("file:///home/a/my%20file.json"), "/home/a/my file.json");
        compare(io.localPath("/tmp/x.json"), "/tmp/x.json");
    }
}
