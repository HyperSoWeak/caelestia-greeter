-- Minimal Hyprland config used only to host the Quickshell greeter.

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.666667,
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")
-- The greeter user has HOME=/, so Qt cannot create its shader cache there
hl.env("XDG_CACHE_HOME", "/tmp/greeter-cache")

hl.config({
    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
    },
    animations = {
        enabled = false,
    },
    input = {
        kb_layout = "us",
        touchpad  = {
            natural_scroll = true,
        },
    },
})

hl.on("hyprland.start", function ()
    hl.exec_cmd("qs -p /etc/greetd/greeter > /tmp/greeter.log 2>&1; hyprctl dispatch 'hl.dsp.exit()'")
end)
