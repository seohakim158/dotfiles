local settings = require("config.settings")

local cpu_color = settings.colors.green
local last_total = 0
local last_temp = "??C"
local is_hovering = false

sbar.exec("killall cpu_load >/dev/null; $CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load cpu_update 3.0 &")

local cpu_sys = sbar.add("graph", "cpu.sys", 50, {
    position = "q",
    graph = { color = settings.colors.blue },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
        padding_left = 0,
    },
})

local cpu_user = sbar.add("graph", "cpu.user", 50, {
    position = "q",
    graph = { color = settings.colors.red },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
    },
    icon = { drawing = false },
    label = {
        string = "cpu ??%",
        font = { size = 10.0 },
        align = "right",
        padding_right = 0,
        width = 0,
        y_offset = 7,
    },
    padding_left = 5,
    padding_right = -71,
})

local function set_label()
    if is_hovering then
        cpu_user:set({
            label = {
                string = string.format("%s - %s", settings.icons.text.geek.temp, last_temp),
                color = cpu_color,
            },
        })
    else
        cpu_user:set({
            label = {
                string = string.format("%s - %02d%%", settings.icons.text.geek.cpu, last_total),
                color = cpu_color,
            },
        })
    end
end

cpu_user:subscribe("cpu_update", function(env)
    local user = tonumber(env.user_load)
    local sys = tonumber(env.sys_load)
    local total = tonumber(env.total_load)
    local temp = tonumber(env.temp)

    last_total = total
    last_temp = temp and (temp .. "C") or "??C"

    cpu_user:push({ user / 100 })
    cpu_sys:push({ sys / 100 })

    if total >= 70 then
        cpu_color = settings.colors.red
    elseif total >= 30 then
        cpu_color = settings.colors.yellow
    else
        cpu_color = settings.colors.green
    end

    set_label()
end)

cpu_user:subscribe("mouse.entered", function()
    is_hovering = true
    set_label()
end)

cpu_user:subscribe("mouse.exited", function()
    is_hovering = false
    set_label()
end)

cpu_user:subscribe("mouse.clicked", function()
    sbar.exec("open -a 'Activity Monitor'")
end)
