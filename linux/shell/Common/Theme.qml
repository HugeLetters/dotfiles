pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "Palettes.js" as Palettes

// The one place the shell's look comes from. Widgets read tokens from here and
// never hard-code a colour, font, size or radius, so a theme is one entry in Palettes.js.
// Switch with set(name) or `qs ipc call theme set <name>`; the choice persists.
Singleton {
    id: root

    property string name: "dark"
    readonly property var names: Object.keys(Palettes.themes)
    readonly property var t: Palettes.resolve(name)

    readonly property color bar: t.bar
    readonly property color surface: t.surface
    readonly property color raised: t.raised
    readonly property color hover: t.hover
    readonly property color border: t.border
    readonly property color fg: t.fg
    readonly property color fgMuted: t.fgMuted
    readonly property color accent: t.accent
    readonly property color onAccent: t.onAccent
    readonly property color danger: t.danger
    readonly property color warning: t.warning
    readonly property color success: t.success

    readonly property string fontFamily: t.fontFamily
    readonly property string monoFamily: t.monoFamily
    readonly property int fontSize: t.fontSize
    readonly property int fontSizeSmall: t.fontSizeSmall
    readonly property int fontSizeLarge: t.fontSizeLarge
    readonly property int iconSize: t.iconSize
    readonly property string iconFamily: iconFont.name

    readonly property int radius: t.radius
    readonly property int radiusSmall: t.radiusSmall
    readonly property int radiusLarge: t.radiusLarge
    readonly property int borderWidth: t.borderWidth
    readonly property int spacing: t.spacing
    readonly property int padding: t.padding
    readonly property int barHeight: t.barHeight
    readonly property int panelWidth: t.panelWidth

    readonly property int durFast: t.durFast
    readonly property int durNormal: t.durNormal
    readonly property int durSlide: t.durSlide

    // Returns false for an unknown name and leaves the theme as it was.
    function set(newName: string): bool {
        if (!(newName in Palettes.themes))
            return false;
        name = newName;
        saved.setText(newName + "\n");
        return true;
    }

    FontLoader {
        id: iconFont
        source: Qt.resolvedUrl("../assets/fonts/MaterialSymbolsRounded-subset.ttf")
    }

    FileView {
        id: saved
        path: Quickshell.statePath("theme")
        printErrors: false
        onLoaded: {
            const n = text().trim();
            if (n in Palettes.themes)
                root.name = n;
        }
    }
}
