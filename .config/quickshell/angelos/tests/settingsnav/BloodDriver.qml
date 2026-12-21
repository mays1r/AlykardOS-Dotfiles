pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules.settings
import qs.widgets

Scope {
    id: root
    SettingsWindow {
        id: window
        implicitWidth: 1366
        implicitHeight: 768
    }
    function find(node, name) {
        if (node.objectName === name) return node;
        for (const c of node.children) {
            const found = find(c, name);
            if (found) return found;
        }
        return null;
    }
    property bool capturing: false
    function capture() {
        const dir = Quickshell.env("ANGELOS_TEST_SCREENSHOTS");
        if (!dir) return;
        capturing = true;
        const view = root.find(window.contentItem, "blood-view");
        if (!view || !view.grabToImage(r => {
            check("render-blood", r.saveToFile(dir + "/blood.png"));
            capturing = false;
        })) {
            check("grab-blood", false);
            capturing = false;
        }
    }
    function check(label, ok) {
        console.log("TEST "+label+(ok ? " PASS" : " FAIL"));
    }
    Timer {
        interval: 900
        running: Config.ready
        repeat: true
        property int phase: 0
        property string accent: ""
        onTriggered: {
            if (root.capturing) return;
            if (phase === 0) {
                Config.settingsUi.skin = "classic";
                Config.settingsUi.look = "blood";
                SettingsLook.take();
                Shell.openSettings("theme");
            } else if (phase === 1) {
                const page = root.find(window.contentItem, "blood-view");
                root.check("blood-page", page && page.pageReady && page.shownPage === "theme" && !page.angel && SettingsLook.overDesk);
                const choices = page ? page.rowLines.filter(l => l.g && l.g.name === "contours" && l.e && l.e.kind === "choice") : [];
                root.check("five-contours", choices.length === 5);
                accent = String(Theme.accent);
                if (choices.length === 5) {
                    ["blade","arc","native","blade","arc"].forEach((v,i)=>choices[i].e.activated(v));
                }
            } else if (phase === 2) {
                root.capture();
                const u = Config.settingsUi;
                root.check("independent", Halo.contour === "blade" && u.barShape === "arc" && u.windowShape === "native" && u.buttonShape === "blade" && u.popupShape === "arc");
                root.check("same-palette", accent === String(Theme.accent));
            } else if (phase === 3) {
                Config.halo.contour = "native";
                root.check("halo-restored", Halo.skin === Config.halo.skin && Config.settingsUi.barShape === "arc");
                Shell.settingsOpen = false;
            } else if (phase === 4) {
                Config.settingsUi.look = "p5";
                SettingsLook.take();
                Shell.openSettings("theme");
            } else if (phase === 5) {
                const page = root.find(window.contentItem, "p5-view");
                root.check("p5-page", page && page.pageReady && !!page.angel);
                Shell.settingsOpen = false;
            } else {
                Config.settingsUi.look = "win11";
                SettingsLook.take();
                root.check("windowed", !SettingsLook.p5 && !SettingsLook.overDesk);
                console.log("TEST DONE");
                stop();
                Qt.quit();
            }
            phase++;
        }
    }
}
