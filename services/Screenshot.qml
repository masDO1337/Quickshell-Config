pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    property bool running: false
    property string tempPath: ""
    property string outputPath: ""

    property var callback: () => {}

    Process {
        id: screenshot
        running: false

        function execute(screen: ShellScreen, path: string) {
            var command = ["grim", "-g", `${screen.x},${screen.y} ${screen.width}x${screen.height}`, path]
            screenshot.exec(command)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.log("Process failed:", exitCode)
            }

            root.running = true
        }

        stdout: StdioCollector {
            onStreamFinished: {
                if (this.text === "") return
                console.log(this.text)
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text === "") return
                console.log(this.text)
            }
        }
    }

    Process {
        id: screenshotProcess
        running: false

        onExited: () => {
            console.log(root.outputPath)
            Quickshell.execDetached(["sh", "-c", `wl-copy < "${root.outputPath}"`])
            notifyProcess.running = true
            root.callback()
        }

        stdout: StdioCollector {
            onStreamFinished: {
                if (this.text === "") return
                console.log(this.text)
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (this.text === "") return
                console.log(this.text)
            }
        }

    }

    Process {
        id: notifyProcess
        running: false
        command: ["notify-send", "-a", "quickshell", "-c", "screenshot", "-u", "low", "-i", root.outputPath, "Screenshot Saved."]
    }

    function start(screen: ShellScreen) {
        if (running) return

        const path = Quickshell.cachePath(`screenshot-${Date.now()}.png`)
        tempPath = path
        
        screenshot.execute(screen, path)
    }

    function cancel() {
        if (!running) return
        running = false

        Quickshell.execDetached(["rm", tempPath])
    }

    function processScreenshot(target: vector4d, callback) {
        if (!running) return

        root.callback = callback

        const scale = Hyprland.focusedMonitor.scale
        const scaledTarget = target.times(scale)

        const picturesDir = Quickshell.env("HOME") + "/Pictures/Screenshots"

        const timestamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_hh-mm-ss")
        outputPath = `${picturesDir}/Screenshot-${timestamp}_${Math.floor(Math.random() * 1000000)}.png`

        screenshotProcess.command = ["sh", "-c",
            `magick "${tempPath}" -crop ${scaledTarget.z}x${scaledTarget.w}+${scaledTarget.x}+${scaledTarget.y} "${outputPath}"`
        ]

        screenshotProcess.running = true
    }
}