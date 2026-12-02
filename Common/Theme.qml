pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color background: "#272727"
    readonly property color surface: "#202020"
    readonly property color border: "#afafaf"

    readonly property color foreground: "#ffffff"
    readonly property color muted: "#828282"
    readonly property color accent: "#f3a6a6"

    readonly property color success: "#a6f3b5"
    readonly property color error: "#f3a6a6"

    readonly property int radius: 8
    readonly property int spacing: 10

    readonly property int animationFast: 150
    readonly property int animationNormal: 350
}