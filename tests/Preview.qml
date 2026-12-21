import QtQuick
import QtQuick.Window
import "../.config/quickshell/alucard" as Desk

Window {
    id: window
    visible: true
    width: 1280; height: 768
    Desk.StateModel { id: modelState; page: "settings"; gpu: "Intel UHD"; ru: false }
    Item {
        id: frame
        anchors.fill: parent
        Desk.Wall { anchors.fill: parent; stateModel: modelState }
        Desk.Bar { width: parent.width; height: 50; ui: modelState }
        Desk.Halo { y: 7; width: 398; anchors.horizontalCenter: parent.horizontalCenter; ui: modelState }
        Desk.Menu { x: 36; anchors.verticalCenter: parent.verticalCenter; width: 470; ui: modelState }
    }
    property int current: 0
    Timer {
        interval: 850; running: true; repeat: true
        onTriggered: {
            stop()
            frame.grabToImage(function(result){
                if (!result.saveToFile("docs/"+modelState.theme+".png")) throw Error("Screenshot failed")
                if (++window.current===3) { Qt.quit();return }
                modelState.choose(["blood","steel","eclipse"][window.current])
                modelState.alert("Alucard OS","Halo · Notifications")
                snapshots.restart()
            })
        }
        id: snapshots
    }
}
