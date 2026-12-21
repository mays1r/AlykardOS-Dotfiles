import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

ShellRoot {
    id: root
    readonly property string helper: Quickshell.env("ALUCARD_ROOT") + "/services/session.py"
    readonly property bool testing: Quickshell.env("ALUCARD_CHECK") === "1"
    property string scene: ""
    function transition(kind) {
        if (scene!=="") return
        ui.page=""
        scene=kind
        finish.restart()
    }
    Timer {
        id: finish
        interval: root.testing ? 280 : ui.motion ? 920 : 260
        onTriggered: {
            if (!root.testing && root.scene!=="login" && (persist.running || writer.running)) { restart(); return }
            const kind=root.scene
            root.scene=""
            if (root.testing || kind==="login") return
            endSession.command=kind==="shutdown" ? ["systemctl","poweroff"] : ["niri","msg","action","quit"]
            endSession.running=true
        }
    }
    Process {
        id: endSession
        onExited: code => {
            if (code!==0) ui.alert("Alucard OS",ui.tr("Действие отменено или недоступно","Cancelled or unavailable"))
        }
    }
    Timer {
        running: root.testing
        interval: 450
        property int phase: 0
        repeat: true
        onTriggered: {
            if (phase===0) {
                ui.run("demo")
                root.transition("login")
            } else if (phase===1) {
                ui.restore({theme:"steel",edge:"left",reduced:true})
                root.transition("logout")
            } else if (phase===2) {
                ui.restore({theme:"eclipse",edge:"bottom",ru:false})
                root.transition("shutdown")
            } else if (phase===3) ui.page="settings"
            else if (phase===4) ui.page="themes"
            else if (phase===5) ui.page="power"
            else {
                if (ui.theme==="eclipse" && ui.edge==="bottom" && !ui.motion && ui.title==="Alucard OS")
                    console.log("Alucard UI OK")
                Qt.quit()
            }
            phase++
        }
    }
    StateModel {
        id: ui
        onSave: persist.restart()
        onRun: action => {
            if (action==="settings" || action==="start") toggle(action)
            else if (action==="demo") alert("Alucard OS", tr("Нимб · Уведомления", "Halo · Notifications"))
            else if (action==="update" && !updater.running) {
                status=tr("Идёт обновление…","Updating…")
                updater.running=true
            } else if (action==="term") Quickshell.execDetached(["alucard","term"])
            else if (action==="files") Quickshell.execDetached(["xdg-open",Quickshell.env("HOME")])
            else if (action==="web") Quickshell.execDetached(["xdg-open","https://github.com/mays1r/AlykardOS-Dotfiles/tree/alucard-os"])
            else if (action==="power") page="power"
            else if (action==="logout" || action==="shutdown") root.transition(action)
            else if (/^desk[1-4]$/.test(action)) Quickshell.execDetached(["niri","msg","action","focus-workspace",action.slice(-1)])
        }
    }
    SystemClock { id: timepiece; precision: SystemClock.Minutes }
    Binding { target: ui; property: "clock"; value: Qt.formatTime(timepiece.date,"HH:mm") }
    Process {
        running: !root.testing
        command: ["python3",root.helper,"read"]
        stdout: StdioCollector { onStreamFinished: { if (text.trim()) { ui.restore(JSON.parse(text)); root.transition("login") } } }
    }
    // Запись нескольких изменений одним вызовом.
    Timer {
        id: persist
        interval: 180
        onTriggered: {
            if (writer.running) { restart(); return }
            writer.command=["python3",root.helper,"save",JSON.stringify(ui.snapshot())]
            writer.running=true
        }
    }
    Process {
        id: writer
        onExited: code => { if (code!==0) ui.status=ui.tr("Не удалось сохранить настройки","Settings could not be saved") }
    }
    Process {
        id: updater
        command: ["alucard","update"]
        stderr: StdioCollector { id: errors }
        onExited: code => ui.status=code===0 ? ui.tr("Готово. Войди в сеанс заново.","Updated. Sign out and back in.") : errors.text.trim().slice(-180) || "Update failed"
    }
    Process {
        running: !root.testing
        command: ["niri","msg","--json","event-stream"]
        stdout: SplitParser {
            onRead: line => {
                let e
                try { e=JSON.parse(line) } catch (_) { return }
                if (e.WorkspacesChanged || e.WorkspaceActivated) refresh.restart()
                if (e.WindowsChanged || e.WindowOpenedOrChanged || e.WindowClosed || e.WindowFocusChanged) gameCheck.restart()
            }
        }
    }
    Timer { id: refresh; interval: 55; onTriggered: if (!workspaceQuery.running) workspaceQuery.running=true }
    Process {
        id: workspaceQuery
        command: ["niri","msg","--json","workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim()) return
                const desk = JSON.parse(text).find(w=>w.is_focused)
                if (desk) ui.workspace=desk.idx
            }
        }
    }
    Timer { id: gameCheck; interval: 200; onTriggered: if (!focused.running) focused.running=true }
    Process {
        id: focused
        command: ["niri","msg","--json","focused-window"]
        stdout: StdioCollector {
            onStreamFinished: {
                const w=JSON.parse(text.trim() || "null")
                ui.gaming=!!w && /^(steam_app_|gamescope|minecraft)/i.test(w.app_id || "")
            }
        }
    }
    IpcHandler {
        target: "alucard"
        function logout(): void { ui.run("logout") }
        function start(): void { ui.toggle("start") }
        function themes(): void { ui.toggle("themes") }
        function settings(): void { ui.toggle("settings") }
        function demo(): void { ui.run("demo") }
        function theme(name: string): void { ui.choose(name) }
    }
    NotificationServer {
        bodySupported: true
        onNotification: n => ui.alert(n.summary || n.appName, n.body || n.appName)
    }
    Variants {
        model: Quickshell.screens
        delegate: Scope {
            id: output
            required property var modelData
            PanelWindow {
                screen: output.modelData
                visible: root.scene!==""
                anchors { top: true; bottom: true; left: true; right: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                color: root.modelState.base
                Loader {
                    anchors.fill: parent
                    active: root.scene!==""
                    sourceComponent: Curtain { ui: root.modelState; eventName: root.scene }
                }
            }
            PanelWindow {
                screen: output.modelData
                WlrLayershell.layer: WlrLayer.Background
                exclusionMode: ExclusionMode.Ignore
                anchors { top: true; bottom: true; left: true; right: true }
                Wall { anchors.fill: parent; stateModel: ui }
            }
            PanelWindow {
                screen: output.modelData
                anchors {
                    top: ui.edge!=="bottom"
                    bottom: ui.edge!=="top"
                    left: ui.edge!=="right"
                    right: ui.edge!=="left"
                }
                implicitWidth: 52
                implicitHeight: 50
                exclusiveZone: ui.vertical ? 52 : 50
                Bar { anchors.fill: parent; ui: root.modelState }
            }
            PanelWindow {
                screen: output.modelData
                visible: true
                color: "transparent"
                anchors.top: true
                WlrLayershell.layer: WlrLayer.Top
                implicitWidth: Math.min(410,output.modelData.width-60)
                implicitHeight: 82
                exclusionMode: ExclusionMode.Ignore
                mask: Region { item: island.hitArea }
                Halo { id: island; anchors.horizontalCenter: parent.horizontalCenter; y: 7; width: parent.width-12; ui: root.modelState }
            }
        }
    }
    readonly property var modelState: ui
    PanelWindow {
        visible: ui.page!==""
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand
        anchors { top: true; bottom: true; left: true; right: true }
        MouseArea { anchors.fill: parent; onClicked: ui.page="" }
        Loader {
            active: ui.page!==""
            anchors.centerIn: parent
            focus: true
            Keys.onEscapePressed: ui.page=""
            sourceComponent: Menu {
                ui: root.modelState
                width: 468
            }
        }
    }
}
