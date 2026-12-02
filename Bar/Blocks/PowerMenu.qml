import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.Common.UI as UI

Item {
    id: root
    Layout.fillHeight: true
    Layout.preferredWidth: box.implicitWidth
    
    signal toggle()

    UI.BarButton {
        id: box
        anchors.centerIn: parent
        source: Qt.resolvedUrl(Quickshell.shellPath("Icons/system-power.svg"))
        onClicked: () => root.toggle()
    }
}