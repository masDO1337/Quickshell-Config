pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.services as Services
import qs.Common
import qs.Common.UI as UI
import qs.Notifications as Cards

Tooltip {
    Item {
        implicitWidth: 360
        implicitHeight: column.implicitHeight
        ColumnLayout {
            id: column
            anchors.fill: parent
            spacing: 0

            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 14

                Text {
                    Layout.fillWidth: true
                    text: "Notifications  ·  " + Services.Notifications.historyLength
                    color: Theme.foreground
                    font.pixelSize: 16
                    font.bold: true
                }

                UI.Button {
                    text: "Clear all"
                    enabled: list.count > 0
                    opacity: enabled ? 1 : 0.45
                    onClicked: Services.Notifications.clear()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.muted
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.margins: 8
                Layout.preferredHeight: count ? 350 : 100
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: Services.Notifications.history
                spacing: 4

                delegate: Cards.NotificationBox {
                    required property var modelData
                    required property int index
                    width: list.width
                    message: modelData
                    onCloseRequested: Services.Notifications.remove(index)
                }

                Text {
                    anchors.centerIn: parent
                    text: "No notifications yet"
                    color: Theme.border
                    font.pixelSize: 15
                    visible: list.count === 0
                }
            }
        }
    }
}
