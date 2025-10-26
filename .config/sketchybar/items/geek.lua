local constants = require("constants")
local settings = require("config.settings")

local items_visible = true
local clicked = false
local menu = false
local zen_mode = false

local geek_items = {
    "cpu.user",
    "cpu.sys",
    "cpu.label",
    "memory",
    "wifi.Up",
    "wifi.Down",
    "wifi.graph_up",
    "wifi.graph_down",
    "ssd",
    "ssd.detail",
}

local zen_keep = { "widgets.clock", "widgets.clock.spacer", "widgets.clock.border", "apple", "geek.toggle" }

local geek_toggle = sbar.add("item", "geek.toggle", {
    position = "q",
    icon = {
        string = settings.icons.text.minus,
        color = settings.colors.acc1,
    },
    label = { drawing = false },
    padding_left = -12,
    padding_right = 10,
})

local function show_all()
    geek_toggle:set({ icon = settings.icons.text.minus })
    sbar.animate("tanh", 15, function()
        for _, name in ipairs(geek_items) do
            sbar.set(name, { drawing = true })
        end
    end)
end

local function hide_all()
    geek_toggle:set({ icon = settings.icons.text.plus })
    sbar.animate("tanh", 15, function()
        for _, name in ipairs(geek_items) do
            sbar.set(name, { drawing = false })
        end
    end)
end

local function enter_zen_mode()
    zen_mode = true
    geek_toggle:set({ icon = settings.icons.text.plus })
    local keep_args = table.concat(zen_keep, " ")
    sbar.exec([[
        sketchybar -m --query bar | jq -r '.items[]' | while read item; do
            case "]] .. keep_args .. [[" in
                *"$item"*) continue ;;
                *) sketchybar -m --set "$item" drawing=off updates=false ;;
            esac
        done
    ]])
end

local function exit_zen_mode()
    zen_mode = false
    geek_toggle:set({ icon = settings.icons.text.minus })
    sbar.exec("sketchybar --reload")
end

geek_toggle:subscribe("geek_on", function()
    if not clicked and not menu then
        sbar.delay(0.3, function() show_all() end)
    end
end)

geek_toggle:subscribe("geek_off", function()
    hide_all()
end)

geek_toggle:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
    menu = env.isShowingMenu == "on"
end)

geek_toggle:subscribe("mouse.clicked", function(env)
    if menu then return end
    if env.BUTTON == "right" then
        enter_zen_mode()
    else
        items_visible = not items_visible
        clicked = not clicked

        if items_visible then
            sbar.trigger("geek_on")
        else
            if zen_mode then
                exit_zen_mode()
            else
                sbar.trigger("geek_off")
            end
        end
    end
end)
