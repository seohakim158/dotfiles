local constants = require("constants")
local settings = require("config.settings")

local items_visible = true
local clicked = false
local menu = false

local geek_items = {
    "cpu.user",
    "cpu.sys",
    "cpu.background",
    "memory",
    "memory.background",
    "wifi.Up",
    "wifi.Down",
    "wifi.graph_up",
    "wifi.graph_down",
    "wifi.background",
    "ssd",
    "ssd.detail",
}

local geek_toggle = sbar.add("item", "geek.toggle", {
    position = "q",
    icon = {
        string = settings.icons.text.minus,
        color = settings.colors.acc1,
    },
    label = { drawing = false },
    background = {
        drawing = true,
        border_color = settings.colors.acc1,
    },
    padding_left = 0,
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

geek_toggle:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function()
        geek_toggle:set({
            icon = { color = settings.colors.black },
            background = { color = settings.colors.with_alpha(settings.colors.acc2, 1.0) }
        })
    end)
end)

geek_toggle:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, function()
        geek_toggle:set({
            icon = { color = settings.colors.acc1 },
            background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.0) }
        })
    end)
end)

geek_toggle:subscribe("mouse.clicked", function()
    if menu then return end
    items_visible = not items_visible
    clicked = not clicked

    if items_visible then
        sbar.trigger("geek_on")
    else
        sbar.trigger("geek_off")
    end
end)
