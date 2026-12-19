import QtQuick
import QtQuick.Layouts
import QtQuick.VectorImage
import qs.Common

Rectangle {
    id: root

    property string source: ""
    property int iconSize: 16
    
    property string text: ""
    property color textColor: Theme.foreground
    property int textSize: 16 
    property bool textBold: false

    property alias mouse: m
    property var acceptedButtons: Qt.LeftButton
    
    signal clicked(MouseEvent event)
    signal entered()

    implicitWidth: row.implicitWidth + 14
    implicitHeight: row.implicitHeight + 14

    radius: 6
    color: m.containsMouse ? Theme.muted : Theme.surface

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
            Layout.preferredWidth: root.iconSize
            Layout.preferredHeight: root.iconSize
            preferredRendererType: VectorImage.CurveRenderer
            source: root.source
            visible: root.source.length > 0
        }

        Text {
            text: root.text
            color: root.textColor
            font.pixelSize: root.textSize
            font.bold: root.textBold
            visible: root.text.length > 0
        }
    }

    MouseArea {
        id: m
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: root.acceptedButtons
        cursorShape: Qt.PointingHandCursor
        onClicked: (event) => root.clicked(event)
        onEntered: () => root.entered()
    }
}