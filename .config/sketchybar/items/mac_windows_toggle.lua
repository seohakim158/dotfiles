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

local mac_windows_toggle = sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE, {
    position = "e",
    icon = {
        string = settings.icons.text.windows,
        font = { size = 14.0 },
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

mac_windows_toggle:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function()
        mac_windows_toggle:set({
            label = {
                width = "dynamic"
            },
        })
    end)
end)

mac_windows_toggle:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, function()
        mac_windows_toggle:set({
            label = { width = 0 },
        })
    end)
end)

mac_windows_toggle:subscribe("mouse.clicked", function()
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
