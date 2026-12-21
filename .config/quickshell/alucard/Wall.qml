import QtQuick

Rectangle {
    required property var stateModel
    color: stateModel.base
    Image {
        anchors.fill: parent
        asynchronous: true
        cache: false
        fillMode: Image.PreserveAspectCrop
        source: "art/" + parent.stateModel.theme + ".jpg"
    }
}
