import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import "../Components"

ColumnLayout {
    id: root

    required property Input input

    property bool active: false

    signal submitted()

    spacing: 4

    function updateFocus() {
        if (active && enabled && input?.focus)
            field.forceActiveFocus()
    }

    onActiveChanged: updateFocus()
    onEnabledChanged: updateFocus()

    Component.onCompleted: updateFocus()

    Text {
        Layout.fillWidth: true

        text: root.input?.prompt ?? ""
        color: "#ffffff"

        font.pixelSize: 13
        textFormat: Text.PlainText

        visible: text.length > 0
    }

    Controls.TextField {
        id: field

        Layout.fillWidth: true
        Layout.preferredHeight: 36

        text: root.input?.value ?? ""

        color: "#ffffff"
        selectionColor: "#f3a6a6"
        selectedTextColor: "#272727"

        font.pixelSize: 14

        leftPadding: 10
        rightPadding: 10

        selectByMouse: true

        focus: root.input.focus

        echoMode: root.input?.isPassword
            ? TextInput.Password
            : TextInput.Normal

        onTextEdited: {
            if (root.input)
                root.input.value = text
        }

        onAccepted: root.submitted()

        background: Rectangle {
            radius: 6

            color: "#202020"

            border.width: 1
            border.color: field.activeFocus
                ? "#afafaf"
                : "#555555"

            Behavior on border.color {
                ColorAnimation {
                    duration: 150
                }
            }
        }
    }
}