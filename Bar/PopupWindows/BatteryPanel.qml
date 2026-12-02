import Quickshell
import Quickshell.Widgets
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import qs.Common
import "../PopupWindows"

Tooltip {
    id: root

    Item {
        id: battery
        anchors.fill: parent
        implicitWidth: Math.max(380, row.implicitWidth)
        implicitHeight: row.implicitHeight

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

        RowLayout {
            id: row
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 0

            Rectangle {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                Layout.leftMargin: 20
                Layout.topMargin: 20
                Layout.bottomMargin: 20

                color: Theme.muted
                radius: 32

                visible: Quickshell.iconPath(battery.info.iconName, true) !== ""

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 48
                    source: Quickshell.iconPath(battery.info.iconName, true)
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.margins: 20

                Text {
                    Layout.fillWidth: true
                    text: `Level: ${battery.percentage}%`
                    color: Theme.foreground
                    font.pixelSize: 16
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true
                    text: `Capacity: ${battery.info.energyCapacity.toFixed(2)} W/h`
                    color: Theme.muted
                    font.pixelSize: 12
                }

                Text {
                    Layout.fillWidth: true
                    text: `Energy: ${battery.info.energy.toFixed(2)} W/h`
                    color: Theme.muted
                    font.pixelSize: 12
                }

            }

            ColumnLayout {
                Layout.margins: 20

                Text {
                    text: `Status: ${UPowerDeviceState.toString(battery.info.state)}`
                    color: Theme.muted
                    font.pixelSize: 12
                }

                Text {
                    text: `Health: ${battery.info.healthPercentage * 100}%`
                    color: Theme.muted
                    font.pixelSize: 12
                    visible: battery.info.healthSupported
                }

                Text {
                    text: `Time full: ${battery.getToFull()}`
                    color: Theme.muted
                    font.pixelSize: 12
                    visible: battery.info.state === UPowerDeviceState.Charging
                }

                Text {
                    text: `Time Empty: ${battery.getToEmpty()}`
                    color: Theme.muted
                    font.pixelSize: 12
                    visible: battery.info.state === UPowerDeviceState.Discharging
                }

                Text {
                    text: `Change Rate: ${battery.info.changeRate.toFixed(2)}W`
                    color: Theme.muted
                    font.pixelSize: 12
                    visible: battery.info.state === UPowerDeviceState.Discharging || battery.info.state === UPowerDeviceState.Charging
                }
            }
        }
    }
}