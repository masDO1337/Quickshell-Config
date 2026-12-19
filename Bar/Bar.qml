import Quickshell
import QtQuick.Layouts
import QtQuick
import qs.Common
import "Blocks" as Blocks

PanelWindow {
    id: bar

    property alias appLauncher: appLauncher
    property alias powerMenu: powerMenu
    property alias sound: sound

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 30
    color: Theme.background

    margins.top: -implicitHeight

    SequentialAnimation {
        running: true
        PauseAnimation { duration: 500 }
        NumberAnimation {
            target: bar
            property: "margins.top"
            to: 0
            duration: Theme.animationNormal
        }
    }

    RowLayout {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: 8
        spacing: 4
        
        Blocks.AppLauncher { id: appLauncher }
        Blocks.Clock {}
        Blocks.Updates {}
        Blocks.Workspaces {}
    }

    RowLayout {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 4

        Blocks.MprisPlayer {}
        Blocks.ActiveWorkspace {}
        Blocks.Notifications {}
    }

    RowLayout {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.rightMargin: 8
        spacing: 4
        
        Blocks.ServerStatus {}
        Blocks.SystemTray {}
        Blocks.Network {}
        Blocks.Bluetooth {}
        Blocks.PowerProfile {}
        Blocks.Battery {}
        Blocks.Brightness {}
        Blocks.Sound { id: sound }
        Blocks.PowerMenu { id: powerMenu }
    }
}