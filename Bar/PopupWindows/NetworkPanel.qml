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

        property list<WifiDevice> devices: Networking.devices.values.filter(n => n.type === DeviceType.Wifi)
        property int selected: 0
        property WifiDevice device: devices[selected]

        ColumnLayout {
            id: column
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 20
                spacing: 6

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    RowLayout {
                        spacing: 6
                        
                        Text {
                            text: "WiFi:"
                            color: Theme.foreground
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.device.name
                            color: Theme.muted
                            font.pixelSize: 16
                        }
                    }

                    RowLayout {
                        spacing: 6

                        Text {
                            text: "Mode:"
                            color: Theme.foreground
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Text {
                            Layout.fillWidth: true
                            text: WifiDeviceMode.toString(root.device.mode)
                            color: Theme.muted
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }

                    RowLayout {
                        spacing: 6

                        Text {
                            text: "Status:"
                            color: Theme.foreground
                            font.pixelSize: 12
                            font.bold: true
                        }

                        Text {
                            Layout.fillWidth: true
                            text: ConnectionState.toString(root.device.state)
                            color: Theme.muted
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                }

                UI.Toggle {
                    acceptedButtons: Qt.LeftButton
                    onClicked: () => {root.device.scannerEnabled = !root.device.scannerEnabled}
                    checked: root.device.scannerEnabled
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
            }

            ColumnLayout {
                visible: list.count > 0 || root.device.scannerEnabled

                Text {
                    Layout.fillWidth: true
                    Layout.margins: 20
                    text: "Networks"
                    color: Theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.margins: 20
                    Layout.topMargin: 0
                    Layout.preferredHeight: 260
                    clip: true

                    model: root.device.networks

                    highlight: Rectangle {
                        radius: 8
                        color: Theme.surface
                        visible: list.currentIndex >= 0

                        Rectangle {
                            width: 3
                            height: 24
                            radius: 2
                            color: Theme.muted
                            anchors.left: parent.left
                            anchors.leftMargin: 2
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    delegate: Rectangle {
                        id: node
                        required property var index
                        required property WifiNetwork modelData

                        width: ListView.view.width
                        implicitHeight: 42
                        radius: 6

                        color: "transparent"

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (node.modelData.security == WifiSecurityType.Open || node.modelData.known) {
                                    node.modelData.connect()
                                    return
                                }

                                Services.Network.requestPsk(node.modelData)
                            }
                            onPositionChanged: list.currentIndex = node.index
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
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
                                    text: WifiSecurityType.toString(node.modelData.security)
                                    color: Theme.muted
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }

                            Text {
                                text: ConnectionState.toString(node.modelData.state)
                                color: Theme.muted
                                font.pixelSize: 12
                                elide: Text.ElideRight
                            }

                            UI.Button {
                                source: Qt.resolvedUrl(Quickshell.shellPath("Icons/trash.svg"))
                                visible: node.modelData.known

                                onClicked: () => node.modelData.forget()
                            }
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: list.count === 0
                        text: "No networks found"
                        color: Theme.muted
                        font.pixelSize: 12
                    }
                }
            }

            UI.Button {
                Layout.fillWidth: true
                Layout.margins: 20
                visible: root.device.connected

                text: "Disconnect"

                onClicked: () => root.device.disconnect()
            }
        }
    }
}