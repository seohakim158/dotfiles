-- "Geek" toggle: shows/hides the system-stat graphs (cpu, memory, network, ssd).
-- They also hide while a front-app pill is hovered, because its label pushes everything to the right.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")
local bus = require("util.bus")

-- == Config ==
local geek_items = {
    "cpu.user",
    "cpu.sys",
    "cpu.background",
    "memory",
    "memory.background",
    "wifi.Up",
    "wifi.Down",
    "wifi.background",
    "ssd",
    "ssd.background",
}

-- == State ==
local visible = true
local pinned_hidden = false -- hidden with the toggle: stays hidden until toggled back
local version = 0           -- invalidates a pending delayed show

-- == Items ==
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
    padding_left = 3,
    padding_right = 10,
})

-- == Actions ==
local function set_visible(show)
    if visible == show then return end
    visible = show

    geek_toggle:set({ icon = show and settings.icons.text.minus or settings.icons.text.plus })
    ui.animate(function()
        for _, name in ipairs(geek_items) do
            sbar.set(name, { drawing = show })
        end
    end)
end

local function hide()
    version = version + 1
    set_visible(false)
end

local function show()
    version = version + 1
    if pinned_hidden then return end

    local mine = version
    sbar.delay(0.3, function()
        if mine == version then set_visible(true) end
    end)
end

-- == Events ==
bus.on("geek_hide", hide)
bus.on("geek_show", show)

-- Same thing for scripts that trigger the sketchybar events from outside.
geek_toggle:subscribe("geek_off", hide)
geek_toggle:subscribe("geek_on", show)

ui.hover_fill(geek_toggle)

geek_toggle:subscribe("mouse.clicked", function()
    pinned_hidden = not pinned_hidden
    version = version + 1
    set_visible(not pinned_hidden)
end)
