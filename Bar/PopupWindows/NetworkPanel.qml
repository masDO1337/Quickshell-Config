pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import Quickshell
import Quickshell.Networking
import qs.services as Services
import qs.Common
import qs.Common.UI as UI

Tooltip {
    Item {
        id: root
        anchors.fill: parent
        implicitWidth: Math.max(360, column.implicitWidth)
        implicitHeight: column.implicitHeight

        property WifiDevice device: Services.Network.wifiDevice

        ColumnLayout {
            id: column
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0

            RowLayout {
                Layout.margins: 20
                spacing: 8

                ColumnLayout {
                    spacing: 6

                    Text {
                        text: "Wifi"
                        color: Theme.foreground
                        font.pixelSize: 16
                        font.bold: true
                    }
                    
                    RowLayout {
                        spacing: 4
                        
                        Text {
                            text: "Mode:"
                            color: Theme.foreground
                            font.pixelSize: 12
                        }

                        Text {
                            text: WifiDeviceMode.toString(root.device.mode)
                            color: Theme.muted
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                UI.Button {
                    source: Qt.resolvedUrl(Quickshell.shellPath("Icons/angle-left.svg"))
                    visible: Services.Network.canPrev
                    onClicked: () => Services.Network.prevDevice()
                }

                Rectangle {

                    Layout.preferredWidth: text.implicitWidth + 14
                    Layout.preferredHeight: text.implicitHeight + 14
                    
                    radius: 6
                    color: Theme.surface

                    Text {
                        id: text
                        anchors.centerIn: parent
                        text: root.device.name
                        color: Theme.foreground
                        font.pixelSize: 16
                    }
                }

                UI.Button {
                    source: Qt.resolvedUrl(Quickshell.shellPath("Icons/angle-right.svg"))
                    visible: Services.Network.canNext
                    onClicked: () => Services.Network.prevDevice()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 20
                visible: root.enabled

                Text {
                    Layout.fillWidth: true
                    text: "Networks"
                    color: Theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                }

                UI.Button {
                    text: root.device.scannerEnabled ? "Stop" : "Scan"
                    textSize: 12

                    onClicked: () => {root.device.scannerEnabled = !root.device.scannerEnabled}
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.topMargin: 0
                implicitHeight: Math.min(contentHeight, 260)
                clip: true

                visible: count > 0

                model: root.device.networks

                highlight: Rectangle {
                    radius: 8
                    color: Theme.surface
                    visible: list.currentIndex >= 0

                    Rectangle {
                        width: 3
                        height: parent.height - 16
                        radius: 2
                        color: Theme.muted
                        anchors.left: parent.left
                        anchors.leftMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                delegate: Item {
                    id: node
                    required property int index
                    required property WifiNetwork modelData

                    property bool showButtons: false

                    width: ListView.view.width
                    implicitHeight: nodeColumn.implicitHeight

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: () => node.showButtons = !node.showButtons
                        onEntered: list.currentIndex = node.index
                    }

                    ColumnLayout {
                        id: nodeColumn
                        anchors.fill: parent

                        RowLayout {
                            Layout.margins: 5
                            Layout.leftMargin: 10
                            Layout.bottomMargin: node.showButtons ? 0 : 5
                            spacing: 8

                            VectorImage {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                Layout.alignment: Qt.AlignVCenter
                                preferredRendererType: VectorImage.CurveRenderer
                                source: node.modelData.signalStrength >= 0.6
                                    ? Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi.svg"))
                                    : node.modelData.signalStrength >= 0.3
                                    ? Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi-medium.svg"))
                                    : Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi-low.svg"))
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: node.modelData.name
                                    color: node.modelData.connected
                                        ? Theme.success
                                        : Theme.foreground
                                    font.pixelSize: 14
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: ConnectionState.toString(node.modelData.state)
                                    color: Theme.muted
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }

                            Text {
                                text: WifiSecurityType.toString(node.modelData.security)
                                color: Theme.muted
                                font.pixelSize: 14
                                elide: Text.ElideRight
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.margins: 5
                            Layout.leftMargin: 10
                            Layout.topMargin: node.showButtons ? 0 : 5
                            visible: node.showButtons
                            spacing: 8

                            UI.Button {
                                text: node.modelData?.connected ? "Disconnect" : "Connect"
                                textSize: 12
                                onClicked: {
                                    if (node.modelData?.connected) {
                                        node.modelData?.disconnect()
                                        return
                                    }

                                    if (node.modelData.security == WifiSecurityType.Open || node.modelData.known) {
                                        node.modelData.connect()
                                        return
                                    }

                                    Services.Network.requestPsk(node.modelData)
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            UI.Button {
                                source: Qt.resolvedUrl(Quickshell.shellPath("Icons/trash.svg"))
                                visible: node.modelData.known ?? false
                                onClicked: () => node.modelData.forget()
                            }
                        }
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.topMargin: 0
                horizontalAlignment: Text.AlignHCenter
                visible: list.count === 0 && root.device.scannerEnabled
                text: "No networks found"
                color: Theme.muted
                font.pixelSize: 12
            }
        }
    }
}