-- Container behind the system stats (the items themselves live in cpu/memory/network/storage).

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")

-- == Container ==
ui.container("STATS_CONTAINER", {
    "stat.pad_l", "stat.cpu", "stat.gap_mem_cpu", "stat.memory", "stat.gap_net_mem",
    "stat.network_up", "stat.gap_net_inner", "stat.network_down", "stat.gap_disk_net",
    "stat.disk", "stat.pad_r",
})
ui.header("STATS_HEADER", settings.icons.text.headers.stats, "q")
