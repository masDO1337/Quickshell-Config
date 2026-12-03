import QtQuick
import Quickshell
import qs.Dialog
import qs.Notifications
import qs.Bar
import "Wallpaper"
import qs.Screenshot
import qs.AppLauncher
import qs.PowerMenu

Scope {
    id: root
    property ShellScreen modelData

    Dialog { screen: root.modelData }
    Notifications { screen: root.modelData }

    property Bar bar: Bar { screen: root.modelData }
    property Wallpaper wallpaper: Wallpaper { screen: root.modelData }
    property Screenshot screenshot: Screenshot { screen: root.modelData }

    property Wallpapers wallpapers: Wallpapers {
        screen: root.modelData
        currentWallpaper: root.wallpaper
    }

    property AppLauncher appLauncher: AppLauncher {
        screen: root.modelData

        Connections {
            target: root.bar.appLauncher
            function onToggle() { root.appLauncher.toggle() }
        }
    }

    property PowerMenu powerMenu: PowerMenu {
        screen: root.modelData

        Connections {
            target: root.bar.powerMenu
            function onToggle() { root.powerMenu.toggle() }
        }
    }
}