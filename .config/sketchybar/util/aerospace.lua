-- One shared window-manager query for every item that needs window/workspace data.
--
-- Backend-agnostic since the AeroSpace -> Rift swap: when Rift is running its
-- state is read via `rift-cli query workspaces`; otherwise the original
-- AeroSpace queries are used. Same TSV shape either way (@@-separated, with an
-- extra Rift window-id JSON column in the Rift branch), so items and the
-- sketchybar event names (aerospace_workspace_change / front_app_switched)
-- did not have to change, and reverting the WM needs no bar changes.
--
-- Several events usually fire together (workspace change + front app change + window change). They are
-- coalesced into a single shell call that answers everything at once, instead of each item running its own.
--
--   aerospace.state   = { workspace, focused_id, windows = { { workspace, id, rift_id, app, title }, ... },
--                         layout_order = { window-id, ... },
--                         paths = { [window-id] = { container-id, ... } } }  -- root first, parent last
--   aerospace.subscribe(fn)   fn(state) runs after every refresh (and once straight away if data exists)
--   aerospace.refresh()       request a refresh (coalesced)
--   aerospace.focus_window(w) focus window w ({ id = window-server-id, rift_id = rift JSON id })
--   aerospace.close_window(w) close window w

local constants = require("constants")

local M = {}

M.state = { workspace = nil, focused_id = nil, windows = {} }

local listeners = {}
local populated = false
local running, queued, scheduled = false, false, false

-- Rift branch emits 5 TSV columns per window (workspace, window-server-id, app, rift-id JSON, title);
-- the AeroSpace fallback emits the original 4. apply() understands both.
-- A fourth section carries the container tree in layout order: window-server-id and its
-- ancestor container ids, root first and parent last, joined by "/" (empty in the
-- AeroSpace fallback). The full path (not just the parent) is what lets the bar
-- handle containers nested inside containers.
local command = "out=$(/opt/homebrew/bin/rift-cli query workspaces 2>/dev/null); "
    .. "if [ -n \"$out\" ]; then printf '%s' \"$out\" | /opt/homebrew/bin/jq -r '"
    .. "([.[] | select(.is_active)][0].name // \"\"), \"@@\", "
    .. "([.[] | .windows[]? | select(.is_focused) | .window_server_id] | .[0] // \"\"), \"@@\", "
    .. "([.[] as $w | $w.windows[]? | [$w.name, (.window_server_id|tostring), .app_name, (.id|tojson), .title] | @tsv] | .[])'; "
    .. "echo '@@'; "
    .. "/opt/homebrew/bin/rift-cli query layout 2>/dev/null | /opt/homebrew/bin/jq -r '"
    .. "def walk($path): if .node_type == \"window\" then [.window_id.idx, ($path | join(\"/\"))] | @tsv "
    .. "else .node_id as $id | .children[] | walk($path + [$id]) end; "
    .. "(.container_tree | walk([])), "
    .. "(.floating_windows[]? | [((.window_id.idx) // .idx), \"floating\"] | @tsv)'; "
    .. "else aerospace list-workspaces --focused 2>/dev/null; echo '@@'; "
    .. "aerospace list-windows --focused --format '%{window-id}' 2>/dev/null; echo '@@'; "
    .. "aerospace list-windows --monitor focused --format '%{workspace}\t%{window-id}\t%{app-name}\t%{window-title}' 2>/dev/null; echo '@@'; fi"

local function apply(output)
    local workspace_part, focus_part, windows_part, layout_part =
        output:match("^(.-)@@\n(.-)@@\n(.-)@@\n(.*)$")
    if not workspace_part then
        workspace_part, focus_part, windows_part = output:match("^(.-)@@\n(.-)@@\n(.*)$")
    end

    -- Split on tabs (not a single pattern) so the Rift branch's extra rift-id
    -- column and titles containing tabs both survive.
    local function split_tabs(line)
        local fields, start = {}, 1
        while true do
            local tab = line:find("\t", start, true)
            if not tab then
                fields[#fields + 1] = line:sub(start)
                break
            end
            fields[#fields + 1] = line:sub(start, tab - 1)
            start = tab + 1
        end
        return fields
    end

    local windows = {}
    for line in (windows_part or ""):gmatch("[^\r\n]+") do
        local f = split_tabs(line)
        if #f >= 4 and f[2]:match("^%d+$") then
            local rift_id, title
            if #f >= 5 then
                rift_id = f[4]
                title = table.concat(f, "\t", 5)
            else
                title = f[4]
            end
            windows[#windows + 1] = { workspace = f[1], id = f[2], rift_id = rift_id, app = f[3], title = title }
        end
    end

    -- Container paths, in layout order: window -> ancestor container ids from the
    -- workspace root down to its parent. Sharing a parent means sharing a
    -- container; comparing paths tells how high up two windows split apart.
    local layout_order, paths = {}, {}
    for line in (layout_part or ""):gmatch("[^\r\n]+") do
        local f = split_tabs(line)
        if f[1] and f[1]:match("^%d+$") then
            layout_order[#layout_order + 1] = f[1]
            local path = {}
            for id in (f[2] or ""):gmatch("%d+") do path[#path + 1] = id end
            paths[f[1]] = paths[f[1]] or path -- a floating window may be listed twice
        end
    end

    M.state = {
        workspace = workspace_part and workspace_part:match("%S+") or nil,
        focused_id = focus_part and focus_part:match("%d+") or nil,
        windows = windows,
        layout_order = layout_order,
        paths = paths,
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
    sbar.delay(0, function()
        scheduled = false
        if running then
            queued = true
        else
            run()
        end
    end)
end

-- Rift first (window-server-id for close, rift JSON id for focus), AeroSpace
-- fallback so the same bar keeps working after a WM revert.
function M.focus_window(w)
    if w.rift_id and w.rift_id ~= "" then
        sbar.exec("/opt/homebrew/bin/rift-cli execute window focus --window-id '" .. w.rift_id .. "' 2>/dev/null || aerospace focus --window-id " .. w.id, M.refresh)
    else
        sbar.exec("aerospace focus --window-id " .. w.id, M.refresh)
    end
end

function M.close_window(w)
    sbar.exec("/opt/homebrew/bin/rift-cli execute window close --window-server-id " .. w.id .. " 2>/dev/null || aerospace close --quit-if-last-window --window-id " .. w.id, M.refresh)
end

function M.subscribe(fn)
    table.insert(listeners, fn)
    if populated then fn(M.state) end
end

local watcher = sbar.add("item", { drawing = false, updates = true })
watcher:subscribe(constants.aerospace_events, M.refresh)

M.refresh()

return M
