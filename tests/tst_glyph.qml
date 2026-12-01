import QtQuick
import QtTest
import "../package/contents/ui/controls"
import "../package/contents/ui/theme/Icons.js" as Icons

// Every bundled icon must parse and render in the color it is given.
Item {
    width: 64
    height: 64

    Glyph { id: glyph; width: 32; height: 32; color: "#ff0000" }

    TestCase {
        name: "Glyph"
        when: windowShown

        function test_everyIconRenders() {
            const names = Object.keys(Icons.icons);
            verify(names.length > 0);
            for (const n of names) {
                glyph.name = n;
                tryCompare(glyph, "status", Image.Ready, 2000, n);
                const img = grabImage(glyph);
                let colored = 0;
                for (let x = 0; x < 32; x++)
                    for (let y = 0; y < 32; y++)
                        if (img.red(x, y) > 200 && img.green(x, y) < 60 && img.alpha(x, y) > 200) colored++;
                verify(colored > 10, n + " drew in the requested color");
            }
        }

        function test_unknownIconIsEmpty() {
            ignoreWarning(/unknown icon/);
            compare(Icons.url("no-such-icon", "red"), "");
        }
    }
}
