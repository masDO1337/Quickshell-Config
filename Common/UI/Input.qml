import QtQuick
import QtQuick.Layouts
import qs.Common

Rectangle {
    id: root
    property alias text: input.text
    property alias prompt: prompt.text
    property alias placeholder: placeholder.text

    property bool inputFocus: true
    property bool isPassword: false
    
    signal pressed(KeyEvent event)
    signal submitted()

    function updateFocus() {
        if (visible && enabled && inputFocus)
            input.forceActiveFocus()
    }

    onVisibleChanged: updateFocus()
    onEnabledChanged: updateFocus()
    onInputFocusChanged: updateFocus()

    Component.onCompleted: updateFocus()

    Layout.fillWidth: true
    Layout.preferredHeight: row.implicitHeight
    radius: 10
    color: Theme.surface

    border.width: 1
    border.color: input.activeFocus ? Theme.muted : Theme.surface

    Behavior on border.color {
        ColorAnimation { duration: Theme.animationFast }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.margins: 10
            Layout.fillWidth: true

            Text {
                id: prompt
                Layout.alignment: Qt.AlignVCenter
                text: "Input"
                color: Theme.foreground
                font.pixelSize: 16
                visible: text.length > 0
            }

            TextInput {
                id: input
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                color: Theme.foreground
                font.pixelSize: 16
                clip: true

                echoMode: root.isPassword ? TextInput.Password : TextInput.Normal

                onAccepted: root.submitted()

                Text {
                    id: placeholder
                    anchors.fill: parent
                    text: ""
                    color: Theme.muted
                    visible: !parent.text
                    verticalAlignment: Text.AlignVCenter
                    font.pixelSize: 12
                }

                Keys.onPressed: event => root.pressed(event)
            }
        }
    }
}