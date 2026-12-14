pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string device: ""
    property string brightness: ""
    property int rawBrightness: 0
    property int maxBrightness: 0
    property bool available: false

    property int pendingBrightness: -1

    function baseCommand() {
        let args = ["brightnessctl", "-c", "backlight", "-m"]

        if (root.device !== "")
            args.push("-d", root.device)

        return args
    }

    function refresh() {
        if (!brightnessProc.running && pendingBrightness === -1) {
            brightnessProc.command = baseCommand().concat(["info"])
            brightnessProc.running = true
        }
    }

    function setBrightness(value) {
        value = Math.max(0, Math.min(100, Math.round(value)))

        if (value === brightness) return

        brightness = value + "%"
        pendingBrightness = value

        applyBrightness()
    }

    function applyBrightness() {
        if (brightnessProc.running || pendingBrightness === -1)
            return

        let value = pendingBrightness
        pendingBrightness = -1

        brightnessProc.command = baseCommand().concat([
            "set", value + "%"
        ])

        brightnessProc.running = true
    }

    Component.onCompleted: refresh()

    Process {
        id: brightnessProc

        stdout: StdioCollector {
            onStreamFinished: {
                let output = this.text.trim().split("\n")[0]
                let parts = output.split(",")

                if (parts.length < 5)
                    return

                //root.device = parts[0]
                root.rawBrightness = parseInt(parts[2])
                root.maxBrightness = parseInt(parts[4])
                root.available = root.maxBrightness >= 0

                if (root.pendingBrightness === -1)
                    root.brightness = parts[3]
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text.trim() !== "")
                    console.warn("Brightness:", this.text.trim())
            }
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0)
                console.warn("Brightnessctl failed:", exitCode)

            Qt.callLater(root.applyBrightness)
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }
}