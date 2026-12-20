import QtQuick
import QtQuick.Controls

Item {
    id: bar
    required property int edge
    required property bool russian
    required property date now
    signal rotatePanel()
    signal switchLanguage()
    signal launch()
    readonly property bool vertical: edge === 1 || edge === 3
    readonly property bool compact: (vertical ? height : width) < 520
    readonly property color ivory: "#f6ebd9"
    readonly property color accent: "#a43951"
    readonly property var locale: Qt.locale(russian ? "ru_RU" : "en_GB")
    readonly property var sides: russian ? ["верх", "справа", "низ", "слева"] : ["top", "right", "bottom", "left"]

    component Key: Rectangle {
        id: key
        property string label
        property string hint
        property bool primary: false
        signal activated()
        width: 36
        height: 32
        radius: 6
        color: mouse.containsMouse ? bar.accent : primary ? "#762438" : "#2b272e"
        Text {
            anchors.centerIn: parent
            text: key.label
            color: bar.ivory
            font.pixelSize: key.primary ? 16 : 12
            font.family: key.primary ? "serif" : "sans-serif"
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.activated()
        }
        ToolTip.visible: mouse.containsMouse
        ToolTip.delay: 450
        ToolTip.text: hint
    }

    Key {
        x: 8
        y: 6
        width: bar.vertical || bar.compact ? 36 : 114
        primary: true
        label: bar.vertical || bar.compact ? "✦" : "✦  Alykard"
        hint: bar.russian ? "Приложения" : "Applications"
        onActivated: bar.launch()
    }
    Text {
        anchors.centerIn: parent
        horizontalAlignment: Text.AlignHCenter
        color: bar.ivory
        font.pixelSize: 16
        font.family: "monospace"
        text: Qt.formatDateTime(bar.now, bar.vertical ? "HH\nmm" : "HH:mm")
    }
    Text {
        visible: !bar.compact && !bar.vertical
        anchors.right: actions.left
        anchors.rightMargin: 16
        anchors.verticalCenter: parent.verticalCenter
        color: "#e2b8bf"
        text: bar.now.toLocaleDateString(bar.locale, "ddd, dd MMM")
        font.pixelSize: 14
    }
    Grid {
        id: actions
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 8
        anchors.bottomMargin: 6
        columns: bar.vertical ? 1 : 2
        spacing: 6
        Key {
            label: bar.russian ? "RU" : "EN"
            hint: bar.russian ? "Переключить на английский" : "Switch to Russian"
            onActivated: bar.switchLanguage()
        }
        Key {
            label: ["→", "↓", "←", "↑"][bar.edge]
            hint: (bar.russian ? "Переместить панель — " : "Move panel — ") + bar.sides[(bar.edge + 1) % 4]
            onActivated: bar.rotatePanel()
        }
    }
}
