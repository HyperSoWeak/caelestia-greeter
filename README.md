# caelestia-greeter

A [greetd](https://sr.ht/~kennylevinsen/greetd/) login screen written in [Quickshell](https://quickshell.org), styled to match the [Caelestia](https://github.com/caelestia-dots/shell) shell. It picks up your current Caelestia colour scheme and wallpaper.

> Unofficial personal project. Not affiliated with Caelestia.

## Features

- Blurred wallpaper, clock and date
- Username and password form; the username is pre-filled
- Session picker; click it to cycle through sessions
- Multi-monitor: wallpaper on every screen, form on the primary one
- Test mode for trying it out without greetd

## Requirements

- `greetd`
- `quickshell`
- Hyprland with Lua config support. `greeter.lua` is a minimal Hyprland config that hosts the greeter.
- Caelestia, optional. Without it the greeter falls back to its built-in colours and shows no wallpaper.

## Install

```bash
sudo ./install.sh
```

`install.sh` does the following:

1. Copies the QML files to `/etc/greetd/greeter/`.
2. Copies your current Caelestia `scheme.json` and wallpaper from `~/.local/state/caelestia/`. The `greeter` user can't read your home directory, so these have to be copied.
3. Writes `/etc/greetd/greeter/config.json` with you as the default user.
4. Installs `greeter.lua` and points `/etc/greetd/config.toml` at it. The first time it runs, it backs up the original as `config.toml.orig`.
5. Enables `greetd`.

Re-run it whenever you change your Caelestia scheme or wallpaper.

## Try it without logging out

```bash
qs -p ~/.config/quickshell/greeter
```

When no greetd socket is available, the greeter runs in test mode: the password `test` succeeds and `Esc` quits.

## Configuration

`install.sh` generates `/etc/greetd/greeter/config.json`:

```json
{
    "defaultUser": "you",
    "wallpaper": "wallpaper.webp",
    "sessions": [
        { "name": "Hyprland", "command": ["start-hyprland"] }
    ]
}
```

Add entries to `sessions` to offer more sessions in the picker.

Monitor scale, cursor theme and keyboard layout are set in `greeter.lua`. Edit them there, then re-run `install.sh`.

## Logs

Greeter output goes to `/tmp/greeter.log`.
