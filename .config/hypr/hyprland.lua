hl.monitor({
    output = "eDP-1",
    mode = "1920x1200@60",
    scale = "1",
})

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    hl.exec_cmd([[rclone copy "$HOME/.local/share/Terraria" "icloud:Terraria"]])
    hl.exec_cmd([[rclone mount "icloud:" "$HOME/Public" --vfs-cache-mode writes]])
    hl.exec_cmd("hyprpaper")
end)

hl.on("window.close", function(win)
    if win.class and win.class:lower():find("terraria", 1, true) then
        hl.exec_cmd([[bash -lc 'sleep 3; rclone copy "$HOME/.local/share/Terraria" "icloud:Terraria"']])
    end
end)


hl.config({

    dwindle = {
        preserve_split = true,
    },
    
    input = {
        kb_layout = "gb",
     },

    animations = {
        enabled = false,
    },

     general = {
         border_size = 0,
         gaps_in = 2,
         gaps_out = 2,
     },
})

local mainMod = "SUPER"

hl.bind(mainMod .. "+ T", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. "+ F", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. "+ R", hl.dsp.exec_cmd("flatpak run org.vinegarhq.Sober"))
hl.bind(mainMod .. "+ G", hl.dsp.exec_cmd("~/.local/bin/terraria"))
hl.bind(mainMod .. "+ S", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"))

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + ALT + " .. key,   hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(mainMod .. "+ left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. "+ right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. "+ up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. "+ down",  hl.dsp.focus({ direction = "down" }))

hl.bind("+ ALT + Q", hl.dsp.window.close())
hl.bind("+ ALT + J", hl.dsp.layout("togglesplit"))
hl.bind("+ ALT + W", hl.dsp.window.float({ action = "toggle" }))
hl.bind("+ ALT + RETURN", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

hl.bind("ALT + left", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { repeating = true })
hl.bind("ALT + right", hl.dsp.window.resize({ x = 20, y = 0, relative = true }), { repeating = true })
hl.bind("ALT + up", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { repeating = true })
hl.bind("ALT + down", hl.dsp.window.resize({ x = 0, y = 20, relative = true }), { repeating = true })
