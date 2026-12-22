-- Clock widget: date and time as YY.MM.DD HH.MM.SS, ticking every second.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
-- (widths are dynamic: the texts are monospaced, so nothing needs reserving)

-- == Items ==
local clock = sbar.add("item", constants.items.CALENDAR, {
    position = "right",
    icon = {
        font = { size = settings.dimens.text.label, style = settings.fonts.styles.bold },
        padding_left = 0,
        padding_right = 0,
        color = settings.colors.white,
    },
    label = {
        padding_left = 6,
        padding_right = 0,
        color = settings.colors.white,
    },
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
    background = { drawing = false },
})

sbar.add("bracket", constants.items.CALENDAR .. ".bracket", { clock.name }, {
    background = ui.container_style(),
})

ui.header("widgets.clock.header", settings.icons.text.headers.clock)

-- == Actions ==
local function update()
    clock:set({ icon = os.date(constants.clock_format.date), label = os.date(constants.clock_format.time) })
end

-- == Events ==
clock:subscribe("system_woke", update)

-- == Init ==
-- Re-sync to the wall-clock second boundary every tick (via date +%N,
-- plus a small epsilon so we land just after the boundary) instead of
-- chaining fixed 1s delays, whose per-tick overhead would otherwise
-- accumulate and leave the clock increasingly late.
local function tick()
    update()
    sbar.exec("date +%s.%N", function(output)
        local now = tonumber(output)
        if not now then
            sbar.delay(1, tick)
            return
        end
        local delay = 1 - (now - math.floor(now)) + 0.01
        sbar.delay(delay, tick)
    end)
end

tick()
