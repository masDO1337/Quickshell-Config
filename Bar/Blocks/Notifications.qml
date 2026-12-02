import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services as Services
import "../PopupWindows"
import qs.Common.UI as UI

Item {
    id: root
    Layout.fillHeight: true
    Layout.preferredWidth: box.implicitWidth

    signal toggle()

    UI.BarButton {
        id: box
        anchors.centerIn: parent

        source: Services.Notifications.historyLength === 0 ? Qt.resolvedUrl(Quickshell.shellPath("Icons/notification-none.svg")) : Qt.resolvedUrl(Quickshell.shellPath("Icons/notification-on.svg"))

        onClicked: () => notificationsPanel.toggle()
    }

    NotificationsPanel {
        id: notificationsPanel
        parentItem: root
    }
}