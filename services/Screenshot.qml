pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import qs.Screenshot as S

Singleton {
    id: root

    enum State {
        Idle,
        Capturing,
        Selecting,
        Cropping,
        Completed,
        Failed,
        Cancelled
    }

    property int state: Screenshot.Idle

    onStateChanged: {
        if (state === Screenshot.Completed || state === Screenshot.Failed || state === Screenshot.Cancelled) {

            Quickshell.execDetached(["rm", tempPath])
            outputPath = ""
            captureScale = 1.0
            scrreenshot = null

            state = Screenshot.Idle
        }
    }

    readonly property bool running: state !== Screenshot.Idle
    readonly property bool ready: state === Screenshot.Selecting

    property string tempPath: Quickshell.cachePath(`temp-screenshot.png`)
    property string outputPath: ""
    property real captureScale: 1.0

    property S.Screenshot scrreenshot: null

    function start(s: S.Screenshot): bool {
        if (running || !s) return false

        scrreenshot = s

        captureScale = Hyprland.monitorFor(s.screen)?.scale ?? 1.0

        state = Screenshot.Capturing

        screenshot.execute(s.screen, tempPath)

        return true
    }

    function cancel() {
        if (!running || state === Screenshot.Cancelled) return
        if (state === Screenshot.Capturing && screenshot.running) {
            screenshot.signal(9)
        }
        if (state === Screenshot.Cropping && screenshotProcess.running) {
            screenshotProcess.signal(9)
        }
        if (state === Screenshot.Selecting) {
            scrreenshot.close()
        }
        state = Screenshot.Cancelled
    }

    Process {
        id: screenshot
        running: false

        function execute(screen: ShellScreen, path: string) {
            var command = ["grim", "-g", `${screen.x},${screen.y} ${screen.width}x${screen.height}`, path]
            screenshot.exec(command)
        }

        onExited: (exitCode, exitStatus) => {
            if (root.state !== Screenshot.Capturing) return

            if (exitCode !== 0) {
                root.state = Screenshot.Failed
                notifyProcess.execute("Screenshot failed to capture")
                return
            }

            root.state = Screenshot.Selecting

            root.scrreenshot.open()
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

    function processScreenshot(target: vector4d) {
        if (!ready) return

        root.scrreenshot.close()

        const scaledTarget = target.times(captureScale)

        const picturesDir = Quickshell.env("HOME") + "/Pictures/Screenshots"
        const timestamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_hh-mm-ss")
        outputPath = `${picturesDir}/Screenshot-${timestamp}_${Math.floor(Math.random() * 1000000)}.png`

        state = Screenshot.Cropping

        screenshotProcess.command = ["sh", "-c",
            `magick "${tempPath}" -crop ${scaledTarget.z}x${scaledTarget.w}+${scaledTarget.x}+${scaledTarget.y} "${outputPath}"`
        ]

        screenshotProcess.running = true
    }

    Process {
        id: screenshotProcess
        running: false

        onExited: (exitCode, exitStatus) => {
            if (root.state !== Screenshot.Cropping) return
            if (exitCode !== 0) {
                root.state = Screenshot.Failed
                notifyProcess.execute("Screenshot failed to crop")
                return
            }
            
            //console.log(root.outputPath)
            Quickshell.execDetached(["sh", "-c", `wl-copy --type image/png < "${root.outputPath}"`])
            notifyProcess.execute("Screenshot saved to clipboard", root.outputPath)

            root.state = Screenshot.Completed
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
        
        function execute(text: string, path = "") {
            var command = ["notify-send", "-a", "quickshell", "-c", "screenshot", "-u", "low"]
            if (path !== "") {
                command.push("-i", path)
            }
            command.push(text)
            notifyProcess.exec(command)
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.log("Process failed:", exitCode)
            }
        }
    }
}