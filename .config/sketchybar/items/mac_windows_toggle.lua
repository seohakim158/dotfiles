local constants = require("constants")
local settings = require("config.settings")

local state_file = os.getenv("HOME") .. "/.dotfiles/.config/startup.txt"
local theme_file = os.getenv("HOME") .. "/.dotfiles/.config/theme.txt"

local theme_buttons_config = {
    { theme = "normal",     text = "Normal",     color = 0xfffab387 },
    { theme = "catppuccin", text = "Catppuccin", color = 0xFFB7E0FF },
    { theme = "dull",       text = "Dull",       color = 0xffA0A0A0 },
    { theme = "waves",      text = "Waves",      color = 0xff98CDF5 },
    { theme = "tahoe",      text = "Tahoe",      color = 0xffd8d9ff },
    { theme = "blur",       text = "Blur",       color = 0xffa74410 }
}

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

local function write_theme(theme_name)
    local file = io.open(theme_file, "w")
    if file then
        file:write(theme_name)
        file:close()
    end
end

local current_state = read_state()

local mac_windows_toggle = sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE, {
    position = "e",
    icon = {
        string = settings.icons.text.change,
        color = settings.colors.acc1,
        font = { size = 14.0 },
    },
    label = {
        width = 0,
        padding_left = 0,
        color = settings.colors.acc1,
        string = "Themes",
        font = { size = "12.0" },
    },
    background = {
        drawing = true,
        border_color = settings.colors.acc1,
    },
    padding_left = 10,
})

sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE .. ".padding", {
    width = settings.dimens.padding.label
})

local popupWidth = 150
local toggleBracket = sbar.add("bracket", constants.items.MAC_WINDOWS_TOGGLE .. ".bracket", { mac_windows_toggle.name },
    {
        popup = {
            align = "center",
            background = {
                drawing = true,
                color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
                border_color = settings.colors.acc1,
            },
        },
    })

sbar.add("item", {
    position = "popup." .. toggleBracket.name,
    background = { height = 25 },
    icon = {
        align = "center",
        string = "Select Theme",
        font = { size = 12, style = "bold" },
        width = popupWidth,
        color = settings.colors.text,
    },
    label = { drawing = false },
})

local function createThemeButton(config)
    local button = sbar.add("item", {
        position = "popup." .. toggleBracket.name,
        icon = {
            align = "left",
            string = "●",
            color = config.color,
            font = { size = 16.0 },
            padding_left = 15,
            padding_right = 0,
        },
        label = {
            align = "left",
            string = config.text,
            color = settings.colors.text,
            font = { size = 12.0 },
        },
        padding_left = 1,
        width = popupWidth,
    })

    button:subscribe("mouse.entered", function()
        button:set({ background = { color = settings.colors.with_alpha(config.color, 0.4) } })
    end)

    button:subscribe("mouse.exited", function()
        button:set({ background = { color = settings.colors.transparent } })
    end)

    button:subscribe("mouse.clicked", function()
        switchTheme(config.theme)
    end)

    return button
end

local theme_buttons = {}
for _, config in ipairs(theme_buttons_config) do
    table.insert(theme_buttons, createThemeButton(config))
end

local zen_button = sbar.add("item", constants.items.MAC_WINDOWS_TOGGLE .. ".zen", {
    position = "popup." .. toggleBracket.name,
    icon = {
        align = "left",
        string = settings.icons.text.peace,
        color = 0xFFDCC8FF,
        font = { size = 12.0 },
        padding_left = 13,
        padding_right = 0,
    },
    label = {
        align = "left",
        string = "Zen",
        color = settings.colors.text,
        font = { size = 12.0 },
    },
    padding_left = 1,
    width = popupWidth,
})

