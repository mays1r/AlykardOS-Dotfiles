import QtQuick

Rectangle {
    id: curtain
    required property var ui
    required property string eventName
    color: ui.base
    Wall { anchors.fill: parent; stateModel: curtain.ui; opacity: 0.54 }
    Column {
        id: emblem
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(14, (parent.width*0.55-width)/2)
        spacing: 16
        Crest {
            anchors.horizontalCenter: parent.horizontalCenter
            ui: curtain.ui
            width: 76; height: 76
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: curtain.ui.titleName.toUpperCase()
            font.family: "DejaVu Serif"
            font.pixelSize: 40
            font.letterSpacing: 6
            color: curtain.ui.ink
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 260; height: 2; color: curtain.ui.accent
            transform: Scale {
                origin.x: 130
                xScale: curtain.ui.motion ? 0 : 1
                NumberAnimation on xScale {
                    running: curtain.ui.motion
                    from: curtain.eventName==="login" ? 0 : 1
                    to: curtain.eventName==="login" ? 1 : 0
                    duration: 680; easing.type: Easing.InOutCubic
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            color: curtain.ui.ink; font.pixelSize: 14; font.letterSpacing: 1.2
            text: "Alucard OS   /   " + (curtain.eventName==="login" ? curtain.ui.tr("Вход","Signing in") :
                curtain.eventName==="logout" ? curtain.ui.tr("Выход","Signing out") : curtain.ui.tr("Выключение","Shutting down"))
        }
        NumberAnimation on opacity {
            running: curtain.ui.motion
            from: 0; to: 1; duration: 220
        }
    }
}
