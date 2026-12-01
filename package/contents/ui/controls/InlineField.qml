import QtQuick
import "../theme"

// Borderless single-line text input with a placeholder, used for in-place
// editing (task titles, the "New Reminder" row, list names).
// Enter commits, Esc reverts to `text` as it was when editing began.
TextInput {
    id: field

    property string placeholder
    property color placeholderColor: Tokens.textSecondary
    signal committed(string text)
    signal cancelled()

    property string _original

    color: Tokens.textColor
    selectionColor: Tokens.accentColor
    selectedTextColor: "white"
    font.pixelSize: Tokens.titleSize
    clip: true
    selectByMouse: true
    verticalAlignment: TextInput.AlignVCenter

    onActiveFocusChanged: {
        if (activeFocus)
            _original = text;
        else if (text !== _original)
            committed(text);
    }
    Keys.onReturnPressed: { _original = text; committed(text); }
    Keys.onEnterPressed: { _original = text; committed(text); }
    Keys.onEscapePressed: event => {
        if (text !== _original) {
            text = _original;
        } else {
            event.accepted = false;   // let Esc close the sidebar
            return;
        }
        cancelled();
        focus = false;
    }

    Text {
        anchors.fill: parent
        verticalAlignment: Text.AlignVCenter
        visible: field.text.length === 0 && !field.preeditText
        text: field.placeholder
        color: field.placeholderColor
        font: field.font
        elide: Text.ElideRight
    }
}
