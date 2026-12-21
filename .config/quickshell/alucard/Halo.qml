import QtQuick

Item {
    id: halo
    required property var ui
    property bool expanded: false
    readonly property alias hitArea: hit
    readonly property real compact: Math.min(width,122)
    width: 398
    height: 68
    // Анимируем только фон и содержимое, геометрия поверхности Wayland постоянна.
    Rectangle {
        anchors.fill: parent
        radius: 32
        color: "#09090b"
        border.color: halo.expanded ? halo.ui.accent : halo.ui.line
        transform: Scale {
            origin.x: halo.width/2
            origin.y: 0
            xScale: halo.expanded ? 1 : halo.compact/Math.max(1,halo.width)
            yScale: halo.expanded ? 1 : 36/68
            Behavior on xScale {
                enabled: halo.ui.motion
                NumberAnimation { duration: halo.expanded ? 365 : 235; easing.type: halo.expanded ? Easing.OutBack : Easing.InOutCubic; easing.overshoot: 0.52 }
            }
            Behavior on yScale {
                enabled: halo.ui.motion
                NumberAnimation { duration: 275; easing.type: Easing.OutCubic }
            }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 9; spacing: 12
        opacity: halo.expanded ? 0 : 1
        Behavior on opacity { enabled: halo.ui.motion; NumberAnimation { duration: 95 } }
        Crest { ui: halo.ui; width: 18; height: 18 }
        Text { text: halo.ui.clock; color: halo.ui.ink; font.pixelSize: 14; font.letterSpacing: 1 }
    }
    Row {
        anchors.centerIn: parent
        spacing: 14
        opacity: halo.expanded ? 1 : 0
        Behavior on opacity {
            enabled: halo.ui.motion
            SequentialAnimation {
                PauseAnimation { duration: halo.expanded ? 115 : 0 }
                NumberAnimation { duration: halo.expanded ? 155 : 65 }
            }
        }
        Crest { ui: halo.ui; width: 28; height: 28; anchors.verticalCenter: parent.verticalCenter }
        Column {
            spacing: 3
            width: Math.max(0,halo.width-94)
            Repeater {
                model: [halo.ui.title,halo.ui.detail]
                Text {
                    required property string modelData
                    required property int index
                    width: parent.width
                    text: modelData.replace(/\s+/g," ")
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: index===0 ? halo.ui.ink : halo.ui.dim
                    font.pixelSize: index===0 ? 14 : 13
                    font.bold: index===0
                }
            }
        }
    }
    Connections {
        target: halo.ui
        function onNotice() { halo.expanded=true; closeTimer.restart() }
    }
    Timer { id: closeTimer; interval: 3800; onTriggered: halo.expanded=false }
    MouseArea {
        id: hit
        anchors.horizontalCenter: parent.horizontalCenter
        width: halo.expanded ? halo.width : halo.compact
        height: halo.expanded ? 68 : 36
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (halo.expanded) halo.expanded=false
            else halo.ui.alert(halo.ui.clock,Qt.formatDate(new Date(),"dddd, d MMMM"))
        }
    }
}
