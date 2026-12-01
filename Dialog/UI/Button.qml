import QtQuick

Rectangle {
    id: root
    
    property string text: "Button"
    signal clicked()

    implicitWidth: t.implicitWidth + 14
    implicitHeight: t.implicitHeight + 14
    radius: 8
    color: mouse.containsMouse && enabled ? '#707f7f7f' : "#1e1e1e"

    Behavior on color {
        ColorAnimation { duration: 350; easing.type: Easing.OutCubic }
    }

    Text {
        id: t
        text: root.text
        anchors.centerIn: parent
        color: mouse.containsMouse && root.enabled ? "#fff" : root.enabled ? "#828282" : "#484848"
        font.pixelSize: 16
        font.bold: true
        elide: Text.ElideRight
    }

    MouseArea {
        id: mouse
        enabled: root.enabled
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}