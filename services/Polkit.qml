pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Polkit
import "../Dialog/Components"

Singleton {
    id: root

    property AuthFlow flow: null

    property PolkitAgent agent: PolkitAgent {
        onAuthenticationRequestStarted: {
            root.flow = flow
            root.beginAuthentication()
        }
    }

    property Message message: Message {
        title: "Authentication required"
        icon: Quickshell.iconPath(root.flow?.iconName || "dialog-password")
        message: root.flow?.message ?? "Authentication is required"
        acceptText: "Authenticate"
        cancelText: "Cancel"

        inputs: [
            Input {
                name: "response"
                prompt: root.flow?.inputPrompt ?? "Password"
                isPassword: !root.flow?.responseVisible ?? true
                focus: true
                required: true
            }
        ]

        cancellableWhileProcessing: true

        responseCallback: response => {
            if (!root.flow || root.flow.isCompleted) {
                root.flow = null
                return
            }

            if (!response.accepted) {
                root.flow.cancelAuthenticationRequest()
                return
            }

            if (root.flow.isResponseRequired) root.flow.submit(response.data.response)
        }
    }

    function beginAuthentication() {
        if (!flow) return

        message.clear()

        if (!Dialog.request(message)) {
            flow.cancelAuthenticationRequest()
            return
        }

        syncSupplementary()
    }

    function syncSupplementary() {
        if (!flow || Dialog.message !== message)
            return

        message.setSupplementaryMessage(
            flow.supplementaryMessage ?? "",
            flow.supplementaryIsError ?? false
        )
    }

    function finishAuthentication(successful: bool) {
        root.message.inputs[0].value = ""

        if (Dialog.message === root.message) {
            if (successful) {
                Dialog.accept(root.message, "Authentication successful")
            } else {
                Dialog.close(root.message)
            }
        }

        root.flow = null
    }

    Connections {
        target: root.flow

        function onIsResponseRequiredChanged() {
            if (!root.flow || root.flow.isCompleted || Dialog.message !== root.message) return

            if (root.flow.isResponseRequired) {
                root.message.state = root.flow.failed ? Message.Error : Message.Waiting
            } else {
                root.message.state = Message.Processing
            }
        }

        function onSupplementaryMessageChanged() {
            root.syncSupplementary()
        }

        function onSupplementaryIsErrorChanged() {
            root.syncSupplementary()
        }

        function onAuthenticationFailed() {
            root.message.inputs[0].value = ""
            Dialog.error(root.message, "Authentication failed, try again")
        }

        function onAuthenticationSucceeded() {
            root.finishAuthentication(true)
        }

        function onAuthenticationRequestCancelled() {
            root.finishAuthentication(false)
        }
    }
}
