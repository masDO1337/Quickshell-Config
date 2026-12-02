import Quickshell
import QtQuick
import QtQuick.Layouts
import "../PopupWindows"
import qs.services as Services
import qs.Common.UI as UI

Item {
    id: root
    Layout.fillHeight: true
    Layout.preferredWidth: row.implicitWidth

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 4

        Repeater {
            model: Services.ServerStatus.servers.length

            Item {
                id: serverItem
                
                required property int index
                property var modelData: Services.ServerStatus.servers[index]
                property var online: modelData.mc.online

                Layout.fillHeight: true
                Layout.preferredWidth: serverButton.implicitWidth

                UI.Button {
                    id: serverButton
                    anchors.centerIn: parent
                    source: serverItem.online ? Qt.resolvedUrl(Quickshell.shellPath("Icons/server-green.svg")) : serverItem.modelData.serverOn ? Qt.resolvedUrl(Quickshell.shellPath("Icons/server-white.svg")) : Qt.resolvedUrl(Quickshell.shellPath("Icons/server.svg"))
                    text: serverItem.online ? `${serverItem.modelData.mc.players.online} / ${serverItem.modelData.mc.players.max}` : ""
                    textColor: "#AEF3A6"
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onClicked: (event) => {
                        if (event.button == Qt.LeftButton) {
                            serverStatus.toggle()
                        } else if (event.button == Qt.RightButton) {
                            Services.ServerStatus.check(serverItem.index, true)
                        } else if (event.button == Qt.MiddleButton) {
                            Services.ServerStatus.addServer()
                        }
                    }
                }

                ServerStatusPanel {
                    id: serverStatus
                    parentItem: serverItem
                    index: serverItem.index
                    modelData: serverItem.modelData
                }
            }
        }

        UI.Button {
            id: add
            visible: Services.ServerStatus.servers.length == 0
            source: add.mouse.containsMouse ? Qt.resolvedUrl(Quickshell.shellPath("Icons/plus-white.svg")) : Qt.resolvedUrl(Quickshell.shellPath("Icons/plus.svg"))
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (event) => {
                if (event.button == Qt.LeftButton) {
                    Services.ServerStatus.addServer()
                } else if (event.button == Qt.RightButton) {
                    Services.ServerStatus.check()
                }
            }
        }
    }
}