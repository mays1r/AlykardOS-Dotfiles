import QtQuick

Rectangle {
    id: card
    required property var ui
    width: 468
    height: content.height+48
    color: ui.panel
    border.color: ui.line
    Rectangle { width: parent.width; height: 2; color: card.ui.accent }
    Column {
        id: content
        x: 24; y: 24
        width: parent.width-48
        spacing: 13
        Row {
            spacing: 10
            Text {
                width: content.width-104
                text: "Alucard OS"
                font.family: "DejaVu Serif"
                font.pixelSize: 28
                font.letterSpacing: 1.4
                color: card.ui.ink
            }
            Action { ui: card.ui; width: 52; label: card.ui.ru ? "EN" : "RU"
                onInvoked: {card.ui.ru=!card.ui.ru; card.ui.save()} }
            Action { ui: card.ui; width: 32; label: "×"; onInvoked: card.ui.page="" }
        }
        Text {
            text: card.ui.mark+"    " + "Майсир" + "    /    NIRI    /    "+card.ui.gpu
            color: card.ui.accent; font.letterSpacing: 1.5; font.pixelSize: 11
        }
        Rectangle { width: parent.width; height: 1; color: card.ui.line }
        Column {
            width: parent.width
            spacing: 8
            visible: card.ui.page==="start"
            Repeater {
                model: [["term","Терминал","Terminal"],["files","Файлы","Files"],["web","Репозиторий","Repository"],["settings","Настройки","Settings"],["logout","Выйти","Log out"],["power","Выключить…","Shut down…"]]
                Action {
                    required property var modelData
                    ui: card.ui; width: content.width
                    label: (modelData[0]==="term" ? card.ui.mark+"   " : "") + card.ui.tr(modelData[1],modelData[2])
                    onInvoked: { card.ui.page=""; card.ui.run(modelData[0]) }
                }
            }
        }
        Column {
            visible: card.ui.page==="power"
            spacing: 12
            Text { color: card.ui.ink; text: card.ui.tr("Выключить компьютер? Сохрани работу.","Shut down the computer? Save your work.") }
            Action { ui: card.ui; width: content.width; label: card.ui.tr("Отмена","Cancel"); onInvoked: card.ui.page="" }
            Action { ui: card.ui; width: content.width; selected: true; label: card.ui.tr("Выключить компьютер","Shut down"); onInvoked: card.ui.run("shutdown") }
        }
        Column {
            visible: card.ui.page==="settings"
            width: parent.width; spacing: 11
            Text { text: card.ui.tr("Тема","Theme"); color: card.ui.dim; font.pixelSize: 13 }
            Row {
                spacing: 6
                Repeater {
                    model: ["blood","eclipse","steel"]
                    Action {
                        required property string modelData
                        required property int index
                        ui: card.ui
                        width: (content.width-12)/3; height: 58
                        label: card.ui.names[modelData]
                        selected: card.ui.theme===modelData
                        Rectangle {
                            anchors.bottom: parent.bottom; height: 4; width: parent.width
                            color: card.ui.palette[parent.modelData][2]
                        }
                        onInvoked: card.ui.choose(modelData)
                    }
                }
            }
            Text { text: card.ui.tr("Положение панели","Panel edge"); color: card.ui.dim; font.pixelSize: 13 }
            Row {
                spacing: 6
                Repeater {
                    model: ["top","bottom","left","right"]
                    Action {
                        required property string modelData
                        required property int index
                        ui: card.ui
                        width: (content.width-18)/4
                        label: ["↑","↓","←","→"][index]
                        selected: card.ui.edge===modelData
                        onInvoked: { card.ui.edge=modelData; card.ui.save() }
                    }
                }
            }
            Repeater {
                model: [["reduced","Меньше движения","Reduced motion"],["wifi","Wi-Fi при входе","Reconnect saved Wi-Fi"],["btOff","Отключать Bluetooth при входе","Bluetooth off at login"]]
                Row {
                    required property var modelData
                    Text {
                        width: content.width-82; height: 34; font.pixelSize: 14
                        text: card.ui.tr(parent.modelData[1],parent.modelData[2])
                        color: card.ui.ink; verticalAlignment: Text.AlignVCenter
                    }
                    Action {
                        ui: card.ui; height: 34; width: 82
                        property string keyName: parent.modelData[0]
                        selected: card.ui[keyName]
                        label: selected ? card.ui.tr("Да","On") : card.ui.tr("Нет","Off")
                        onInvoked: { card.ui[keyName]=!card.ui[keyName];card.ui.save() }
                    }
                }
            }
            Row {
                spacing: 6
                Action { ui: card.ui; width: (content.width-6)/2; label: card.ui.tr("Проверить Нимб","Test Halo"); onInvoked: card.ui.run("demo") }
                Action { ui: card.ui; width: (content.width-6)/2; label: card.ui.tr("Обновить","Update"); onInvoked: card.ui.run("update") }
            }
            Text {
                visible: text!==""
                width: parent.width; text: card.ui.status; wrapMode: Text.Wrap
                textFormat: Text.PlainText; font.pixelSize: 12; color: card.ui.dim
            }
        }
    }
}
