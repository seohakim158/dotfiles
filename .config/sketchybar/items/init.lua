-- Loads every bar item. Order matters: it sets the left-to-right creation order.

-- Left side
require("items.menu_bar")
require("items.windows")
require("items.spaces")
require("items.front_apps")
require("items.modifiers")

-- System stats
-- 'q' items stack right-to-left, so load them in reverse of the visual order
-- (cpu mem net ssd, left to right).
require("items.storage")
require("items.network")
require("items.memory")
require("items.cpu")
require("items.stats")

-- Right side widgets
require("items.widgets")
