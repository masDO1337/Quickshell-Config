pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

Singleton {
    id: root

    readonly property ListModel popups: ListModel {}
    readonly property int length: popups.count
    readonly property var history: cache.history
    readonly property int historyLength: history.length

    readonly property FileView file: FileView {
        path: Quickshell.cachePath("notifications.json")
        blockLoading: true
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: cache
            property var history: []
            property int maxHistory: 100
        }
    }

    function clear() {
        cache.history = []
    }

    function remove(index: int) {
        if (index >= 0 && index < historyLength)
            cache.history = history.filter((_, i) => i !== index)
    }

    function persistentImage(value: string): string {
        return value.startsWith("image://") || value.includes("/tmp/") ? "" : value
    }

    function remember(n: Notification, previous) {
        const records = previous ? history.filter(item => item !== previous) : history.slice()
        if (n.transient) {
            if (previous) cache.history = records
            return null
        }
        const snapshot = {
            summary: n.summary, body: n.body, appName: n.appName,
            image: persistentImage(n.image), appIcon: persistentImage(n.appIcon),
            urgency: n.urgency, time: new Date().toISOString()
        }
        cache.history = [snapshot, ...records].slice(0, Math.max(0, cache.maxHistory))
        return snapshot
    }

    readonly property NotificationServer server: NotificationServer {
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        keepOnReload: true

        onNotification: n => {
            n.tracked = true
            for (let i = 0; i < root.length; ++i) {
                const existing = root.popups.get(i).entry
                if (existing.notice === n) {
                    existing.refresh()
                    return
                }
            }
            const entry = entryFactory.createObject(root, { notice: n })
            root.popups.insert(0, { entry: entry })
            entry.refresh(n.lastGeneration)
        }
    }

    // One lifetime per message, independent of screen and delegate recreation.
    readonly property Component entryFactory: Component {
        QtObject {
            id: live
            required property Notification notice
            property var snapshot: null
            property bool hovered: false
            property real remaining: 1
            readonly property bool critical: notice.urgency === NotificationUrgency.Critical
            readonly property int timeout: critical || notice.expireTimeout === 0 ? 0
                : notice.expireTimeout > 0 ? Math.min(2147483647, Math.max(1, Math.round(notice.expireTimeout * 1000)))
                : notice.urgency === NotificationUrgency.Low ? 4000 : 6000

            function refresh(restored = false) {
                if (!notice?.tracked) return
                if (!restored) snapshot = root.remember(notice, snapshot)
                countdown.stop()
                remaining = 1
                if (timeout > 0) {
                    countdown.start()
                    if (hovered) countdown.pause()
                }
            }

            onHoveredChanged: {
                if (!countdown.running) return
                if (hovered) countdown.pause()
                else countdown.resume()
            }

            property NumberAnimation countdown: NumberAnimation {
                target: live
                property: "remaining"
                from: 1
                to: 0
                duration: live.timeout
                onFinished: live.notice?.expire()
            }

            property Connections events: Connections {
                target: live.notice
                // Clients can replace the content of an existing notification.
                function onSummaryChanged() { Qt.callLater(live.refresh) }
                function onBodyChanged() { Qt.callLater(live.refresh) }
                function onExpireTimeoutChanged() { Qt.callLater(live.refresh) }
                function onUrgencyChanged() { Qt.callLater(live.refresh) }
                function onTransientChanged() { Qt.callLater(live.refresh) }
                function onImageChanged() { Qt.callLater(live.refresh) }
                function onClosed(reason) {
                    live.countdown.stop()
                    for (let i = 0; i < root.length; ++i) {
                        if (root.popups.get(i).entry === live) {
                            root.popups.remove(i)
                            break
                        }
                    }
                    live.destroy()
                }
            }
        }
    }
}
