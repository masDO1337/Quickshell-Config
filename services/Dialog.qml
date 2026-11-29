pragma Singleton

import QtQuick
import Quickshell
import "../Dialog/Components"

Singleton {
    id: root

    property Message message: null

    readonly property bool visible: message !== null

    property int closeDelay: 2000
    
    function request(m: Message): bool {
        if (!m || message !== null) return false

        timer.stop()

        m.open()
        message = m

        return true
    }

    function close() {
        timer.stop()
        message = null
    }

    function cancel() {
        const m = message

        if (!m || !m.canCancel)
            return

        m.cancel()

        if (message === m)
            close()
    }

    function accept(m: Message, text: string) {
        if (!m || message !== m)
            return

        if (m.state !== Message.Processing)
            return

        m.state = Message.Success
        m.setSupplementaryMessage(text, false)

        timer.restart()
    }

    function error(m: Message, text: string) {
        if (!m || message !== m)
            return

        if (m.state !== Message.Processing)
            return

        timer.stop()

        m.state = Message.Error
        m.setSupplementaryMessage(text, true)
    }

    property Timer timer: Timer {
        running: false
        interval: root.closeDelay
        onTriggered: root.close()
    }
}