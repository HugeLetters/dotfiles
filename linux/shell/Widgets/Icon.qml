import QtQuick
import qs.Common
import "Glyphs.js" as Glyphs

// A Material Symbols icon by name. Only the names in Glyphs.js exist;
// add more with scripts/build-icons.py.
Text {
    property string icon
    property bool filled: false
    property real size: Theme.iconSize

    text: Glyphs.map[icon] ?? ""
    color: Theme.fg
    font.family: Theme.iconFamily
    font.pixelSize: size
    font.variableAxes: ({ "FILL": filled ? 1 : 0 })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
}
