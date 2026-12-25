pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland
import qs.Common

LazyLoader {
    id: root

    property Item parentItem: null
    property bool isHover: false
    property bool hover: false

    onHoverChanged: {
        if (!isHover) return
        if (hover) {
            loading = true
            hideTimer.stop()
        }
        else hideTimer.start()
    }

    active: false

    function toggle() {
        if (active) {
            active = false
        } else {
            loading = true
        }
    }

    property Timer hideTimer: Timer {
        interval: 450
        onTriggered: root.active = false
    }

    required default property Component contentDelegate

    PopupWindow {
        id: popup

        anchor {
            item: root.parentItem
            edges: Edges.Bottom
            gravity: Edges.Bottom
            rect.x: root.parentItem ? root.parentItem.width / 2 : 0
            rect.y: root.parentItem ? root.parentItem.height + 10 : 0
        }

        visible: true

        color: "transparent"

        implicitWidth: body.implicitWidth
        implicitHeight: body.implicitHeight

        HyprlandFocusGrab {
            active: !root.isHover
            windows: [ popup ]
            onCleared: {
                root.active = false
            }
        }

        Shortcut {
            sequence: "ESCAPE"
            onActivated: root.active = !root.active
        }

        ClippingRectangle {
            id: body

            anchors.fill: parent
            implicitWidth: content.implicitWidth
            implicitHeight: content.implicitHeight

            Behavior on implicitWidth {
                NumberAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
            }

            Behavior on implicitHeight {
                NumberAnimation { duration: Theme.animationFast; easing.type: Easing.OutCubic }
            }
            
            radius: Theme.radius
            border.width: Theme.borderWidth
            border.color: Theme.border
            color: Theme.background

            Loader {
                id: content
                anchors.fill: parent
                sourceComponent: root.contentDelegate
                active: true
            }
        }
    }
}