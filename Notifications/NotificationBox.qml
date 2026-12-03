import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland
import Quickshell.Services.Notifications
import qs.Common

ClippingRectangle {
    id: root
    required property Notification modelData
    required property int index
    required property var screen

    property string urgencyColor: modelData.urgency === NotificationUrgency.Critical ? "#f3a6a6" : modelData.urgency === NotificationUrgency.Normal ? "#afafaf" : '#1c1c1c'
    property bool runTimer: Hyprland.focusedMonitor === Hyprland.monitorFor(screen) && !hovered && modelData.closed && modelData.urgency !== NotificationUrgency.Critical
    property int intervalTimer: modelData.expireTimeout > 0 ? modelData.expireTimeout : modelData.urgency === NotificationUrgency.Normal ? 6000 : 4000

    Layout.fillWidth: true
    implicitHeight: content.implicitHeight
    
    radius: Theme.radius
    border.width: Theme.borderWidth
    border.color: urgencyColor
    color: Theme.background

    property alias hovered: hover.hovered

    HoverHandler {
        id: hover
        onHoveredChanged: {
            if (hovered) progressBar.width = progressBar.initWidth
        }
    }

    Timer {
        id: timer
        running: root.runTimer
        interval: root.intervalTimer
        onTriggered: {
            root.modelData.expire()
        }
    }

    ColumnLayout {
        id: content
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.margins: 10
            spacing: 16

            Item {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64

                ClippingRectangle {
                    anchors.fill: parent
                    radius: 32
                    color: "transparent"

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 64
                        source: {
                            const isImage = (root.modelData.image ?? "") !== ""
                            const src = Quickshell.iconPath(root.modelData.appIcon ?? "", true)
                            return isImage ? root.modelData.image : src !== "" ? src : root.modelData.appIcon
                        }
                    }
                }

                IconImage {
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    implicitSize: 24
                    source: {
                        const src = Quickshell.iconPath(root.modelData.appIcon ?? "", true)
                        return src !== "" ? src : root.modelData.appIcon
                    }
                    visible: (root.modelData.image ?? "") !== ""
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                
                Text {
                    Layout.fillWidth: true
                    text: root.modelData.summary ?? ""
                    color: Theme.foreground
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.modelData.body ?? ""
                    color: Theme.muted
                    font.pixelSize: 14
                    elide: root.hovered ? Text.ElideNone : Text.ElideRight
                    wrapMode: root.hovered ? Text.Wrap : Text.NoWrap
                    maximumLineCount: root.hovered ? 99 : 1
                    visible: text !== ""
                }
            }

            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: 16
                color: closeHover.containsMouse ? Theme.muted : Theme.surface

                Behavior on color {
                    ColorAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
                }
                
                VectorImage {
                    id: image
                    width: 16
                    height: 16
                    preferredRendererType: VectorImage.CurveRenderer
                    anchors.centerIn: parent
                    source: Qt.resolvedUrl(Quickshell.shellPath("Icons/x.svg"))
                }

                MouseArea {
                    id: closeHover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: () => root.modelData.dismiss()
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: root.urgencyColor
            visible: root.modelData.body ?? "" !== ""
        }

        Item {
            Layout.fillWidth: true
            Layout.margins: 0
            Layout.preferredWidth: actionsRow.implicitWidth
            Layout.preferredHeight: actionsRow.implicitHeight + 20

            Rectangle {
                id: progressBar

                property int initWidth: parent.width
                
                anchors.top: parent.top
                anchors.bottom: parent.bottom

                width: parent.width
                color: root.urgencyColor

                SequentialAnimation {
                    running: root.runTimer
                    PauseAnimation { duration: 50 }
                    NumberAnimation {
                        target: progressBar
                        property: "width"
                        from: progressBar.initWidth
                        to: 0
                        duration: root.intervalTimer
                    }
                }
            }
        
            RowLayout {
                id: actionsRow
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6
                visible: root.modelData?.actions.length > 0

                Repeater {
                    model: root.modelData?.actions

                    Rectangle {
                        id: actionBtn
                        required property NotificationAction modelData

                        Layout.preferredHeight: 26
                        Layout.fillWidth: true
                        radius: 6
                        color: actionHover.containsMouse ? Theme.muted : Theme.surface

                        Behavior on color {
                            ColorAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
                        }

                        Text {
                            id: actionText
                            anchors.centerIn: parent
                            text: actionBtn.modelData.text || ""
                            color: Theme.foreground
                            font.pixelSize: 16
                        }

                        MouseArea {
                            id: actionHover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: actionBtn.modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}