local settings = require("config.settings")

local mem_color = settings.colors.gra3
local used_ram = 0
local used_swap = 0
local is_hovering = false
local visible = true

local ram_back = sbar.add("item", "memory.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra2,
        height = 30,
        drawing = true,
    },
    width = 44,
    padding_right = 8,
})

local ram = sbar.add("graph", "memory", 50, {
    position = "q",
    graph = { color = settings.colors.gra3 },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
    },
    icon = { drawing = false },
    label = {
        string = "mem ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 5,
    },
    padding_right = -42,
    update_freq = 3,
})

local function set_label(show_swap)
    if show_swap then
        ram:set({
            label = {
                string = string.format("%s - %02d%%", settings.icons.text.geek.swap, used_swap),
                color = mem_color,
            },
        })
    else
        ram:set({
            label = {
                string = string.format("%s - %02d%%", settings.icons.text.geek.mem, used_ram),
                color = mem_color,
            }
        })
        ram_back:set({ background = { border_color = mem_color } })
    end
end

sbar.exec(
    "killall memory_load >/dev/null; $CONFIG_DIR/helpers/event_providers/memory_load/bin/memory_load memory_update 3.0 &")

ram:subscribe("memory_update", function(env)
    if not visible then return end

    used_ram = tonumber(env.used_ram)
    used_swap = tonumber(env.used_swap)

    if used_ram >= 70 then
        mem_color = settings.colors.gra1
    elseif used_ram >= 30 then
        mem_color = settings.colors.gra2
    else
        mem_color = settings.colors.gra3
    end

    ram:push({ used_ram / 100 })
    ram:set({ graph = { color = mem_color } })

    if not is_hovering then
        set_label(false)
    end
end)

ram:subscribe("mouse.entered", function()
    is_hovering = true
    set_label(true)
end)

ram:subscribe("mouse.exited", function()
    is_hovering = false
    set_label(false)
end)
