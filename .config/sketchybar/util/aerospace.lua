-- One shared aerospace query for every item that needs window/workspace data.
--
-- Several events usually fire together (workspace change + front app change + window change). They are
-- coalesced into a single shell call that answers everything at once, instead of each item running its own.
--
--   aerospace.state   = { workspace, focused_id, windows = { { workspace, id, app, title }, ... } }
--   aerospace.subscribe(fn)   fn(state) runs after every refresh (and once straight away if data exists)
--   aerospace.refresh()       request a refresh (coalesced)

local constants = require("constants")

local M = {}

M.state = { workspace = nil, focused_id = nil, windows = {} }

local listeners = {}
local populated = false
local running, queued, scheduled = false, false, false

local command = table.concat({
    "aerospace list-workspaces --focused 2>/dev/null",
    "echo '@@'",
    "aerospace list-windows --focused --format '%{window-id}' 2>/dev/null",
    "echo '@@'",
    "aerospace list-windows --monitor focused --format '%{workspace}\t%{window-id}\t%{app-name}\t%{window-title}' 2>/dev/null",
}, "; ")

local function apply(output)
    local workspace_part, focus_part, windows_part = output:match("^(.-)@@\n(.-)@@\n(.*)$")

    local windows = {}
    for line in (windows_part or ""):gmatch("[^\r\n]+") do
        local workspace, id, app, title = line:match("^([^\t]*)\t(%d+)\t([^\t]*)\t(.*)$")
        if id then
            windows[#windows + 1] = { workspace = workspace, id = id, app = app, title = title }
        end
    end

    M.state = {
        workspace = workspace_part and workspace_part:match("%S+") or nil,
        focused_id = focus_part and focus_part:match("%d+") or nil,
        windows = windows,
    }
    populated = true

    for _, fn in ipairs(listeners) do fn(M.state) end
end

local function run()
    running = true
    sbar.exec(command, function(output)
        running = false
        apply(output or "")
        if queued then
            queued = false
            run()
        end
    end)
end

function M.refresh()
    if scheduled then return end
    scheduled = true
    sbar.delay(0.03, function()
        scheduled = false
        if running then
            queued = true
        else
            run()
        end
    end)
end

function M.subscribe(fn)
    table.insert(listeners, fn)
    if populated then fn(M.state) end
end

local watcher = sbar.add("item", { drawing = false, updates = true })
watcher:subscribe(constants.aerospace_events, M.refresh)

M.refresh()

return M
