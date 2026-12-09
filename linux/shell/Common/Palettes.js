// Every colour, font, size, radius and duration the shell draws with.
// A theme lists only what differs from `base`; Theme.qml merges the two.
// Themes from #2 (Persona 5) go here as new entries.
.pragma library

var base = {
    // colours
    bar: "#141416",
    surface: "#1b1b1f",
    raised: "#26262b",
    hover: "#323238",
    border: "#3a3a42",
    fg: "#ececf1",
    fgMuted: "#9a9aa6",
    accent: "#8ab4f8",
    onAccent: "#0b1220",
    danger: "#f28b82",
    warning: "#fdd663",
    success: "#81c995",

    // type
    fontFamily: "Ubuntu Sans",
    monoFamily: "Ubuntu Sans Mono",
    fontSize: 13,
    fontSizeSmall: 11,
    fontSizeLarge: 15,
    iconSize: 17,

    // shape and layout
    radius: 10,
    radiusSmall: 6,
    radiusLarge: 16,
    borderWidth: 1,
    spacing: 8,
    padding: 12,
    barHeight: 30,
    panelWidth: 380,

    // motion: keep it short and cheap (60 Hz iGPU); 0 turns animation off
    durFast: 90,
    durNormal: 150,
    durSlide: 200
};

var themes = {
    dark: {},
    light: {
        bar: "#f4f2ec",
        surface: "#fbfaf7",
        raised: "#efede6",
        hover: "#e2dfd6",
        border: "#d1cec4",
        fg: "#1b1b1f",
        fgMuted: "#5f5f6a",
        accent: "#1a5fd0",
        onAccent: "#ffffff",
        danger: "#c5221f",
        warning: "#a35a00",
        success: "#188038"
    }
};

function resolve(name) {
    var out = {};
    for (var k in base)
        out[k] = base[k];
    var t = themes[name] || {};
    for (var j in t)
        out[j] = t[j];
    return out;
}
