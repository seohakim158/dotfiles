-- One pill per window on the focused workspace; the focused window's pill expands to show its title.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local aerospace = require("util.aerospace")
local bus = require("util.bus")

-- == Config ==
local max_name_chars = 25

local name_replacements = {
    { os.getenv("HOME"), "~" },
    { "tmux", "Terminal" },
    { "-Elements Settings", "" },
    { "- qutebrowser", "" },
    { "@pupils.nlcsjeju.kr -- North London Collegiate School Jeju Mail", "" },
    { "@gmail.com", "" },
    { "Spotify Free", "Spotify" },
}

-- == State ==
local apps = {}             -- window id -> item
local current_signature = nil

-- == Helpers ==
local function replace_plain(str, from, to)
    if not from or from == "" then return str end
    local parts, pos = {}, 1
    while true do
        local first, last = str:find(from, pos, true)
        if not first then break end
        parts[#parts + 1] = str:sub(pos, first - 1)
        parts[#parts + 1] = to
        pos = last + 1
    end
    parts[#parts + 1] = str:sub(pos)
    return table.concat(parts)
end

local function utf8_truncate(str, max_chars)
    local count, i = 0, 1
    while i <= #str do
        count = count + 1
        if count > max_chars then return str:sub(1, i - 1) .. "..." end
        local byte = str:byte(i)
        i = i + (byte <= 127 and 1 or byte <= 223 and 2 or byte <= 239 and 3 or 4)
    end
    return str
end

local function full_label(app_name, title)
    if title == "" then
        title = "?"
    else
        for _, pair in ipairs(name_replacements) do
            title = replace_plain(title, pair[1], pair[2])
        end
    end
    return app_name .. " > " .. utf8_truncate(title, max_name_chars)
end

-- == Actions ==
local function style(app)
    local color = app._selected and settings.colors.acc1 or settings.colors.acc2
    app:set({
        icon = { color = color, width = app._selected and 20 or 24 },
        label = {
            string = app._label_full,
            color = color,
            width = app._selected and app._app_width or 0,
        },
    })
end

-- Only touches pills whose selected state changed.
local function apply_selection(focused_id)
    ui.animate_fast(function()
        for id, app in pairs(apps) do
            local selected = id == focused_id
            if app._selected ~= selected then
                app._selected = selected
                style(app)
            end
        end
    end)
end

local function createAppItem(window)
    local item = sbar.add("item", constants.items.FRONT_APPS .. "." .. window.app .. "." .. window.id, {
        position = "left",
        icon = {
            string = settings.icons.apps[window.app] or settings.icons.apps.default,
            font = { family = "sketchybar-app-font", size = 12 },
            y_offset = -1,
            width = 24,
            color = settings.colors.with_alpha(settings.colors.acc2, 0.0),
        },
        label = {
            string = window.app,
            width = 0,
            color = settings.colors.with_alpha(settings.colors.acc2, 0.0),
        },
    })

    item._app_width = #window.app * 7.3 + 11
    item._label_full = full_label(window.app, window.title)
    apps[window.id] = item

    item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
            sbar.exec("aerospace close --quit-if-last-window --window-id " .. window.id, aerospace.refresh)
        else
            apply_selection(window.id)
            sbar.exec("aerospace focus --window-id " .. window.id)
        end
    end)

    item:subscribe("mouse.entered", function()
        item._hovered = true
        bus.emit("geek_hide")
        ui.animate(function()
            item:set({ label = { string = item._label_full, width = "dynamic" } })
        end)
        aerospace.refresh() -- picks up a changed window title
    end)

    item:subscribe("mouse.exited", function()
        item._hovered = false
        bus.emit("geek_show")
        ui.animate(function()
            item:set({ label = { width = item._selected and item._app_width or 0 } })
        end)
    end)
end

local function rebuild(windows)
    sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")
    apps = {}

    for _, window in ipairs(windows) do
        createAppItem(window)
    end
end

local function update(state)
    local windows, parts = {}, {}
    for _, window in ipairs(state.windows) do
        if window.workspace == state.workspace then
            windows[#windows + 1] = window
            parts[#parts + 1] = window.id .. window.app
        end
    end

    -- Only the set of windows decides whether pills are rebuilt; title changes just refresh the label text.
    local signature = table.concat(parts, ",")
    if signature ~= current_signature then
        current_signature = signature
        rebuild(windows)
    else
        for _, window in ipairs(windows) do
            local app = apps[window.id]
            local label = app and full_label(window.app, window.title)
            if app and label ~= app._label_full then
                app._label_full = label
                if app._selected or app._hovered then
                    app:set({ label = { string = label } })
                end
            end
        end
    end

    apply_selection(state.focused_id)
end

-- == Events ==
aerospace.subscribe(update)
