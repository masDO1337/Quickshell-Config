import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import "../services" as Services
import "Components"

PanelWindow {
    id: root
    
    visible: Services.Dialog.visible
    focusable: true

    anchors {
        right: true
        left: true
        top: true
        bottom: true
    }
    
    color: '#50000000'

    WlrLayershell.namespace: "quickshell-dialog"

    Rectangle {
        id: body
        
        anchors.centerIn: parent
        implicitWidth: Math.max(content.implicitWidth + 20, 460)
        implicitHeight: content.implicitHeight + 20

        visible: (Hyprland.focusedMonitor === Hyprland.monitorFor(root.screen))

        Behavior on implicitWidth {
            NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
        }

        radius: 8
        border.width: 1
        border.color: '#afafaf'
        color: "#272727"

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 10
            spacing: 16

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                IconImage {
                    implicitSize: 32
                    source: Qt.resolvedUrl(Services.Dialog.message?.icon ?? "")
                    visible: Services.Dialog.message?.icon !== ""
                }

                Text {
                    text: Services.Dialog.message?.title ?? ""
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                }
            }

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                color: "#fff"
                font.pixelSize: 14
                text: Services.Dialog.message?.message ?? ""
            }

            Text {
                width: parent.width
                wrapMode: Text.WordWrap
                color: Services.Dialog.message?.supplementaryIsError ? "#f38ba8" : '#828282'
                text: Services.Dialog.message?.supplementaryMessage ?? ""
                font.pixelSize: 14
                visible: text.length > 0
            }

            Repeater {
                model: Services.Dialog.message?.inputs

                InputBox {
                    id: input
                    required property Input modelData

                    Layout.fillWidth: true
                    visible: Services.Dialog.message?.responseRequired
                    inputPrompt: modelData.prompt ?? ""
                    echoMode: modelData.isPassword ?? false
                        ? TextInput.Password
                        : TextInput.Normal

                    text: modelData.value ?? ""
                    inputFocus: modelData.focus ?? false
                    onInputFocusChanged: {
                        modelData.focus = inputFocus
                    }
                    onTextChanged: {
                        modelData.value = text
                    }

                    onReturnPressed: () => {
                        Services.Dialog.message?.submit(text)
                        text = ""
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 10

                ButtonBox {
                    text: Services.Dialog.message?.cancelText ?? ""
                    onClicked: () => {
                        Services.Dialog.cancel()
                    }
                }

                ButtonBox {
                    text: Services.Dialog.message?.acceptText ?? ""
                    visible: Services.Dialog.message?.responseRequired ?? false
                    onClicked: () => {
                        Services.Dialog.message.submit("")
                    }
                }
            }
        }
    }
}
