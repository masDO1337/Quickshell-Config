import QtQuick
import Quickshell

// Message
QtObject {
    id: root

    enum State {
        Idle,
        Waiting,
        Processing,
        Success,
        Error,
        Cancelled
    }

    // Dialog properties
    property string title: "Title"
    property string message: "Message"
    property url icon: Qt.resolvedUrl(Quickshell.shellPath("Icons/dialog-question.svg"))
    property string acceptText: "Accept"
    property string cancelText: "Cancel"
    property bool cancellable: true

    // Supplementary information
    property bool supplementaryIsError: false
    property string supplementaryMessage: ""

    // Input fields
    property list<Input> inputs: []

    readonly property bool valid: inputs.every(input => input.valid)

    // Response handling
    property int state: Message.Idle
    property string responseMessage: ""
    property var responseCallback: null
    property bool cancellableWhileProcessing: false

    readonly property bool responseRequired: state === Message.Waiting || state === Message.Error

    readonly property bool processing: state === Message.Processing

    readonly property bool canSubmit: responseRequired && valid

    readonly property bool canCancel: cancellable && (responseRequired || (processing && cancellableWhileProcessing))

    function clear() {
        supplementaryIsError = false
        supplementaryMessage = ""
        responseMessage = ""
        state = Message.Idle

        for (const input of inputs) input.reset()
    }

    function open() {
        supplementaryIsError = false
        supplementaryMessage = ""
        responseMessage = ""
        state = Message.Waiting
    }

    function submit() {
        if (!canSubmit)
            return

        const data = Object.create(null)

        for (let i = 0; i < inputs.length; i++) {
            const input = inputs[i]
            const name = input.name || String(i)

            data[name] = input.value
        }

        supplementaryMessage = ""
        supplementaryIsError = false
        responseMessage = ""
        state = Message.Processing

        if (typeof responseCallback === "function") {
            responseCallback({
                accepted: true,
                data: data
            })
        }
    }

    function cancel() {
        if (!canCancel)
            return

        state = Message.Cancelled

        if (typeof responseCallback === "function") {
            responseCallback({
                accepted: false,
                data: {}
            })
        }
    }

    function setSupplementaryMessage(text, isError = false) {
        supplementaryMessage = text
        supplementaryIsError = isError
    }
}
