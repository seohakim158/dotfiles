-- Network rates as two vertical bars (upload, download), log-scaled so
-- typical rates stay visible: fraction = log(rate) / log(cap).

-- == Modules ==
local settings = require("config.settings")
local constants = require("constants")
local ui = require("config.ui")

-- == Config ==
local interface = constants.network_interface
local cap_kbps = settings.dimens.stats.network_cap_kbps
local log_cap = math.log(cap_kbps + 1, 10)

-- == Helpers ==
-- Turns "<arrow>012 KBps" into kilobytes per second.
local function rate_kbps(rate)
    local num, unit = rate:match("([%d%.]+)%s*(%a+)")
    local value = tonumber(num) or 0
    if unit == "MBps" then return value * 1024
    elseif unit == "GBps" then return value * 1024 * 1024
    elseif unit == "KBps" then return value
    else return 0 end
end

local function fraction(kbps)
    return math.log(kbps + 1, 10) / log_cap
end

-- == Items ==
-- 'q' items stack right-to-left, so create the download bar first: visually
-- the order left-to-right is upload, download.
ui.container_gap("stat.gap_disk_net", "q", settings.dimens.container.gap)
local down = ui.vbar("stat.network_down", { stagger = 0.12 })
ui.container_gap("stat.gap_net_inner", "q", settings.dimens.stats.inner_gap)
local up = ui.vbar("stat.network_up", { stagger = 0.08 })

-- == Events ==
local network = { up = up, down = down }
network.up:subscribe("network_update", function(env)
    local up_fraction = fraction(rate_kbps(env.upload or ""))
    local down_fraction = fraction(rate_kbps(env.download or ""))
    ui.vbar_set(up, up_fraction)
    ui.vbar_set(down, down_fraction)
end)

-- == Init ==
sbar.exec("killall network_load >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/network_load/bin/network_load " ..
    interface .. " network_update " .. constants.refresh.stats .. " &")
