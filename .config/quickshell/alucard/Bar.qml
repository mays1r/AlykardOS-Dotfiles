import QtQuick

Rectangle {
    id: bar
    required property var ui
    color: ui.base
    property bool tall: ui.vertical
    border.color: ui.line
    Grid {
        x: 7; y: 7
        columns: bar.tall ? 1 : 5
        spacing: 6
        Action {
            ui: bar.ui
            width: bar.tall || bar.width<920 ? 38 : 144
            height: 36
            selected: true
            label: width<50 ? "" : "     Alucard OS"
            Crest { ui: bar.ui; tint: bar.ui.ink; width: 20; height: 20; x: parent.width<50 ? 9 : 12; y: 8 }
            onInvoked: bar.ui.toggle("start")
        }
        Repeater {
            model: 4
            Action {
                required property int index
                ui: bar.ui
                height: 36; width: bar.tall ? 38 : 32
                label: (bar.ui.theme==="blood" ? ["I","II","III","IV"] : bar.ui.theme==="steel" ? ["01","02","03","04"] : ["Ⅰ","Ⅱ","Ⅲ","Ⅳ"])[index]
                selected: bar.ui.workspace===index+1
                onInvoked: bar.ui.run("desk"+(index+1))
            }
        }
    }
    Grid {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 7
        columns: bar.tall ? 1 : 3
        spacing: 6
        Action { ui: bar.ui; width: 38; height: 36; onInvoked: bar.ui.run("term")
            Crest { ui: bar.ui; width: 21; height: 21; kind: "term"; anchors.centerIn: parent }
        }
        Action { ui: bar.ui; width: 38; height: 36; label: bar.ui.theme==="blood" ? "☾" : bar.ui.theme==="steel" ? "❄" : "☀"; onInvoked: bar.ui.run("demo") }
        Action { ui: bar.ui; width: bar.tall || bar.width<920 ? 38 : 120; height: 36
            label: width<50 ? "⚙" : bar.ui.tr("Настройки","Settings")
            onInvoked: bar.ui.toggle("settings") }
    }
    Halo {
        visible: !bar.tall && bar.width>=550
        anchors.centerIn: parent
        width: Math.max(0,Math.min(376,bar.width-(bar.width<920 ? 408 : 660)))
        ui: bar.ui
    }
}
