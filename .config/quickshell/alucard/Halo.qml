import QtQuick

Item {
    id: halo
    required property var ui
    property bool expanded: false
    property bool live: true
    width: 376
    height: 46
    // Не меняем геометрию окна при переходах. Надписи не растягиваются.
    Rectangle {
        anchors.fill: parent
        color: halo.ui.panel
        border.color: halo.expanded ? halo.ui.accent : halo.ui.line
        radius: 23
        transform: Scale {
            origin.x: halo.width/2
            origin.y: halo.height/2
            xScale: halo.expanded ? 1 : Math.min(1,144/Math.max(1,halo.width))
            yScale: halo.expanded ? 1 : 0.70
            Behavior on xScale {
                enabled: halo.ui.motion
                NumberAnimation { duration: halo.expanded ? 435 : 290; easing.type: halo.expanded ? Easing.OutBack : Easing.InOutCubic; easing.overshoot: 0.87 }
            }
            Behavior on yScale {
                enabled: halo.ui.motion
                NumberAnimation { duration: 330; easing.type: Easing.OutCubic }
            }
        }
    }
    Text {
        anchors.centerIn: parent
        text: halo.ui.mark+"    " + halo.ui.clock + "    ✦"
        color: halo.ui.ink
        font.pixelSize: 14
        opacity: halo.expanded ? 0 : 1
        Behavior on opacity { enabled: halo.ui.motion; NumberAnimation { duration: 110 } }
    }
    Row {
        anchors.centerIn: parent
        spacing: 12
        opacity: halo.expanded ? 1 : 0
        Behavior on opacity {
            enabled: halo.ui.motion
            SequentialAnimation {
                PauseAnimation { duration: halo.expanded ? 105 : 0 }
                NumberAnimation { duration: halo.expanded ? 160 : 65 }
            }
        }
        Crest { ui: halo.ui; width: 25; height: 25; anchors.verticalCenter: parent.verticalCenter }
        Column {
            width: Math.max(0,halo.width-86)
            Repeater {
                model: [halo.ui.title,halo.ui.detail]
                Text {
                    required property string modelData
                    required property int index
                    width: parent.width
                    text: modelData
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: index===0 ? halo.ui.ink : halo.ui.dim
                    font.pixelSize: index===0 ? 13 : 12
                    font.bold: index===0
                }
            }
        }
    }
    Connections {
        target: halo.ui
        function onNotice() { halo.expanded = true; if (halo.live) closeTimer.restart() }
    }
    Timer { id: closeTimer; interval: 3800; onTriggered: halo.expanded=false }
    MouseArea {
        anchors.centerIn: parent
        height: parent.height
        width: halo.expanded ? parent.width : Math.min(parent.width,144)
        onClicked: {
            if (halo.expanded) halo.expanded=false
            else halo.ui.alert("Alucard OS", Qt.formatDate(new Date(),"dddd, d MMMM"))
        }
    }
}
