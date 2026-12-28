pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services as Services
import qs.Dialog.Components
import qs.Common
import qs.Common.UI as UI

PanelWindow {
    id: root

    readonly property Message message: Services.Dialog.message
    readonly property bool activeMonitor: Hyprland.focusedMonitor === Hyprland.monitorFor(root.screen)
    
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

    function submit() {
    if (message?.canSubmit) message.submit()
    }

    function cancel() {
        if (message?.canCancel) Services.Dialog.cancel()
    }

    Shortcut {
        sequence: "Escape"
        enabled: root.visible && root.activeMonitor
        onActivated: root.cancel()
    }

    ClippingRectangle {
        id: body
        
        anchors.centerIn: parent
        implicitWidth: Math.max(content.implicitWidth + 20, 460)
        implicitHeight: content.implicitHeight + 20

        visible: root.activeMonitor

        Behavior on implicitWidth {
            NumberAnimation { duration: Theme.animationNormal; easing.type: Easing.OutCubic }
        }

        radius: Theme.radius
        border.width: Theme.borderWidth
        border.color: Theme.border
        color: Theme.background

        ColumnLayout {
            id: content
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 10
            spacing: 16

            RowLayout {
                Layout.fillWidth: true

                spacing: 12

                IconImage {
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    Layout.alignment: Qt.AlignTop

                    source: root.message?.icon ?? ""
                    visible: source.toString() !== ""
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 4

                    Text {
                        Layout.fillWidth: true

                        text: root.message?.title ?? ""
                        color: Theme.foreground

                        font.pixelSize: 18
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true

                        text: root.message?.message ?? ""
                        wrapMode: Text.NoWrap
                        color: Theme.muted

                        font.pixelSize: 14
                    }
                }
            }

            Text {
                Layout.margins: 20
                Layout.alignment: Qt.AlignHCenter

                text: root.message?.responseMessage ?? ""

                visible: text.length > 0

                color: root.message?.state === Message.Error ? Theme.error : Theme.success

                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                Layout.fillWidth: true

                spacing: 8
                visible: inputRepeater.count > 0 && (root.message?.responseRequired ?? false)

                Repeater {
                    id: inputRepeater

                    model: root.message?.inputs ?? []

                    UI.Input {
                        required property Input modelData

                        Layout.fillWidth: true

                        isPassword: modelData.isPassword
                        inputFocus: modelData.focus && root.activeMonitor

                        text: modelData.value ?? ""
                        prompt: modelData.prompt ?? ""

                        onTextChanged: {
                            if (modelData) modelData.value = text
                        }

                        enabled: root.activeMonitor && (root.message?.responseRequired ?? false)

                        onSubmitted: root.submit()
                    }
                }
            }

            Text {
                Layout.fillWidth: true

                text: root.message?.supplementaryMessage ?? ""

                visible: text.length > 0

                color: root.message?.supplementaryIsError ? Theme.error : Theme.success

                font.pixelSize: 14
            }

            RowLayout {
                Layout.margins: 20
                Layout.alignment: Qt.AlignHCenter

                spacing: 10

                visible: root.message?.processing ?? false

                UI.ProcessingIndicator {
                    size: 32
                    thickness: 2.5
                    duration: 800
                    arcLength: 240

                    color: Theme.foreground
                    trackColor: Theme.background

                    running: parent.visible
                }

                Text {
                    text: "Processing..."
                    color: Theme.foreground
                    font.pixelSize: 16
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Item {
                    Layout.fillWidth: true
                }

                UI.Button {
                    text: root.message?.cancelText ?? "Cancel"

                    visible: root.message?.canCancel ?? false

                    onClicked: root.cancel()
                }

                UI.Button {
                    text: root.message?.acceptText ?? "Accept"

                    visible: root.message?.responseRequired ?? false
                    enabled: root.message?.canSubmit ?? false

                    onClicked: root.submit()
                }
            }
        }
    }
}
