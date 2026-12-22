-- One pill per window on the focused workspace; the focused window's pill
-- turns white. Windows that share a Rift container sit flush, and a thin
-- separator rule is drawn between every pair that does not - the rule's height
-- encodes how high in the container tree the two split (tall = top-level
-- branch, short = deep sibling), so nested containers read as a skyline
-- instead of a flat list.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local aerospace = require("util.aerospace")

-- == Config ==
local box_size = settings.dimens.container.height -- icon square inside every pill

local transparent = settings.colors.with_alpha(settings.colors.white, 0.0)
local selected_background = settings.colors.white
local selected_color = settings.colors.black
local unselected_color = settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim)

-- Every window pill shares one shade; the separators, not the colors, carry
-- the container structure.
local pill_shade = settings.colors.with_alpha(settings.colors.white, 0.28)
local separator_color = settings.colors.with_alpha(settings.colors.white, 0.55)
local separator_width = 2
local separator_heights = { 10, 18, 26 } -- index = gap level, deepest first

-- == State ==
local apps = {}             -- window id -> item
local current_signature = nil

-- Length of the shared prefix of two container paths (root first, parent last).
local function common_prefix(a, b)
    local length = math.min(#a, #b)
    local i = 1
    while i <= length and a[i] == b[i] do i = i + 1 end
    return i - 1
end

-- Puts the pills in container order (layout tree order). Each window keeps its
-- parent container id and the separator level before it, sized by the depth at
-- which its path splits from the previous window's.
local function arrange(windows, state)
    local order = {}
    for i, id in ipairs(state.layout_order or {}) do order[id] = i end

    local original = {}
    for i, w in ipairs(windows) do original[w] = i end

    table.sort(windows, function(a, b)
        local oa, ob = order[a.id], order[b.id]
        if oa and ob then return oa < ob end
        if oa then return true end
        if ob then return false end
        return original[a] < original[b]
    end)

    local paths = state.paths or {}
    local last_group, previous_path = nil, nil
    for _, w in ipairs(windows) do
        local path = paths[w.id] or {}
        w._path = path
        w._group = path[#path]

        local same_container = w._group ~= nil and w._group == last_group
        if previous_path and not same_container then
            -- Root is shared by every tiled window, so the shared prefix is
            -- deep inside a tight group and shallow across big branches.
            local shared = common_prefix(previous_path, path)
            w._level = math.max(1, math.min(#separator_heights, #separator_heights + 1 - shared))
        else
            w._level = 0
        end

        last_group = w._group
        previous_path = path
    end
end

-- == Items ==
-- Gap between the workspaces container and the front apps container.
ui.container_gap("FRONT_APPS_GAP", "left")

-- == Actions ==
local function style(app)
    if app._selected then
        app:set({
            icon = { color = selected_color },
            background = { color = selected_background },
        })
    else
        app:set({
            icon = { color = unselected_color },
            background = { color = pill_shade },
        })
    end
end

-- Only touches pills whose selected state changed.
local function apply_selection(focused_id)
    local updates = {}
    for id, app in pairs(apps) do
        local selected = id == focused_id
        if app._selected ~= selected then
            app._selected = selected
            updates[#updates + 1] = app
        end
    end

    if #updates == 0 then return end

    ui.animate(function()
        for _, app in ipairs(updates) do
            style(app)
        end
    end)
end

local function createSeparatorItem(window, level)
    return sbar.add("item", constants.items.FRONT_APPS .. ".sep." .. window.id, {
        position = "left",
        width = separator_width,
        icon = { drawing = false, padding_left = 0, padding_right = 0 },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = {
            drawing = true,
            color = separator_color,
            corner_radius = 0,
            height = separator_heights[level],
        },
        padding_left = 0,
        padding_right = 0,
    })
end

local function createAppItem(window)
    local glyph = settings.icons.apps[window.app] or settings.icons.apps.default

    local item = sbar.add("item", constants.items.FRONT_APPS .. "." .. window.app .. "." .. window.id, {
        position = "left",
        width = box_size,
        icon = {
            string = glyph,
            width = box_size,
            align = "center",
            font = { family = settings.fonts.app_icon, size = settings.dimens.text.app_icon },
            y_offset = -1,
            color = unselected_color,
            padding_left = 0,
            padding_right = 0,
        },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = {
            drawing = true,
            color = pill_shade,
            corner_radius = 0,
            height = box_size,
        },
        padding_left = 0,
        padding_right = 0,
    })

    item._selected = false
    apps[window.id] = item
    return item
end

local container_name = "FRONT_APPS_CONTAINER"
local container

local function rebuild(windows)
    if container then
        sbar.remove(container_name)
        container = nil
    end
    sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")
    apps = {}

    local names = {}
    for i, window in ipairs(windows) do
        if i > 1 and (window._level or 0) > 0 then
            names[#names + 1] = createSeparatorItem(window, window._level).name
        end
        names[#names + 1] = createAppItem(window).name
    end

    if #names > 0 then
        container = ui.container(container_name, names)
    end
end

local function update(state)
    local windows = {}
    for _, window in ipairs(state.windows) do
        if window.workspace == state.workspace then
            windows[#windows + 1] = window
        end
    end

    arrange(windows, state)

    local parts = {}
    for _, window in ipairs(windows) do
        parts[#parts + 1] = window.id .. window.app .. table.concat(window._path or {}, ".") .. (window._level or "")
    end

    local signature = table.concat(parts, ",")
    if signature ~= current_signature then
        current_signature = signature
        rebuild(windows)
    end

    apply_selection(state.focused_id)
end

-- == Events ==
aerospace.subscribe(update)
