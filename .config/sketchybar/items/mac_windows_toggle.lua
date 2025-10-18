local constants = require("constants")
local settings = require("config.settings")

local state_file = os.getenv("HOME") .. "/.dotfiles/.config/startup.txt"

local function read_state()
    local file = io.open(state_file, "r")
    if file then
        local content = file:read("*l")
        file:close()
        return tonumber(content) or 0
    else
        return 0
    end
end

local function write_state(state)
    local file = io.open(state_file, "w")
    if file then
        file:write(tostring(state))
        file:close()
    end
end

local current_state = read_state()

sbar.add("event", constants.events.SWAP_MAC_AND_WINDOWS)

local mac_windows_toggle = sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE, {
    position = "e",
    icon = {
        string = settings.icons.text.windows,
        font = { size = "14.0" },
    },
    label = {
        width = 0,
        padding_left = 0,
        color = settings.colors.white,
        string = "Windows",
        font = { size = "12.0" },
    },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.white,
    },
    padding_left = 10,
})

sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE .. ".padding", {
    width = settings.dimens.padding.label
})

mac_windows_toggle:subscribe("mouse.entered", function(env)
    sbar.animate("tanh", 15, function()
        mac_windows_toggle:set({
            -- background = {
            --     color = { alpha = 1.0 },
            --     border_color = { alpha = 0.5 },
            -- },
            -- icon = { color = settings.colors.black },
            label = {
                -- color = settings.colors.black,
                width = "dynamic"
            },
        })
    end)
end)

mac_windows_toggle:subscribe("mouse.exited", function(env)
    sbar.animate("tanh", 15, function()
        mac_windows_toggle:set({
            -- background = {
            --     color = { alpha = 0.0 },
            --     border_color = { alpha = 0.0 },
            -- },
            -- icon = { color = settings.colors.white },
            label = { width = 0 },
        })
    end)
end)

mac_windows_toggle:subscribe("mouse.clicked", function(env)
    sbar.exec(
        "sed -i '' 's/^outer\\.bottom = .*/outer.bottom = 40/' ~/.config/aerospace/aerospace.toml && aerospace reload-config"
    )
    sbar.exec(
        "sketchybar -m --query bar | jq -r '.items[]' | xargs -I{} sketchybar -m --set {} drawing=off updates=false ; yabai -m config menubar_opacity 1.0")
    sbar.exec("sketchybar --bar color=0xff000000")
    sbar.exec("sketchybartwo --bar hidden=off")
    write_state(1)
    current_state = 1
end)

if current_state == 0 then
    sbar.exec("sketchybartwo --bar hidden=on")
    sbar.exec(
        "sed -i '' 's/^outer\\.bottom = .*/outer.bottom = 7/' ~/.config/aerospace/aerospace.toml && aerospace reload-config && yabai -m config menubar_opacity 0.0"
    )
    sbar.exec("sketchybar --bar color=0x00000000")
else
    sbar.exec("sketchybartwo --bar hidden=off")
    sbar.exec(
        "sed -i '' 's/^outer\\.bottom = .*/outer.bottom = 40/' ~/.config/aerospace/aerospace.toml && aerospace reload-config"
    )
    sbar.exec("sketchybar --bar color=0xff000000")
    sbar.delay(0.1, function()
        sbar.exec(
            "sketchybar -m --query bar | jq -r '.items[]' | xargs -I{} sketchybar -m --set {} drawing=off updates=false && yabai -m config menubar_opacity 1.0")
    end)
end

-- local state_file_2 = os.getenv("HOME") .. "/.dotfiles/.config/mac_fullscreen_state.txt"

-- -- Helper: read current state
-- local function read_state_2()
--     local file = io.open(state_file_2, "r")
--     if not file then return false end
--     local content = file:read("*a")
--     file:close()
--     return content:match("true") ~= nil
-- end

-- -- Helper: write new state
-- local function write_state_2(value)
--     local file = io.open(state_file_2, "w")
--     if file then
--         file:write(value and "true" or "false")
--         file:close()
--     end
-- end

-- -- Initialize from file or default to false
-- local is_fullscreen = read_state_2()

-- mac_windows_toggle:subscribe("actual_fullscreen", function(env)
--     if not is_fullscreen then
--         -- Enter fullscreen
--         sbar.exec([[
--             sed -i '' \
--                 -e 's/^outer\.top = .*/outer.top = 0/' \
--                 -e 's/^outer\.bottom = .*/outer.bottom = 0/' \
--                 -e 's/^outer\.left = .*/outer.left = 0/' \
--                 -e 's/^outer\.right = .*/outer.right = 0/' \
--                 ~/.config/aerospace/aerospace.toml && \
--             aerospace reload-config
--         ]])
--         sbar.exec([[
--             sketchybar -m --query bar | jq -r '.items[]' | \
--             xargs -I{} sketchybar -m --set {} drawing=off updates=false
--             sketchybar --bar color=0xff000000
--         ]])
--         is_fullscreen = true
--         write_state_2(true)
--     else
--         -- Exit fullscreen
--         sbar.exec([[
--             sed -i '' \
--                 -e 's/^outer\.top = .*/outer.top = 7/' \
--                 -e 's/^outer\.bottom = .*/outer.bottom = 7/' \
--                 -e 's/^outer\.left = .*/outer.left = 7/' \
--                 -e 's/^outer\.right = .*/outer.right = 7/' \
--                 ~/.config/aerospace/aerospace.toml && \
--             aerospace reload-config
--         ]])
--         sbar.reload()
--         is_fullscreen = false
--         write_state_2(false)
--     end
-- end)
