import QtQuick

QtObject {
    id: model
    property string theme: "blood"
    property string edge: "top"
    property bool reduced: false
    property bool wifi: true
    property bool btOff: true
    property bool ru: true
    property bool gaming: false
    property string gpu: "Auto"
    property string page: ""
    property string title: ""
    property string detail: ""
    property string clock: "23:48"
    property string status: ""
    property int workspace: 1
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property bool motion: !reduced && !gaming
    readonly property var palette: ({
        blood:   ["#10090e","#1e0f16","#ff5663","#8e1126","#4c1e2a","#f4ede4"],
        steel:   ["#0a0d14","#151b25","#c2cfde","#5c162b","#303c50","#ecf1fc"],
        eclipse: ["#120c0b","#251612","#efa86a","#a5261c","#573227","#fff0de"]
    })
    readonly property var colors: palette[theme] || palette.blood
    readonly property color base: colors[0]
    readonly property color panel: colors[1]
    readonly property color accent: colors[2]
    readonly property color wine: colors[3]
    readonly property color line: colors[4]
    readonly property color ink: colors[5]
    readonly property color dim: "#ada5aa"
    signal save()
    signal run(string action)
    signal notice()
    function tr(a, b) { return ru ? a : b }
    function toggle(name) { page = page === name ? "" : name }
    function choose(name) {
        if (!Object.keys(palette).includes(name)) return
        theme = name
        save()
    }
    function alert(a,b) {
        title = a
        detail = b
        notice()
    }
    function snapshot() {
        return {theme,edge,reduced,wifi,btOff,ru}
    }
    function restore(obj) {
        if (Object.keys(palette).includes(obj.theme)) theme = obj.theme
        if (["top","bottom","left","right"].includes(obj.edge)) edge = obj.edge
        for (const key of ["ru","reduced","wifi","btOff"])
            if (typeof obj[key] === "boolean") model[key] = obj[key]
        gpu = obj.gpu || "Auto"
    }
}
