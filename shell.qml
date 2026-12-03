//@ pragma UseQApplication
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import qs.services as Services

ShellRoot {
    id: root

    Component.onCompleted: {
        void Services.Polkit.agent
    }

    property list<ScreenContext> screens: []

    function add(screen: ScreenContext) {
        screens.push(screen)
    }

    function remove(screen: ScreenContext) {
        const index = screens.indexOf(screen)
        if (index !== -1) screens.splice(index, 1)
    }
    
    function getScreen(): ScreenContext{
        for (let screen of screens) {
            if (Hyprland.focusedMonitor == Hyprland.monitorFor(screen.modelData)) return screen
        }
        return null
    }

    IpcHandler {
        target: "toggle"
        function power() {
            const screen = root.getScreen()
            if (!screen) return
            screen.powerMenu.toggle()
        }

        function launcher() {
            const screen = root.getScreen()
            if (!screen) return
            screen.appLauncher.toggle()
        }

        function screenshot() {
            const screen = root.getScreen()
            if (!screen) return
            screen.screenshot.toggle()
        }

        function wallpapers() {
            const screen = root.getScreen()
            if (!screen) return
            screen.wallpapers.toggle()
        }
        
        function sound() { 
            const screen = root.getScreen()
            if (!screen) return
            screen.bar.sound.toggle()
        }
    }

    Variants {
        model: Quickshell.screens

        ScreenContext {
            id: screenContext
            Component.onCompleted: root.add(screenContext)
            Component.onDestruction: root.remove(screenContext)
        }
    }
}
