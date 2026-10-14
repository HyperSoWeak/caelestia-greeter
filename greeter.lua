-- Minimal Hyprland config used only to host the Quickshell greeter.

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.875,
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Ice")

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
