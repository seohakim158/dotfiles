-- Disk usage as a vertical bar: height proportional to used percentage.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")
local constants = require("constants")

-- == Config ==
-- 'q' items stack right-to-left and this file loads first, so this gap ends up
-- between the stats and the notch.
ui.container_gap("STATS_NOTCH_GAP", "q")
ui.container_gap("stat.pad_r", "q", settings.dimens.container.padding)

local poll_seconds = constants.refresh.disk

-- == Items ==
local disk = ui.vbar("stat.disk", { update_freq = poll_seconds })

-- == Events ==
local function poll()
    sbar.exec("df -H /System/Volumes/Data | awk 'NR==2 { print $5 }'", function(output)
        local capacity = tonumber((output or ""):match("(%d+)%%"))
        if not capacity then return end
        ui.vbar_set(disk, capacity / 100)
    end)
end

disk:subscribe({ "routine", "system_woke" }, poll)

-- == Init ==
poll()
