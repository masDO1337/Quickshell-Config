pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Qt.labs.folderlistmodel

Singleton {
    id: root

    readonly property string wallpaperDir: Quickshell.env("HOME") + "/Pictures/Wallpaper"

    property FolderListModel wallpaperModel: FolderListModel {
        folder: Qt.resolvedUrl(root.wallpaperDir)
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
    }

    property FolderListModel liveWallpaperModel: FolderListModel {
        folder: Qt.resolvedUrl(root.wallpaperDir)
        nameFilters: ["*.mp4", "*.mkv", "*.webm"]
    }

    property FolderListModel liveGifWallpaperModel: FolderListModel {
        folder: Qt.resolvedUrl(root.wallpaperDir)
        nameFilters: ["*.gif"]
    }

    property FolderListModel shaderWallpaperModel: FolderListModel {
        folder: Qt.resolvedUrl(root.wallpaperDir)
        nameFilters: ["*.qsb"]
    }

    property list<FolderListModel> allWallpaperModel: [wallpaperModel, liveWallpaperModel, liveGifWallpaperModel, shaderWallpaperModel]

    property var screens: ({})

    readonly property FileView screensStatusFile: FileView {
        path: Quickshell.cachePath("screens-status.json")

        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoaded: {
            if (adapter.screens === undefined) {
                adapter.screens = {}
                writeAdapter()
            }
            root.screens = Object.assign({}, adapter.screens)
        }

        JsonAdapter {
            id: adapter
            property var screens: ({})
        }
    }

    function get(name) {
        if (!screens.hasOwnProperty(name)) return ""

        if (screens[name].mode === "random") return getRandomFilePath()
        if (screens[name].mode === "file") return screens[name].path
        if (screens[name].mode === "none") return ""
        return ""
    }

    function getMode(name) : bool {
        const s = Object.assign({}, adapter.screens)
        if (s.hasOwnProperty(name) === false) return "none"
        return s[name].mode
    }

    function save(name: string, mode = "none", path = "") {
        if (!name || !( mode === "none" || mode === "random" || mode === "file" )) return

        if (screens.hasOwnProperty(name)) {
            screens[name].mode = mode
            screens[name].path = mode === "file" ? path : ""
        } else screens[name] = { mode: mode, path: path }

        adapter.screens = Object.assign({}, screens)
    }

    function getRandomFilePath(): string {

        if (wallpaperModel.count === 0)
            return ""

        const index = Math.floor(Math.random() * wallpaperModel.count)
        const path = wallpaperModel.get(index, "filePath")

        return path !== undefined ? path.toString() : ""
    }
}