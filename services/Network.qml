pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking
import "../Dialog/Components"

Singleton {
    id: root

    property WifiNetwork network: null
    property string networkName: ""
    
    property Message message: Message {
        title: "Wi-Fi password"
        message: `Enter password for network: ${root.networkName}`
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
        networkName = n.name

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