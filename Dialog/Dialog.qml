pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Wayland
import Quickshell.Hyprland
import "../services" as Services
import "Components"
import "UI" as UI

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
            NumberAnimation { duration: 350; easing.type: Easing.OutCubic }
        }

        radius: 8
        border.width: 1
        border.color: '#afafaf'
        color: "#272727"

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
                        color: "#f3a6a6"

                        font.pixelSize: 18
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true

                        text: root.message?.message ?? ""
                        color: "#ffffff"

                        font.pixelSize: 14
                    }
                }
            }

            Text {
                Layout.margins: 20
                Layout.alignment: Qt.AlignHCenter

                text: root.message?.responseMessage ?? ""

                visible: text.length > 0

                color: root.message?.state === Message.Error ? "#f3a6a6" : "#a6f3b5"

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
                        required property var modelData

                        Layout.fillWidth: true

                        input: modelData

                        enabled: root.message?.responseRequired ?? false

                        active: root.visible && root.activeMonitor

                        onSubmitted: root.submit()
                    }
                }
            }

            Text {
                Layout.fillWidth: true

                text: root.message?.supplementaryMessage ?? ""

                visible: text.length > 0

                color: root.message?.supplementaryIsError ? "#f3a6a6" : "#a6f3b5"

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

                    color: '#ffffff'
                    trackColor: "#484848"

                    running: parent.visible
                }

                Text {
                    text: "Processing..."
                    color: "#afafaf"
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
