require("install.sbar")

sbar = require("sketchybar")

sbar.begin_config()
sbar.hotload(false)

require("constants")
require("config")
require("bar")
require("default")
require("items")

sbar.end_config()
sbar.event_loop()
