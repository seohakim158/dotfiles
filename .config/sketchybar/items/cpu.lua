-- CPU usage as a vertical bar: height proportional to load percentage.

-- == Modules ==
local settings = require("config.settings")
local constants = require("constants")
local ui = require("config.ui")

-- == Items ==
-- 'q' items stack right-to-left: the gap created before the bar ends up to
-- its right, the pad created after it ends up at the container's left edge.
ui.container_gap("stat.gap_mem_cpu", "q", settings.dimens.container.gap)
local cpu = ui.vbar("stat.cpu")
ui.container_gap("stat.pad_l", "q", settings.dimens.container.padding)

-- == Events ==
cpu:subscribe("cpu_update", function(env)
    local load = tonumber(env.total_load) or 0
    ui.vbar_set(cpu, load / 100)
end)

-- == Init ==
sbar.exec("killall cpu_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/cpu_load/bin/cpu_load cpu_update " .. constants.refresh.stats .. " &")
