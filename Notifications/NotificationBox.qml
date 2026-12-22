pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import qs.Common
import qs.Common.UI as UI

Rectangle {
    id: card
    required property var message
    property QtObject liveEntry: null
    signal closeRequested()

    readonly property bool critical: message?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Theme.error : Theme.border
    readonly property string icon: message?.appIcon ?? ""
    readonly property string iconUrl: !icon ? "" : icon.startsWith("/") ? "file://" + icon
        : icon.includes("://") ? icon : Quickshell.iconPath(icon, true)

    implicitHeight: content.implicitHeight + 24
    radius: Theme.radius
    color: hover.hovered ? Theme.surface : Theme.background
    border.width: liveEntry || critical ? Theme.borderWidth : 0
    border.color: accent
    clip: true

    Behavior on color { ColorAnimation { duration: Theme.animationFast } }

    HoverHandler { id: hover }
    Binding {
        target: card.liveEntry
        property: "hovered"
        value: hover.hovered
        when: !!card.liveEntry
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacing

            Item {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                Layout.alignment: Qt.AlignTop

                Image {
                    id: picture
                    anchors.fill: parent
                    source: card.message?.image || card.iconUrl
                    sourceSize: Qt.size(88, 88)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                }

                Rectangle {
                    anchors.fill: parent
                    visible: picture.status !== Image.Ready
                    color: Theme.surface
                    radius: Theme.radius
                    Text {
                        anchors.centerIn: parent
                        text: (card.message?.appName || "N").charAt(0).toUpperCase()
                        color: card.accent
                        font.bold: true
                        font.pixelSize: 20
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        text: card.message?.appName || "Notification"
                        textFormat: Text.PlainText
                        font.pixelSize: 12
                        color: card.critical ? Theme.error : Theme.border
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: !card.liveEntry
                        text: card.message?.time ? Qt.formatDateTime(new Date(card.message.time), "dd MMM  HH:mm") : ""
                        font.pixelSize: 12
                        color: Theme.border
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: card.message?.summary ?? ""
                    visible: text.length > 0
                    textFormat: Text.PlainText
                    font.pixelSize: 16
                    font.bold: true
                    color: Theme.foreground
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: card.message?.body ?? ""
                    visible: text.length > 0
                    textFormat: Text.PlainText
                    font.pixelSize: 14
                    color: Theme.border
                    wrapMode: Text.Wrap
                    maximumLineCount: hover.hovered ? 99 : 3
                    elide: Text.ElideRight
                }
            }

            UI.Button {
                Layout.alignment: Qt.AlignTop
                source: Quickshell.shellPath("Icons/x.svg")
                onClicked: card.closeRequested()
            }
        }

        Flow {
            id: actions
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.preferredHeight: implicitHeight
            visible: buttons.count > 0
            spacing: 6

            Repeater {
                id: buttons
                model: card.liveEntry ? card.message?.actions : null
                delegate: Rectangle {
                    required property NotificationAction modelData
                    width: Math.min(actions.width, label.implicitWidth + 24)
                    height: 32
                    radius: 6
                    color: mouse.containsMouse ? Theme.muted : Theme.surface
                    border.color: Theme.muted
                    border.width: 1

                    Text {
                        id: label
                        anchors.centerIn: parent
                        width: Math.max(0, parent.width - 20)
                        text: parent.modelData?.text || "Open"
                        textFormat: Text.PlainText
                        color: Theme.foreground
                        font.pixelSize: 14
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: mouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: parent.modelData.invoke()
                    }
                }
            }
        }
    }

    Rectangle {
        visible: (card.liveEntry?.timeout ?? 0) > 0
        x: card.radius
        y: card.height - 5
        height: 2
        width: Math.max(0, card.width - 2 * card.radius) * (card.liveEntry?.remaining ?? 0)
        color: card.accent
    }
}
