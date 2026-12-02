pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../Dialog/Components"

Singleton {
    id: root

    readonly property FileView file: FileView {
        path: Quickshell.cachePath("servers.json")

        watchChanges: true
        onFileChanged: reload()

        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property list<var> servers: []
        }

        onLoaded: root.check()
    }

    Timer {
        id: checkTimer
        interval: 300000 // 5 minute
        repeat: true
        running: root.file.adapter.servers.length > 0

        onTriggered: root.check()
    }

    property list<var> servers: file.adapter.servers
    property string activeServerId: ""
    property bool checkOne: false

    property Message message: Message {
        title: "Add Server"
        message: `Enter IP and Port for server`
        acceptText: "Add"
        inputs: [
            Input {
                name: "ip"
                prompt: "IP: "
                required: true
                isPassword: false
            },
            Input {
                name: "port"
                prompt: "Port: "
                defaultValue: "25565"
                required: true
                isPassword: false
            }
        ]
        responseCallback: response => {
            if (!response.accepted)
                return

            const matchIP = response.data.ip.match(/^(?:(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$/)
            const matchPort = response.data.port.match(/^(?:6553[0-5]|655[0-2]\d|65[0-4]\d{2}|6[0-4]\d{3}|[1-9]\d{0,3}|[1-5]\d{4})$/)

            if (!matchIP) {
                Dialog.error(root.message, "Invalid IP address")
                return
            }

            if (!matchPort) {
                Dialog.error(root.message, "Invalid port")
                return
            }

            for (const server of root.servers) {
                if (server.host === response.data.ip && Number(server.port) === Number(response.data.port)) {
                    Dialog.error(root.message, "Server is already in the list")
                    return
                }
            }

            var newServers = {
                host: response.data.ip,
                port: Number(response.data.port),
                lastChecked: null,
                latency: -1,
                checking: false,
                serverOn: false,
                mc: {}
            }

            if (root.file.adapter.servers === undefined) {
                root.file.adapter.servers = []
            }

            root.file.adapter.servers.push(newServers)

            Dialog.accept(root.message, `Server ${newServers.host}:${newServers.port} is added to the list!`)
        }
    }

    function addServer() {
        message.clear()
        Dialog.request(message)
    }

    function removeServer(index) {
        if (index < 0 || index >= root.servers.length) {
            console.log("Invalid server index:", index)
            return
        }

        root.file.adapter.servers.splice(index, 1)
    }

    function serverId(server): string {
        return `${server.host}:${Number(server.port)}`
    }

    function findServerIndex(id: string): int {
        for (let i = 0; i < servers.length; i++) {
            if (serverId(servers[i]) === id)
                return i
        }

        return -1
    }

    function check(index = 0, one = false) {
        if (index < 0 || index >= servers.length) return
        if (pcChecker.running || mcStatusProc.running) return

        activeServerId = serverId(servers[index])
        checkOne = one

        //console.log(`Run server check for index ${activeServerId}`)
        servers[index].checking = true
        mcStatusProc.execute(servers[index].host, servers[index].port)
    }

    function normalizeLatency(value): int {
        if (value == null || String(value).trim() === "")
            return -1

        const latency = Number(value)

        return Number.isFinite(latency) && latency >= 0
            ? Math.round(latency)
            : -1
    }

    Process {
        id: mcStatusProc
        running: false

        function execute(host, port) {
            var command = [
                Quickshell.shellPath("scripts/venv/bin/python"),
                Quickshell.shellPath("scripts/mcserver.py"),
                host,
                port
            ]
            mcStatusProc.exec(command)
        }

        property string buffer: ""

        stdout: SplitParser {
            onRead: line => {
                mcStatusProc.buffer += line
            }
        }

        onStarted: {
            buffer = ""
        }

        onExited: (exitCode, exitStatus) => {
            const index = root.findServerIndex(root.activeServerId)

            if (index === -1) return
            
            if (exitCode !== 0) {
                console.log("Process failed:", exitCode)
                root.servers[index].checking = false
                root.servers[index].mc = {
                    online: false,
                    error: "Process failed: " + exitCode
                }
                
                pcChecker.execute(root.servers[index].host)
                return
            }

            let mc

            try {
                mc = JSON.parse(buffer)
            } catch (error) {
                mc = {
                    online: false,
                    error: String(error)
                }
            }

            root.servers[index].mc = mc

            //console.log(`server index ${root.activeServerId} is ${mc.online ? "Online" : "Offline"}`)

            if (mc.online) {
                root.servers[index].lastChecked = new Date()
                root.servers[index].latency = root.normalizeLatency(mc.latency_ms)
                root.servers[index].serverOn = mc.online ?? false
                root.servers[index].checking = false

                if (index + 1 < root.servers.length && !root.checkOne) {
                    root.check(index + 1)
                }

                if (root.checkOne) root.checkOne = false

            } else {
                pcChecker.execute(root.servers[index].host)
            }
        }
    }

    Process {
        id: pcChecker
        running: false

        function execute(host) {
            var command = [
                "sh", "-c",
                "ping -c 1 -W 2 " + host + " | awk -F'time=' '/time=/{print $2}' | awk '{print $1}'"
            ]
            pcChecker.exec(command)
        }

        property string buffer: ""

        stdout: SplitParser {
            onRead: line => {
                pcChecker.buffer += line
            }
        }

        onStarted: {
            buffer = ""
        }

        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                console.log("Process failed:", exitCode)
            }

            const index = root.findServerIndex(root.activeServerId)

            if (index === -1) return

            //console.log(`server index ${root.serverIndex} is ${root.servers[index].serverOn ? "Live" : "Dead"}`)

            const ms = root.normalizeLatency(buffer)
            const online = exitCode === 0 && ms >= 0

            root.servers[index].serverOn = online
            root.servers[index].latency = online ? ms : -1

            root.servers[index].lastChecked = new Date()
            root.servers[index].checking = false

            if (index + 1 < root.servers.length && !root.checkOne) {
                root.check(index + 1)
            }

            if (root.checkOne) root.checkOne = false
        }
    }
}