-- Keybinds --

-- Set mod-key (Super or windows key in this case). You can set it to alt aswell as ctrl I think
local mainMod = "SUPER"

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more

-- Open  a terminal
hl.bind(mainMod .. "+ Return", hl.dsp.exec_cmd(terminal))

-- Close a window
local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())

-- Shutdown hyprland
hl.bind(mainMod .. " + SHIFT + Q  ", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))

-- Open fileManager (look into programs.lua)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))

-- Toggle floating windows
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))

-- Launch menu of choice
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(menu))

-- Make the focused window a pseudo-window (basically windowed mode)
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())

-- Toggle split if your laout is set to dwindle
hl.bind(mainMod .. " + S", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Change Focus between windows with h, j, k, l. I use these bcz I use Vim btw. But you can use every key you'd like to. For the arrow keys you'd use something like right, left, up and down.
hl.bind(mainMod .. " + h",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j",  hl.dsp.focus({ direction = "down" }))

-- Switch between workspaces with SUPER + 1-9. Although I think 4 workspaces are enough for most people well keep it at 1-9 and delete the 10th. 
-- You can also move your focused window by using SUPER + SHIFT + 1-9 to the matching workspace.
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. i,     hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad or so called "special workspaces". Idk what they really do at the moment 
hl.bind(mainMod .. " + 0",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + 0", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with SUPER + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with SUPER + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
-- These are specific to laptops. If you dont use one you can ignore them
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
