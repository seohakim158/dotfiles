require("install.sbar")

sbar = require("sketchybar")

local constants = require("constants")

sbar.begin_config()
sbar.hotload(false)

for _, name in ipairs(constants.custom_events) do
    sbar.add("event", name)
end

require("bar")
require("default")
require("items")

sbar.end_config()
sbar.event_loop()
