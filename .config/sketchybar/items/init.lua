-- Loads every bar item. Order matters: it sets the left-to-right creation order.

-- Left side
require("items.borders")
require("items.apple")
require("items.windows")
require("items.spaces")
require("items.front_apps")

-- Theme switcher and system stats
require("items.mac_windows_toggle")
require("items.geek")
require("items.cpu")
require("items.memory")
require("items.network")
require("items.storage")

-- Right side widgets
require("items.widgets")
