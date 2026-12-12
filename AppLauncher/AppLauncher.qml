import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services as Services
import qs.Common
import qs.Common.UI as UI

PanelWindow {
    id: root
    
    visible: false
    focusable: false

    implicitWidth: 580
    implicitHeight: 460
    
    color: 'transparent'

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-launcher"

    exclusionMode: ExclusionMode.Ignore

    function toggle() {
        visible = !visible
        grab.active = visible
        if (visible) {
            input.text = ""
            Services.AppLauncher.input = ""
            output.currentIndex = 0
            output.positionViewAtIndex(output.currentIndex, ListView.Contain);
        }
    }

    HyprlandFocusGrab {
        id: grab
        windows: [ root ]
        onCleared: () => {
            root.visible = false
        }
    }

    Shortcut {
        sequence: "ESCAPE"
        onActivated: root.visible = false
    }

    function appRun(entry) {
        Services.AppLauncher.increment(entry)
        entry.execute();
        root.toggle()
    }

    Rectangle {
        id: body

        anchors.fill: parent

        radius: Theme.radius
        border.width: Theme.borderWidth
        border.color: Theme.border
        color: Theme.background

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            UI.Input {
                id: input
                prompt: "App"
                placeholder: "Type to search..."
                onTextChanged: {
                    Services.AppLauncher.input = text
                    output.currentIndex = 0
                }
                onPressed: event => {
                    if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab) {
                        event.accepted = true
                        output.currentIndex = Math.min(output.currentIndex + 1, output.count - 1)
                        output.positionViewAtIndex(output.currentIndex, ListView.Contain)
                    
                    } else if (event.key === Qt.Key_Up) {
                        event.accepted = true
                        output.currentIndex = Math.max(output.currentIndex - 1, 0)
                        output.positionViewAtIndex(output.currentIndex, ListView.Contain)

                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        event.accepted = true
                        if (output.currentIndex >= 0) {
                            const entry = Services.AppLauncher.filteredApps.values[output.currentIndex]
                            if (entry) root.appRun(entry)
                        }
                    }
                }
            }

            Text {
                text: output.count + " application" + (output.count !== 1 ? "s" : "")
                color: Theme.muted
                font.pixelSize: 12
            }

            Apps {
                id: output
                model: Services.AppLauncher.filteredApps
                currentIndex: 0
                onClicked: entry => root.appRun(entry)
            }
        }
    }
}