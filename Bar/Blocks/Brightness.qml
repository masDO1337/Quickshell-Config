import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services as Services
import qs.Common.UI as UI

Item {
    id: root
    Layout.fillHeight: true
    Layout.preferredWidth: box.implicitWidth
    visible: Services.Brightness.available

    UI.BarButton {
        id: box
        anchors.centerIn: parent
        source: Qt.resolvedUrl(Quickshell.shellPath("Icons/brightness.svg"))
        text: Services.Brightness.brightness
        textColor: "#A6E1F3"
        onWheel: (event) => {
            if (Services.Brightness.available) {
                Services.Brightness.setBrightness( Services.Brightness.rawBrightness + (event.angleDelta.y / 120 * 5) )
            }
        }
    }
}