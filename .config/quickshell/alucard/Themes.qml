import QtQuick

Row {
    id: strip
    required property var ui
    spacing: 9
    Repeater {
        model: ["blood","eclipse","steel"]
        Rectangle {
            id: tile
            required property string modelData
            readonly property bool chosen: strip.ui.theme===modelData
            readonly property color tone: strip.ui.palette[modelData][2]
            width: (strip.width-18)/3
            height: 98
            color: strip.ui.base
            radius: 9
            border.color: chosen || hover.containsMouse ? tone : strip.ui.line
            Image {
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 5 }
                height: 58
                source: "art/"+tile.modelData+".jpg"
                sourceSize.width: 300
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 70
                text: (tile.chosen ? "✓  " : "")+strip.ui.names[tile.modelData]
                color: tile.chosen ? tile.tone : strip.ui.ink
                font.pixelSize: 13
                font.bold: tile.chosen
            }
            MouseArea {
                id: hover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: strip.ui.choose(tile.modelData)
            }
        }
    }
}
