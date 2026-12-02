import QtQuick
import QtQuick.Controls
import qs.Common

Slider {
    id: s
    anchors.fill: parent



    background: Rectangle {
        x: s.leftPadding
        y: s.topPadding + s.availableHeight / 2 - height / 2
        width: s.availableWidth
        height: 4
        radius: 2
        color: Theme.surface

        Rectangle {
            width: s.visualPosition * parent.width
            height: parent.height
            color: Theme.muted
            radius: 2
        }
    }

    handle: Rectangle {
        x: s.leftPadding + s.visualPosition * (s.availableWidth - width)
        y: s.topPadding + s.availableHeight / 2 - height / 2
        width: 6
        height: 6
        radius: 4
        color: Theme.foreground
        visible: s.pressed || s.hovered
    }
}