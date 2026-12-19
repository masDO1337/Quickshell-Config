# Quickshell Config

A personal [Quickshell](https://quickshell.org/) desktop for Hyprland on Arch Linux. Each monitor gets its own bar and wallpaper. Keyboard shortcuts open the launcher, sound panel, screenshot tool, wallpaper picker, or power menu on the focused monitor.

The bar shows workspaces, a clock, package updates, media controls, notification history, server status, and a system tray. It also provides controls for networking, Bluetooth, power profiles, brightness, and audio.

## Quick start

Start from a working Hyprland session. These commands use the default Quickshell config directory. If you already have a config there, keep it and use the alternate path below.

```sh
sudo pacman -S --needed git quickshell qt6-multimedia polkit
mkdir -p "$HOME/Pictures/Wallpaper" "$HOME/Pictures/Screenshots"
git clone https://github.com/masDO1337/Quickshell-Config.git "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell"
```

This config runs its own [notification server](services/Notifications.qml) and [Polkit agent](services/Polkit.qml). Stop any other notification daemon (such as Dunst) and graphical Polkit agent for this session before starting the shell.

Run `qs` in a terminal. Once the bar appears, try `qs ipc call toggle launcher` in a second terminal.

**Already using Quickshell?** Clone the repository to a separate directory and use [Quickshell’s path option](https://quickshell.org/docs/v0.3.2/guide/introduction/) for both launch and IPC. Stop your other shell first if it provides the same desktop services.

```sh
git clone https://github.com/masDO1337/Quickshell-Config.git "$HOME/Quickshell-Config"
qs -p "$HOME/Quickshell-Config/shell.qml"
```

For that installation, replace `qs` in the examples below with `qs -p "$HOME/Quickshell-Config/shell.qml"`.

## Hyprland shortcuts

For a default installation using `hyprland.conf`, add the lines you want. Skip `exec-once` if you already start Quickshell elsewhere. The bindings are examples and can be changed to avoid conflicts.

```ini
exec-once = qs

bind = SUPER, SPACE, exec, qs ipc call toggle launcher
bind = SUPER, V, exec, qs ipc call toggle sound
bind = , Print, exec, qs ipc call toggle screenshot
bind = SUPER, W, exec, qs ipc call toggle wallpapers
bind = SUPER SHIFT, E, exec, qs ipc call toggle power
```

All five commands use the [IPC handler](https://quickshell.org/docs/v0.3.2/types/Quickshell.Io/IpcHandler/) in [shell.qml](shell.qml). The first argument after `call` is the target (`toggle`), and the second is the function to run.

## Feature dependencies

Install the tools you need and make sure the corresponding services are running.

| Feature | Arch packages and setup |
| --- | --- |
| Audio and media | `pipewire` and `wireplumber` for audio, `pavucontrol` for the external mixer. Playback controls require an MPRIS player. |
| Network | `networkmanager` for [Quickshell.Networking](https://quickshell.org/docs/v0.3.2/types/Quickshell.Networking/Networking/), plus `iproute2` and `jq` to identify the active interface. Standalone iwd or systemd-networkd cannot populate the device list. |
| Bluetooth | `bluez` with the Bluetooth service running |
| Battery and power profiles | `upower` for battery status and `power-profiles-daemon` or a compatible provider for profiles |
| Brightness | `brightnessctl` and a writable backlight device. Scroll over the brightness icon to adjust it. |
| Package updates | `pacman-contrib` supplies `checkupdates`. AUR checks use `paru -Qua`, and the update action runs `paru` in `kitty`. |
| Screenshots | `grim`, `imagemagick`, `wl-clipboard`, and `libnotify` |
| Power menu | Lock runs `hyprlock`. Logout runs `uwsm stop` and assumes a UWSM session. Reboot and Power Off use `systemctl`. |
| Server status | `iputils` and `gawk` for ping checks, plus the Python environment below for Minecraft Java servers |

## Wallpapers

Place files directly in `~/Pictures/Wallpaper/`. Open the picker on the monitor you want to change, choose a category, and select a thumbnail. **Random** enables random selection. **Clear** restores the built-in ambient shader.

| Category | Supported files |
| --- | --- |
| Image | `.jpg`, `.jpeg`, `.png`, `.webp` |
| Video | `.mp4`, `.mkv`, `.webm` (muted and looping) |
| GIF | `.gif` |
| Shader | Compiled Qt fragment shaders (`.qsb`). Compile raw `.frag` files before adding them. |

The [wallpaper service](services/Wallpapers.qml) saves each monitor’s selection in `screens-status.json` in the Quickshell cache.

## Screenshots

Create the output directory with `mkdir -p ~/Pictures/Screenshots` if you skipped the default setup. Open the screenshot tool and drag to capture a region, or click a window to select it. Press **Esc** to cancel. The [capture service](services/Screenshot.qml) saves a PNG in `~/Pictures/Screenshots/` and copies it to the clipboard.

## Minecraft server status

The [server status service](services/ServerStatus.qml) runs [mcserver.py](scripts/mcserver.py) with the interpreter at `scripts/venv/bin/python`. Install `python` and `python-pip`, then run these commands from the repository root.

```sh
python -m venv scripts/venv
scripts/venv/bin/python -m pip install mcstatus
```

Click **+** on the bar to enter an IPv4 address and port. Once a server is listed, left-click it for details, right-click to refresh, or middle-click to add another server.

## Customization

- Edit [Common/Theme.qml](Common/Theme.qml) for shared colors and [Bar/Bar.qml](Bar/Bar.qml) to rearrange widgets.
- Change the commands in [PowerMenu/PowerMenu.qml](PowerMenu/PowerMenu.qml) if you use a different locker or session manager.
- Start with [ScreenContext.qml](ScreenContext.qml) to see how each monitor’s panels are created.
