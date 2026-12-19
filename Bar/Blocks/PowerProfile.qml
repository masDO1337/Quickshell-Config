import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs.Common.UI as UI

Item {
    id: root
    Layout.fillHeight: true
    Layout.preferredWidth: box.implicitWidth

    UI.BarButton {
        id: box
        anchors.centerIn: parent
        source: (
            PowerProfiles.degradationReason !== PerformanceDegradationReason.None
            ? Qt.resolvedUrl(Quickshell.shellPath("Icons/software-update-urgent.svg"))
            : PowerProfiles.profile === PowerProfile.PowerSaver
            ? Qt.resolvedUrl(Quickshell.shellPath("Icons/power-profile-power-saver.svg"))
            : PowerProfiles.profile === PowerProfile.Performance
            ? Qt.resolvedUrl(Quickshell.shellPath("Icons/power-profile-performance.svg"))
            : Qt.resolvedUrl(Quickshell.shellPath("Icons/power-profile-balanced.svg"))
        )
        text: mouse.containsMouse ? PowerProfile.toString(PowerProfiles.profile) : ""
        textColor: "#F3D9A6"
        onClicked: () => {
            if (PowerProfiles.hasPerformanceProfile) {
                PowerProfiles.profile = (PowerProfiles.profile + 1) % 3
            } else {
                PowerProfiles.profile = (PowerProfiles.profile + 1) % 2
            }
        }
    }
}