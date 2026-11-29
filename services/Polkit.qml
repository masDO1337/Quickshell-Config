
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Polkit
import "../Dialog/Components"

Singleton {
    id: root

    readonly property AuthFlow flow: agent.flow

    property PolkitAgent agent: PolkitAgent {
        onAuthenticationRequestStarted: {
            root.beginAuthentication()
        }
    }

    property Message authenticationMessage: Message {
        title: "Authentication required"
        acceptText: "Authenticate"
        cancelText: "Cancel"

        inputs: [
            Input {
                name: "response"
                prompt: "Password"
                isPassword: true
                focus: true
                required: false
            }
        ]

        cancellableWhileProcessing: true

        responseCallback: response => {
            const flow = root.flow

            if (!flow || flow.isCompleted)
                return

            if (!response.accepted) {
                flow.cancelAuthenticationRequest()
                return
            }

            root.authenticationMessage.inputs[0].value = ""

            if (flow.isResponseRequired)
                flow.submit(response.data.response)
        }
    }

    function beginAuthentication() {
        if (!flow)
            return

        const m = authenticationMessage

        m.clear()
        m.message = flow.message
        m.icon = Quickshell.iconPath(
            flow.iconName || "dialog-password"
        )

        if (!Dialog.request(m)) {
            flow.cancelAuthenticationRequest()
            return
        }

        syncFlow()
    }

    function syncFlow() {
        const f = flow
        const m = authenticationMessage

        if (!f || f.isCompleted ||
            Dialog.message !== m)
            return

        const input = m.inputs[0]

        input.prompt = f.inputPrompt
        input.isPassword = !f.responseVisible

        m.setSupplementaryMessage(
            f.supplementaryMessage,
            f.supplementaryIsError
        )

        if (f.isResponseRequired) {
            m.state = f.supplementaryIsError
                ? Message.Error
                : Message.Waiting
        } else {
            m.state = Message.Processing
        }
    }

    function finishAuthentication() {
        console.log("done")
        Dialog.accept(authenticationMessage, "Password was accepted")
    }

    property Connections flowConnections: Connections {
        target: root.flow

        function onIsResponseRequiredChanged() {
            root.syncFlow()
        }

        function onInputPromptChanged() {
            root.syncFlow()
        }

        function onResponseVisibleChanged() {
            root.syncFlow()
        }

        function onSupplementaryMessageChanged() {
            root.syncFlow()
        }

        function onSupplementaryIsErrorChanged() {
            root.syncFlow()
        }

        function onAuthenticationFailed() {
            root.authenticationMessage.inputs[0].value = ""
            root.syncFlow()
        }

        function onAuthenticationSucceeded() {
            root.finishAuthentication()
        }

        function onAuthenticationRequestCancelled() {
            root.finishAuthentication()
        }
    }
}
