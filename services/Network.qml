pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.Dialog.Components

Singleton {
    id: root

    property string activeInterface: ""

    readonly property NetworkDevice activeDevice: Networking.devices.values.find(device => device.name === root.activeInterface) ?? null
    readonly property bool isWifi: activeDevice?.type === DeviceType.Wifi
    readonly property bool isWired: activeDevice?.type === DeviceType.Wired

    readonly property WifiNetwork activeNetwork: isWifi ? activeDevice?.networks.values.find(network => network.connected) : null
    readonly property string networkName: activeNetwork?.name ?? ""

    Process {
        id: routeProcess

        command: [
            "sh", "-c",
            "ip -j route get 1.1.1.1 | jq -r '.[0].dev // empty'"
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.activeInterface = text.trim()
            }
        }
    }

    function refresh() {
        if (routeProcess.running) return
        routeProcess.running = true
    }

    readonly property list<NetworkDevice> devices: Networking.devices.values

    onDevicesChanged: {
        refresh()
    }

    readonly property list<WifiDevice> wifiDevices: Networking.devices.values.filter(device => device.type === DeviceType.Wifi)
    property int selected: 0
    readonly property WifiDevice wifiDevice: wifiDevices[selected] ?? null

    readonly property bool canPrev: selected > 0
    readonly property bool canNext: selected < wifiDevices.length - 1

    function prevDevice() {
        selected = Math.max(selected - 1, 0)
    }
    function nextDevice() {
        selected = Math.min(selected + 1, wifiDevices.length - 1)
    }

    property WifiNetwork network: null
    property string ssidName: ""
    
    property Message message: Message {
        title: "Wi-Fi password"
        message: `Enter password for network: ${root.ssidName}`
        supplementaryMessage: ""
        inputs: [
            Input {
                name: "psk"
                prompt: "Password: "
                focus: true
                required: true
                isPassword: true
            }
        ]
        responseCallback: response => {
            if (!response.accepted){
                root.network = null
                return
            }
            root.network.connectWithPsk(response.data.psk)
        }
    }

    function requestPsk(n: WifiNetwork): bool {
        if (!n || Dialog.visible)
            return false

        message.clear()
        network = n
        ssidName = n.name

        if (!Dialog.request(message)) {
            network = null
            return false
        }

        return true
    }

    Connections {
        target: root.network

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets) {
                Dialog.error(root.message, `Incorrect PSK to ${root.network.name}`)
                root.network.forget()   
            }
            Dialog.error(root.message, `Failed to connect to ${root.network.name}: ${ConnectionFailReason.toString(reason)}`)
        }

        function onConnectedChanged() {
            if (!root.network?.connected) return

            Dialog.accept(root.message, `Connected to ${root.network.name}`)
            root.network = null
        }
    }
}