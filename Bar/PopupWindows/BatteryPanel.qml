import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import qs.Common

Tooltip {
    Item {
        id: root
        anchors.fill: parent
        implicitWidth: column.implicitWidth
        implicitHeight: column.implicitHeight

        property UPowerDevice info: UPower.displayDevice
        property int percentage: UPower.displayDevice.percentage * 100
        
        function getToFull() {
            var s = info.timeToFull
            return Math.round(s / 3600) + "h " + Math.round(s / 60) % 60 + "m " + s % 60 + "s"
        }

        function getToEmpty() {
            var s = info.timeToEmpty
            return Math.round(s / 3600) + "h " + Math.round(s / 60) % 60 + "m " + s % 60 + "s"
        }

        ColumnLayout {
            id: column
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0

            RowLayout {
                spacing: 0

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.margins: 20

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: `Level: ${root.percentage}%`
                        color: Theme.foreground
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: UPowerDeviceState.toString(root.info.state)
                        color: Theme.muted
                        font.pixelSize: 12
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: `Health: ${root.info.healthPercentage * 100}%`
                        color: Theme.muted
                        font.pixelSize: 12
                        visible: root.info.healthSupported
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: `Time full: ${root.getToFull()}`
                        color: Theme.muted
                        font.pixelSize: 12
                        visible: root.info.state === UPowerDeviceState.Charging
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: `Time Empty: ${root.getToEmpty()}`
                        color: Theme.muted
                        font.pixelSize: 12
                        visible: root.info.state === UPowerDeviceState.Discharging
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: `Rate: ${root.info.changeRate.toFixed(2)}W`
                        color: Theme.muted
                        font.pixelSize: 12
                        visible: root.info.state === UPowerDeviceState.Discharging || root.info.state === UPowerDeviceState.Charging
                    }
                }
            }
        }
    }
}