-- Memory usage as a vertical bar: height proportional to used percentage.

-- == Modules ==
local settings = require("config.settings")
local constants = require("constants")
local ui = require("config.ui")

-- == Items ==
ui.container_gap("stat.gap_net_mem", "q", settings.dimens.container.gap)
local memory = ui.vbar("stat.memory", { stagger = 0.04 })

-- == Events ==
memory:subscribe("memory_update", function(env)
    local used = tonumber(env.used_ram) or 0
    ui.vbar_set(memory, used / 100)
end)

-- == Init ==
sbar.exec("killall memory_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/memory_load/bin/memory_load memory_update " .. constants.refresh.stats .. " &")