local windows_mode_button = sbar.add("item", {
    position = "popup." .. toggleBracket.name,
    icon = {
        align = "left",
        string = settings.icons.text.windows,
        color = settings.colors.text,
        font = { size = 12.0 },
        padding_left = 15,
        padding_right = 0,
    },
    label = {
        align = "left",
        string = "Windows",
        color = settings.colors.text,
        font = { size = 12.0 },
    },
    padding_left = 1,
    width = popupWidth,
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

local function togglePopup()
    local popup = toggleBracket:query().popup
    local shouldDraw = popup.drawing == "off"

    local bgColor = shouldDraw
        and settings.colors.with_alpha(settings.colors.acc1, 0.3)
        or settings.colors.with_alpha(settings.colors.acc1, 0.0)

    sbar.animate("tanh", 15, function()
        mac_windows_toggle:set({ background = { color = bgColor } })
    end)

    if shouldDraw then
        toggleBracket:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            toggleBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }
                }
            })
        end)
    else
        sbar.animate("tanh", 15, function()
            toggleBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) }
                }
            })
        end)
        sbar.delay(0.2, function()
            toggleBracket:set({ popup = { drawing = false } })
        end)
    end
end

mac_windows_toggle:subscribe("mouse.clicked", function()
    togglePopup()
end)

local function closePopup()
    sbar.animate("tanh", 15, function()
        toggleBracket:set({
            popup = {
                background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) }
            }
        })
        mac_windows_toggle:set({ background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.0) } })
    end)
    sbar.delay(0.2, function()
        toggleBracket:set({ popup = { drawing = false } })
    end)
end

function switchTheme(themeName)
    write_theme(themeName)

    local colors_path = os.getenv("HOME") .. "/.config/sketchybar/config/colors.lua"
    sbar.exec(string.format(
        "sed -i '' 's/^local theme = .*/local theme = %s/' %s",
        themeName,
        colors_path
    ))

    sbar.exec("sketchybar --reload")

    closePopup()
end

zen_button:subscribe("mouse.entered", function()
    zen_button:set({
        background = { color = 0x66DCC8FF }
    })
end)

windows_mode_button:subscribe("mouse.entered", function()
    windows_mode_button:set({
        background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.4) }
    })
end)

zen_button:subscribe("mouse.exited", function()
    zen_button:set({
        background = { color = settings.colors.transparent }
    })
end)

windows_mode_button:subscribe("mouse.exited", function()
    windows_mode_button:set({
        background = { color = settings.colors.transparent }
    })
end)

local zen_mode = false
local zen_keep = { "widgets.clock", "widgets.clock.spacer", "widgets.clock.border", "apple", "mac_windows_toggle",
    "mac_windows_toggle.zen", "popup.mac_windows_toggle.bracket" }

zen_button:subscribe("mouse.clicked", function()
    if zen_mode == false then
        zen_mode = true
        local keep_args = table.concat(zen_keep, " ")
        sbar.exec([[
            sketchybar -m --query bar | jq -r '.items[]' | while read item; do
                case "]] .. keep_args .. [[" in
                    *"$item"*) continue ;;
                    *) sketchybar -m --set "$item" drawing=off updates=false ;;
                esac
            done
        ]])
        sbar.trigger("popup_escape")
    else
        zen_mode = false
        sbar.exec("sketchybar --reload")
    end
end)

windows_mode_button:subscribe("mouse.clicked", function()
    sbar.exec(
        "sed -i '' 's/^outer\\.bottom = .*/outer.bottom = 40/' ~/.config/aerospace/aerospace.toml && aerospace reload-config"
    )
    sbar.exec(
        "sketchybar -m --query bar | jq -r '.items[]' | xargs -I{} sketchybar -m --set {} drawing=off updates=false")
    sbar.exec("sketchybar --bar color=0xff000000")
    sbar.exec("sketchybartwo --bar hidden=off")
    write_state(1)
    current_state = 1

    closePopup()
end)

mac_windows_toggle:subscribe("popup_escape", function()
    sbar.animate("tanh", 15, function()
        toggleBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
        mac_windows_toggle:set({ background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.0) } })
    end)
    sbar.delay(0.2, function()
        toggleBracket:set({ popup = { drawing = false } })
    end)
end)

if current_state == 0 then
    sbar.exec("sketchybartwo --bar hidden=on")
    sbar.exec(
        "sed -i '' 's/^outer\\.bottom = .*/outer.bottom = 7/' ~/.config/aerospace/aerospace.toml && aerospace reload-config"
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
            "sketchybar -m --query bar | jq -r '.items[]' | xargs -I{} sketchybar -m --set {} drawing=off updates=false")
    end)
end
