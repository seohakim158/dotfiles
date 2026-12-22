-- Input source widget: "A" (English) or "한" (Korean), with a trailing
-- "*" while Karabiner's Arrow Mode is on.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local shell = require("util.shell")

-- == Config ==
local name = constants.items.INPUT_SOURCE

-- == State ==
local korean = false
local arrow_mode = false
local shown = nil

-- == Items ==
ui.container_gap("widgets.input_source.gap")

local input_source = sbar.add("item", name, {
    position = "right",
    update_freq = constants.refresh.input_source,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        string = "A",
        width = "dynamic",
        padding_left = 0,
        padding_right = 0,
        color = settings.colors.white,
    },
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
    background = { drawing = false },
})

sbar.add("bracket", name .. ".bracket", { input_source.name }, {
    background = ui.container_style(),
})

ui.header("widgets.input_source.header", settings.icons.text.headers.input_source, "right")

-- == Actions ==
local function render()
    local text = (korean and "한" or "A") .. (arrow_mode and "*" or "")
    if text == shown then return end
    shown = text
    input_source:set({ label = { string = text, width = "dynamic" } })
end

local function refresh()
    sbar.exec("im-select", function(output)
        local id = shell.trim(output)
        if id == "" then return end
        korean = id:lower():find("korean") ~= nil or id:lower():find("hangul") ~= nil
        render()
    end)
end

-- == Events ==
input_source:subscribe("routine", refresh)
input_source:subscribe("system_woke", refresh)
input_source:subscribe("arrow_mode_changed", function(env)
    arrow_mode = env.mode == "1"
    render()
end)

-- == Init ==
refresh()
