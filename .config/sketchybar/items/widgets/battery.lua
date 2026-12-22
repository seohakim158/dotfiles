-- Battery widget: charge percentage, right click for the battery settings.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local bracket_name = constants.items.BATTERY .. ".bracket"

-- == Items ==
ui.container_gap("widgets.battery.gap")

local battery = sbar.add("item", constants.items.BATTERY, {
    position = "right",
    update_freq = constants.refresh.battery,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        string = "?",
        font = { size = settings.dimens.text.label },
        width = "dynamic",
        padding_left = 0,
        padding_right = 0,
    },
    background = { drawing = false },
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
})

sbar.add("bracket", bracket_name, { battery.name }, {
    background = ui.container_style(),
})

local batteryHeader = ui.header("widgets.battery.header", settings.icons.text.headers.battery, "right")

-- == Actions ==
local function updateBattery()
    sbar.exec("pmset -g batt", function(output)
        -- pmset prints "... 73%; charging; ..." (or discharging / charged /
        -- finishing charge / AC attached), so the field after the percentage
        -- is the charge status.
        local charge, status = (output or ""):match("(%d+)%%;([^;]+)")
        status = (status or ""):lower()
        local charging = status:find("^%s*charging") ~= nil or status:find("^%s*finishing charge") ~= nil

        battery:set({
            label = { string = charge and (charge .. (charging and "*" or "")) or "?", width = "dynamic" },
        })
    end)
end

-- == Events ==
battery:subscribe({ "routine", "power_source_change", "system_woke" }, updateBattery)

batteryHeader:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'x-apple.systempreferences:com.apple.Battery-Settings.extension'")
    end
end)

-- == Init ==
updateBattery()
