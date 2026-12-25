pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import Quickshell
import Quickshell.Networking
import "../PopupWindows"
import qs.services as Services
import qs.Common
import qs.Common.UI as UI

Item {
    id: root

    Layout.fillHeight: true
    Layout.preferredWidth: box.implicitWidth

    visible: !(Networking.connectivity == NetworkConnectivity.None || Networking.connectivity == NetworkConnectivity.Unknown)

    UI.BarButton {
        id: box
        anchors.centerIn: parent

        source: (Networking.connectivity == NetworkConnectivity.Limited
            ? Qt.resolvedUrl(Quickshell.shellPath("Icons/network-wired-none.svg"))
            : Services.Network.isWifi ? (
                Services.Network.activeNetwork.signalStrength >= 0.6
                ? Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi.svg"))
                : Services.Network.activeNetwork.signalStrength >= 0.3
                ? Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi-medium.svg"))
                : Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi-low.svg"))
            ) : Qt.resolvedUrl(Quickshell.shellPath("Icons/network-wired.svg")))

        text: Services.Network.isWifi ? Services.Network.networkName : ""
        textColor: Theme.success

        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: (mouse) => {
            if (Networking.wifiHardwareEnabled && mouse.button === Qt.LeftButton) networkPanel.toggle()
            if (Networking.canCheckConnectivity || mouse.button === Qt.RightButton) Networking.checkConnectivity()
        }
    }

    Tooltip {
        parentItem: root
        isHover: true
        hover: box.mouse.containsMouse

        Item {
            anchors.fill: parent
            implicitWidth: column.implicitWidth
            implicitHeight: column.implicitHeight

            ColumnLayout {
                id: column
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                spacing: 0
                
                RowLayout {
                    Layout.fillWidth: true
                    Layout.margins: 20
                    Layout.alignment: Qt.AlignCenter

                    Text {
                        text: "Status:"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Text {
                        text: NetworkConnectivity.toString(Networking.connectivity)
                        color: "#808080"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: '#afafaf'
                    visible: Networking.devices.values.length > 0
                }

                ColumnLayout {
                    Layout.margins: 20
                    spacing: 10

                    Repeater {
                        model: Networking.devices

                        RowLayout {
                            id: item
                            required property NetworkDevice modelData
                            Layout.fillWidth: true
                            spacing: 12

                            VectorImage {
                                Layout.preferredWidth: 15
                                Layout.preferredHeight: 15
                                preferredRendererType: VectorImage.CurveRenderer
                                source: item.modelData.type == DeviceType.Wifi 
                                    ? item.modelData.connected 
                                    ? Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi.svg")) 
                                    : Qt.resolvedUrl(Quickshell.shellPath("Icons/wifi-slash.svg"))
                                    : Qt.resolvedUrl(Quickshell.shellPath("Icons/network-wired.svg"))
                            }

                            Text {
                                text: item.modelData.name
                                font.pixelSize: 14
                                font.bold: true
                                color: "white"
                            }

                            Text {
                                text: item.modelData.address
                                color: "#808080"
                                font.pixelSize: 12
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: ConnectionState.toString(item.modelData.state)
                                color: item.modelData.connected ? "#AEF3A6" : "#808080"
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }
    }

    NetworkPanel {
        id: networkPanel
        parentItem: root
    }
}