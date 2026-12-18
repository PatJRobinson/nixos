hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
end)

hl.config({
    xwayland = { force_zero_scaling = true },
    cursor = {
        inactive_timeout = 5,
        hide_on_key_press = true,
        no_warps = true,
        warp_on_change_workspace = 0,
        warp_on_toggle_special = 0,
    },
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 2,
        col = { active_border = "rgb(a89984)", inactive_border = "rgba(595959aa)" },
        resize_on_border = false,
        allow_tearing = false,
        layout = layout,
    },
    decoration = {
        rounding = 0,
        rounding_power = 2,
        active_opacity = 1,
        inactive_opacity = 1,
        shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a },
        blur = { enabled = true, size = 3, passes = 1, vibrancy = 0.1696 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    master = {
        orientation = "center",
        mfact = 0.34,
        slave_count_for_center_master = 0,
        new_status = "slave",
        new_on_active = "after",
        smart_resizing = true,
    },
    misc = { force_default_wallpaper = 1, disable_hyprland_logo = true },
    input = {
        kb_layout = "us",
        kb_options = "caps:escape",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { natural_scroll = false },
    },
})
hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })

local dsp = hl.dsp
local function launch(keys, command)
    hl.bind(keys, dsp.exec_cmd(command))
end

launch("ALT + B", "pkill -SIGUSR1 waybar")
launch("ALT + D", "rofi -show drun")
launch("ALT + W", "rofi -show window")
launch("ALT + F", "nautilus")
launch("ALT + R", "wofi --show drun")
launch("ALT + SHIFT + L", "hyprlock")
launch("ALT + SHIFT + T", "ghostty")
launch("CTRL + SHIFT + T", "ghostty")
launch("ALT + SHIFT + F", "firefox")
launch("ALT + SHIFT + C", "ungoogled-chromium-wayland")
launch("ALT + SHIFT + B", "firefox -P personal")
launch("ALT + SHIFT + O", "obsidian-wayland")
launch("ALT + SHIFT + S", "steam")
launch("CTRL + SHIFT + S", "steam")
launch("ALT + SHIFT + M", "moonlight")

hl.bind("ALT + Return", dsp.layout("swapwithmaster"))
hl.bind("ALT + bracketleft", dsp.layout("swapprev"))
hl.bind("ALT + bracketright", dsp.layout("swapnext"))
hl.bind("ALT + Q", dsp.window.close())
hl.bind("ALT + M", dsp.exit())
hl.bind("ALT + V", dsp.window.float({ action = "toggle" }))
hl.bind("ALT + N", function()
    hl.dispatch(dsp.window.float({ action = "toggle" }))
    hl.dispatch(dsp.window.float({ action = "toggle" }))
end)
hl.bind("ALT + P", dsp.window.pseudo())
hl.bind("ALT + O", dsp.layout("togglesplit"))
hl.bind("ALT + mouse:272", dsp.window.drag(), { mouse = true })
hl.bind("ALT + mouse:273", dsp.window.resize(), { mouse = true })

-- Fullscreen a window on its own workspace, then return it on the next press.
local origins = {}
local fullscreen = dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" })
hl.bind("ALT + C", function()
    local win = hl.get_active_window()
    if not win or not win.workspace then return end
    local id = win.stable_id
    if origins[id] then
        if win.fullscreen ~= 0 then hl.dispatch(fullscreen) end
        hl.dispatch(dsp.window.move({ workspace = origins[id] }))
        origins[id] = nil
    else
        if win.workspace.windows > 1 then
            local ws = win.workspace
            origins[id] = ws.id > 0 and ws.id or ("name:" .. ws.name)
            hl.dispatch(dsp.window.move({ workspace = "emptynm" }))
        end
        hl.dispatch(fullscreen)
    end
end)
hl.on("window.close", function(win) origins[win.stable_id] = nil end)

for i = 1, 10 do
    local key = i % 10
    hl.bind("ALT + " .. key, dsp.focus({ workspace = i }))
    hl.bind("ALT + SHIFT + " .. key, dsp.window.move({ workspace = i }))
    if i < 10 then
        hl.bind("SUPER + ALT + " .. key, dsp.window.move({ workspace = i }))
    end
end
hl.bind("SUPER + ALT + right", dsp.window.move({ workspace = "r+1" }))
hl.bind("SUPER + ALT + left", dsp.window.move({ workspace = "r-1" }))
hl.bind("ALT + S", dsp.workspace.toggle_special("magic"))
hl.bind("ALT + mouse_down", dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + mouse_up", dsp.focus({ workspace = "e-1" }))

-- Each numbered workspace is the origin of an independent grid.
local function grid(dx, dy, edge)
    local ws = hl.get_active_workspace()
    if not ws then return end
    local base, x, y = ws.name:match("^grid%-(%d+)_(-?%d+)_(-?%d+)$")
    base = tonumber(base) or ws.id
    if not base or base < 1 or base > 10 then return end
    x, y = (tonumber(x) or 0) + dx, (tonumber(y) or 0) + dy
    local target = base
    if x ~= 0 or y ~= 0 then
        target = ("name:grid-%d_%d_%d"):format(base, x, y)
    end

    -- Keep the simulated mouse motion from changing focus during the switch.
    local follow = hl.get_config("input.follow_mouse")
    local focus = hl.get_config("misc.mouse_move_focuses_monitor")
    hl.config({ input = { follow_mouse = 0 }, misc = { mouse_move_focuses_monitor = false } })
    for _, leaf in ipairs({ "workspacesIn", "workspacesOut" }) do
        hl.animation({ leaf = leaf, enabled = true, speed = 2.5, bezier = "easeOutQuint", style = "slide " .. edge })
    end
    hl.dispatch(dsp.focus({ workspace = target }))
    hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
    hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
    hl.config({ input = { follow_mouse = follow }, misc = { mouse_move_focuses_monitor = focus } })
end

local function direction(key, arrow, dx, dy, edge)
    hl.bind("ALT + " .. key, dsp.focus({ direction = arrow }))
    hl.bind("ALT + " .. arrow, function() grid(dx, dy, edge) end)
end
direction("H", "left", -1, 0, "left")
direction("L", "right", 1, 0, "right")
direction("K", "up", 0, -1, "top")
direction("J", "down", 0, 1, "bottom")

hl.bind("XF86AudioRaiseVolume", dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  dsp.exec_cmd("~/.config/hypr/scripts/brightness_inc.sh"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", dsp.exec_cmd("~/.config/hypr/scripts/brightness_dec.sh"), { locked = true, repeating = true })
hl.bind("XF86AudioNext",  dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  dsp.exec_cmd("playerctl previous"),   { locked = true })
hl.window_rule({
    -- Ignore maximize requests from all apps.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})
