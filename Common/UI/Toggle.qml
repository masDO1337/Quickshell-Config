import QtQuick
import qs.Common

Rectangle {
    id: root

    property bool checked: false

    property alias mouse: m
    property var acceptedButtons: Qt.LeftButton
    property var onClicked: (event) => {}

    implicitWidth: 60
    implicitHeight: 32
    radius: 16
    color: m.containsMouse ? Theme.muted : Theme.surface

    Behavior on color {
        ColorAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 8
        implicitWidth: 16
        implicitHeight: 16
        radius: 16
        color: root.checked ? Theme.foreground : m.containsMouse ? Theme.surface : Theme.muted

        x: root.checked ? root.width - width - 8 : 8
        Behavior on x {
            NumberAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
        }
    }

    MouseArea {
        id: m
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: root.acceptedButtons
        cursorShape: Qt.PointingHandCursor
        onClicked: (event) => root.onClicked(event)
    }
}