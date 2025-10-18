local settings = require("config.settings")

local items_visible = true
local clicked = false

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

local geek_toggle = sbar.add("item", "geek.toggle", {
    position = "q",
    icon = {
        string = settings.icons.text.minus,
        color = settings.colors.white,
    },
    label = { drawing = false },
    padding_left = -12,
    padding_right = 10,
})

sbar.add("event", "geek_on")
sbar.add("event", "geek_off")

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

geek_toggle:subscribe("geek_on", function()
    if not clicked then show_all() end
end)

geek_toggle:subscribe("geek_off", function()
    hide_all()
end)

geek_toggle:subscribe("mouse.clicked", function()
    items_visible = not items_visible
    clicked = not clicked

    if items_visible then
        sbar.trigger("geek_on")
    else
        sbar.trigger("geek_off")
    end
end)
