pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking
import "../Dialog/Components"

Singleton {
    id: root

    property WifiNetwork network: null
    
    property Message message: Message {
        title: "Wi-Fi password"
        message: `Enter password for network: ${root.network?.name}`
        supplementaryMessage: ""
        inputs: [
            Input {
                name: "psk"
                prompt: "Password: "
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

    function requestPsk(n: WifiNetwork) {

        network = n
        message.cancel()
        Dialog.request(message)
    }

    Connections {
        target: root.network

        function onConnectionFailed(reason) {
            if (reason === ConnectionFailReason.NoSecrets) {
                Dialog.error(root.message, `Incorrect PSK to ${root.network.name}`)
                root.network.forget()   
            }
        }

        function onConnectedChanged() {
            if (root.network.connected)
                Dialog.accept(root.message, `Connected to ${root.network.name}`)
                root.network = null
        }
    }
}