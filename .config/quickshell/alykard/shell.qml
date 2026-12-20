import QtQuick
import QtCore
import Quickshell

ShellRoot {
    Settings {
        id: prefs
        location: StandardPaths.writableLocation(StandardPaths.GenericConfigLocation) + "/alykard-panel.ini"
        property int edge: 0
        property bool russian: true
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            anchors {
                top: prefs.edge !== 2
                right: prefs.edge !== 3
                bottom: prefs.edge !== 0
                left: prefs.edge !== 1
            }
            implicitWidth: 52
            implicitHeight: 44
            color: "#17161b"
            Bar {
                anchors.fill: parent
                edge: prefs.edge
                russian: prefs.russian
                now: clock.date
                onRotatePanel: { prefs.edge = (prefs.edge + 1) % 4; prefs.sync() }
                onSwitchLanguage: { prefs.russian = !prefs.russian; prefs.sync() }
                onLaunch: Quickshell.execDetached(["fuzzel"])
            }
        }
    }
}
