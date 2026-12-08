-- Clock widget: date + time, hover reveals everything; left-click toggles the date, right-click toggles seconds.
-- Ticks once a second only while seconds are visible, otherwise once a minute (on the minute).

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local date_width = 84
local time_width = 48          -- "HH:MM"
local time_seconds_width = 70  -- "HH:MM:SS"
local border_extra = 10

-- == State ==
local show_seconds = false
local show_date = true
local hovering = false
local tick_version = 0

-- == Items ==
local clockBorder = sbar.add("item", constants.items.CALENDAR .. ".border", {
    position = "right",
    icon = { drawing = false },
    padding_left = -(date_width + time_width + border_extra),
    label = {
        width = date_width + time_width + border_extra,
        color = settings.colors.transparent,
    },
    background = {
        drawing = true,
        border_color = settings.colors.clk,
    },
})

sbar.add("item", constants.items.CALENDAR .. ".spacer", {
    position = "right",
    width = 10,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = false },
})

local clock = sbar.add("item", constants.items.CALENDAR, {
    position = "right",
    icon = {
        font = { size = settings.dimens.text.label, style = "bold" },
        padding_right = 0,
        width = date_width,
        align = "right",
        color = settings.colors.clk,
    },
    label = {
        width = time_width,
        color = settings.colors.clk,
    },
    padding_left = 9 + settings.dimens.graphics.background.border_width * 2,
    padding_right = -1,
    background = { drawing = false },
})

-- == Actions ==
local function seconds_visible()
    return show_seconds or hovering
end

local function layout()
    local icon_width = (show_date or hovering) and date_width or 0
    local label_width = seconds_visible() and time_seconds_width or time_width
    local border_width = icon_width + label_width + border_extra

    ui.animate(function()
        clock:set({ icon = { width = icon_width }, label = { width = label_width } })
        clockBorder:set({ padding_left = -border_width, label = { width = border_width } })
    end)
end

local function update()
    clock:set({ icon = os.date("%a %b %d"), label = os.date("%H:%M:%S") })
end

-- Restarts the tick chain, so a change of mode takes effect immediately.
local function schedule()
    tick_version = tick_version + 1
    local mine = tick_version

    local function tick()
        if mine ~= tick_version then return end
        update()
        sbar.delay(seconds_visible() and 1 or (60 - os.time() % 60), tick)
    end

    tick()
end

-- == Events ==
clock:subscribe("mouse.entered", function()
    hovering = true
    layout()
    schedule()
end)

clock:subscribe("mouse.exited", function()
    hovering = false
    layout()
    schedule()
end)

clock:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then
        show_date = not show_date
    elseif env.BUTTON == "right" then
        show_seconds = not show_seconds
    end
    layout()
    schedule()
end)

-- == Init ==
schedule()
