import QtQuick

Rectangle {
    id: box
    required property var ui
    property string label
    property bool selected: false
    property bool strong: false
    signal invoked()
    height: 38
    color: selected ? ui.wine : mouse.containsMouse ? ui.line : ui.base
    radius: 7
    border.width: 0
    Behavior on color { enabled: box.ui.motion; ColorAnimation { duration: 120 } }
    Text {
        anchors.centerIn: parent
        width: parent.width-8
        text: box.label
        color: box.selected || box.strong ? "#fff5ef" : box.ui.ink
        font.family: "DejaVu Sans"
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        textFormat: Text.PlainText
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: box.invoked()
    }
}
