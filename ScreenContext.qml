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
    Notifications { targetScreen: root.modelData }

    property Bar bar: Bar { screen: root.modelData }
    property Wallpaper wallpaper: Wallpaper { screen: root.modelData }
    property Screenshot screenshot: Screenshot { screen: root.modelData }

    property LazyLoader wallpapers: LazyLoader {
        id: wallpapersLoader

        function toggle() {
            if (!active)
                active = true

            item.toggle()
        }

        Wallpapers {
            screen: root.modelData
            currentWallpaper: root.wallpaper

            onVisibleChanged: {
                if (!visible)
                    wallpapersLoader.active = false
            }
        }
    }

    property LazyLoader appLauncher: LazyLoader {
    id: launcherLoader

        activeAsync: true

        function toggle() {
            item.toggle()
        }

        AppLauncher {
            screen: root.modelData
        }
    }

    Connections {
        target: root.bar.appLauncher

        function onToggle() {
            root.appLauncher.toggle()
        }
    }

    property LazyLoader powerMenu: LazyLoader {
        id: powerLoader

        function toggle() {
            if (!active)
                active = true

            item.toggle()
        }

        PowerMenu {
            screen: root.modelData
        }
    }

    Connections {
        target: root.bar.powerMenu

        function onToggle() {
            root.powerMenu.toggle()
        }
    }
}