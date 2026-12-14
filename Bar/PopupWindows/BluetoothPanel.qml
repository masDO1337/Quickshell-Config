pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Bluetooth
import qs.Common
import qs.Common.UI as UI

Tooltip {
    id: root

    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter

    readonly property bool available: adapter !== null
    readonly property bool enabled: available && adapter.enabled
    readonly property bool discovering: available && adapter.discovering

    readonly property string status: {
        if (!available)
            return "No Bluetooth adapter"

        if (!enabled)
            return "Bluetooth off"

        if (discovering)
            return "Scanning..."

        return adapter.name
    }

    Item {
        anchors.fill: parent
        implicitWidth: Math.max(380, column.implicitWidth)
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
                spacing: 0

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        Layout.fillWidth: true
                        text: "Bluetooth"
                        color: Theme.foreground
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.status
                        color: Theme.muted
                        font.pixelSize: 12
                    }
                }

                UI.Toggle {
                    acceptedButtons: Qt.LeftButton
                    onClicked: () => root.adapter.enabled = !root.adapter.enabled
                    checked: root.enabled
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.border
                visible: root.enabled
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 20
                visible: root.enabled

                Text {
                    Layout.fillWidth: true
                    text: "Devices"
                    color: Theme.foreground
                    font.pixelSize: 14
                    font.bold: true
                }

                UI.Button {
                    text: root.adapter.discovering ? "Stop" : "Scan"
                    textSize: 12

                    onClicked: () => root.adapter.discovering = !root.adapter.discovering
                }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.topMargin: 0
                implicitHeight: Math.max(Math.min(contentHeight, 260), 80)
                clip: true

                visible: root.enabled && count !== 0

                model: root.adapter.devices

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
                    required property BluetoothDevice modelData

                    property bool showButtons: false

                    width: ListView.view.width
                    implicitHeight: nodeColumn.implicitHeight

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: () => node.showButtons = !node.showButtons
                        onEntered: () => list.currentIndex = node.index
                    }

                    ColumnLayout {
                        id: nodeColumn
                        anchors.fill: parent
                        
                        RowLayout {
                            Layout.margins: 5
                            Layout.leftMargin: 10
                            Layout.bottomMargin: node.showButtons ? 0 : 5
                            spacing: 8

                            IconImage {
                                Layout.alignment: Qt.AlignVCenter
                                implicitSize: 28
                                source: Quickshell.iconPath(node.modelData?.icon ?? "", true)
                                visible: Quickshell.iconPath(node.modelData?.icon ?? "", true) !== ""
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    Layout.fillWidth: true
                                    text: node.modelData?.name || node.modelData?.deviceName || node.modelData?.address || "Unknown"
                                    color: node.modelData?.connected ?? false
                                        ? Theme.success
                                        : list.currentIndex === node.index 
                                        ? Theme.foreground
                                        : Theme.muted
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: BluetoothDeviceState.toString(node.modelData?.state ?? BluetoothDeviceState.Disconnected)
                                    color: Theme.muted
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }
                            }

                            // Battery indicator
                            Item {
                                implicitWidth: batteryRow.implicitWidth
                                visible: node.modelData?.batteryAvailable ?? false
                                RowLayout {
                                    id: batteryRow
                                    anchors.centerIn: parent
                                    spacing: 4

                                    IconImage {
                                        implicitSize: 16
                                        source: {
                                            if (node.modelData?.battery < 0.3)
                                                return Qt.resolvedUrl(Quickshell.shellPath("Icons/battery-empty.svg"))
                                            else if (node.modelData?.battery < 0.6)
                                                return Qt.resolvedUrl(Quickshell.shellPath("Icons/battery-half.svg"))
                                            else
                                                return Qt.resolvedUrl(Quickshell.shellPath("Icons/battery-full.svg"))
                                        }
                                    }

                                    Text {
                                        text: Math.round(node.modelData?.battery * 100) + "%"
                                        color: Theme.muted
                                        font.pixelSize: 12
                                    }
                                }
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
                                onClicked: () => node.modelData.connected = !node.modelData.connected
                            }

                            UI.Button {
                                text: node.modelData?.trusted ? "Untrust" : "Trust"
                                textSize: 12
                                visible: node.modelData?.paired && node.modelData?.bonded
                                onClicked: () => node.modelData.trusted = !node.modelData.trusted
                            }

                            UI.Button {
                                text: "Pair"
                                textSize: 12
                                visible: !node.modelData?.paired && !node.modelData?.bonded
                                onClicked: () => node.modelData.pair()
                            }

                            Item {
                                Layout.fillWidth: true
                            }

                            UI.Button {
                                source: Qt.resolvedUrl(Quickshell.shellPath("Icons/trash.svg"))
                                visible: node.modelData?.paired ?? false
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
                visible: root.enabled && list.count === 0
                text: "No devices found"
                color: Theme.muted
                font.pixelSize: 12
            }
        }
    }
}