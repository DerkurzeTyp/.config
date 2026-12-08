-- Here are all Fules that are needed. I split them up into different files since it's easier to manage when it comes to bit configs :) 

-- Required Files (they all live in the same directory as the hyprland.lua so you can just write down their names)

-- Standard program variables to define things like your terminal and filemanager
require("programs")

-- Animations
require("looknfeel")

-- Lyout (dwindle etc.)
require("layout")

-- Monitor settings (scale, resolution etc.)
require("monitors")

-- Dunno rn
require("misc")

-- Environment variables (Cursor and stuff?)
require("env-var")

-- Autostart programs (hyprland, feh etc)
require("autostart")

-- Layerrules for windows?
require("layers")

-- Mouse and kb customization
require("inputs")

-- Keybinds for anything
require("binds")

-- Window and workspace rules
require("win&wor")

-- Right now I do not know what these permissions actually do... I will look into them but I cant say when that'll be. If youre interested you can look at the roadmap included in here where I write down my current progress and what I've done so far


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")
-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more


-- Roadmap --
--
-- This is my roadmap :D
--
-- [x] Change Keybinds
-- [x] Fix my monitors (thats specific for myself. Tinker with it as much as you want to)
-- [u] Customize animations in looknfeel
-- [u] Rice (Im currently unsure about this step since I don't know how and what to style into this configs. We'll see in the future
