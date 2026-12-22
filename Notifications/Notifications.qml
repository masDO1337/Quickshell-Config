pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services as Services
import qs.Common

PanelWindow {
    id: window

    required property ShellScreen targetScreen

    screen: targetScreen
    
    readonly property bool focused: !!targetScreen && (
        Hyprland.focusedMonitor
            ? targetScreen.name === Hyprland.focusedMonitor.name
            : targetScreen === Quickshell.screens[0]
    )

    visible: focused && Services.Notifications.length > 0
    focusable: false
    
    color: "transparent"
    
    anchors.top: true
    anchors.right: true
    margins.top: 36
    margins.right: Theme.spacing
    
    implicitWidth: Math.min(400, Math.max(1, (screen?.width ?? 420) - 20))
    implicitHeight: Math.max(1, Math.min(stack.height + 10, (screen?.height ?? 600) - 60))
    
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    WlrLayershell.namespace: "quickshell-notifications"
    
    exclusionMode: ExclusionMode.Ignore

    Flickable {
        id: viewport
        anchors.fill: parent
        clip: true
        contentHeight: stack.height
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: stack
            width: viewport.width
            spacing: 6

            Repeater {
                model: window.focused ? Services.Notifications.popups : null
                onItemAdded: (index, item) => { if (index === 0) viewport.contentY = 0 }

                NotificationBox {
                    required property var entry
                    width: stack.width
                    message: entry.notice
                    liveEntry: entry
                    onCloseRequested: entry.notice.dismiss()
                }
            }
        }
    }
}
