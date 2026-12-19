import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import qs.Common

Rectangle {
    id: root

    property url source: ""
    
    property string text: ""
    property color textColor: Theme.foreground

    property alias mouse: m
    property var acceptedButtons: Qt.LeftButton
    
    signal clicked(MouseEvent event)
    signal wheel(WheelEvent event)

    implicitWidth: row.implicitWidth + 8
    implicitHeight: 22
    radius: 4
    color: m.containsMouse ? Theme.muted : "transparent"

    Behavior on implicitWidth {
        NumberAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
    }

    Behavior on color {
        ColorAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 4

        VectorImage {
            Layout.preferredWidth: 14
            Layout.preferredHeight: 14
            preferredRendererType: VectorImage.CurveRenderer
            source: root.source
        }

        Text {
            text: root.text
            color: root.textColor
            font.pixelSize: 14
            font.bold: true
            visible: root.text.length > 0
        }
    }

    MouseArea {
        id: m
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: root.acceptedButtons
        onClicked: event => root.clicked(event)
        onWheel: event => root.wheel(event)
    }
}