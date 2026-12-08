-- Shared UI behaviour for every bar item. Edit a value or function here and it changes everywhere.
--
--   ui.animate / animate_fast                    animation wrappers (curve + durations), skipped during startup
--   ui.attach_interactions(name, color, opts)    hover label + click popup for the widgets
--   ui.hover_fill(item)                          icon turns black + pill fills on hover
--   ui.expand_label_on_hover(item)               label slides out while hovered
--   ui.label_flash(item)                         label slides out briefly after a value change
--   ui.startup_label_width()                     0 while startup animations are blocked, else nil
--   ui.popup_style(accent, draw_background)      popup table for a bracket
--   ui.popup_controller(item, bracket, accent)   open / close / toggle / escape for a popup
--   ui.graph_feeder(length)                      pushes values to graphs, prefilling the history once
--   ui.level_color(value, high, mid)             green / yellow / red by threshold
--   ui.debounce(delay, fn)                       runs fn once, `delay` seconds after the last call
--   ui.batch_scroll(delay, fn)                   sums scroll deltas and calls fn(total) once per `delay`

-- == Modules ==
local settings = require("config.settings")

local ui = {}

-- == Config ==
ui.curve = "tanh"

ui.duration = {
    fast = 7,
    normal = 15,
}

ui.label = {
    flash_delay = 1, -- seconds a flashed label stays visible
}

ui.popup = {
    open_alpha = 0.7,        -- popup background while open
    closed_alpha = 0.0,      -- popup background while closed
    item_open_alpha = 0.3,   -- widget fill while its popup is open
    item_closed_alpha = 0.0, -- widget fill while its popup is closed
    hide_delay = 0.2,        -- seconds before the popup is hidden after fading out
}

ui.hover_fill_alpha = 1.0 -- pill fill while hovered

-- == Startup lock ==
-- Animations are skipped (changes apply instantly) until the bar has settled after boot.
local startup_delay = 2 -- seconds after load before animations are allowed

_G.allowAnimation = false

sbar.delay(startup_delay, function()
    _G.allowAnimation = true
end)

-- == Animation ==
local function animate(duration, fn)
    if _G.allowAnimation then
        sbar.animate(ui.curve, duration, fn)
    else
        fn()
    end
end

function ui.animate(fn) animate(ui.duration.normal, fn) end

function ui.animate_fast(fn) animate(ui.duration.fast, fn) end

-- == Timing helpers ==
function ui.debounce(delay, fn)
    local version = 0
    return function(...)
        version = version + 1
        local mine, args = version, table.pack(...)
        sbar.delay(delay, function()
            if mine == version then fn(table.unpack(args, 1, args.n)) end
        end)
    end
end

-- Scroll events arrive in bursts; handling each one would spawn a process per event.
function ui.batch_scroll(delay, fn)
    local pending, scheduled = 0, false
    return function(env)
        pending = pending + (tonumber(env.SCROLL_DELTA) or 0)
        if scheduled then return end
        scheduled = true
        sbar.delay(delay, function()
            local total = pending
            pending, scheduled = 0, false
            if total ~= 0 then fn(total) end
        end)
    end
end

-- == Hover ==
function ui.hover_fill(item)
    item:subscribe("mouse.entered", function()
        ui.animate(function()
            item:set({
                icon = { color = settings.colors.black },
                background = { color = settings.colors.with_alpha(settings.colors.acc2, ui.hover_fill_alpha) },
            })
        end)
    end)

    item:subscribe("mouse.exited", function()
        ui.animate(function()
            item:set({
                icon = { color = settings.colors.acc1 },
                background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.0) },
            })
        end)
    end)
end

function ui.expand_label_on_hover(item)
    item:subscribe("mouse.entered", function()
        ui.animate(function()
            item:set({ label = { width = "dynamic" } })
        end)
    end)

    item:subscribe("mouse.exited", function()
        ui.animate(function()
            item:set({ label = { width = 0 } })
        end)
    end)
end

-- == Labels ==
-- Returns 0 while the global startup lock (_G.allowAnimation) is still on, otherwise nil (leave width alone).
function ui.startup_label_width()
    return (not _G.allowAnimation) and 0 or nil
end

-- Returns a function that slides the label out and hides it again after ui.label.flash_delay.
-- Repeated calls extend the visible time. Does nothing while the startup lock is on.
function ui.label_flash(item)
    local version = 0
    local expanded = false

    return function()
        if not _G.allowAnimation then return end

        if not expanded then
            expanded = true
            ui.animate(function()
                item:set({ label = { width = "dynamic" } })
            end)
        end

        version = version + 1
        local mine = version

        sbar.delay(ui.label.flash_delay, function()
            if mine == version then
                expanded = false
                ui.animate(function()
                    item:set({ label = { width = 0 } })
                end)
            end
        end)
    end
end

-- == Popups ==
local function popup_background(alpha)
    return { color = settings.colors.with_alpha(settings.colors.popup.bg, alpha) }
end

function ui.popup_style(accent, draw_background)
    local background = {
        color = settings.colors.with_alpha(settings.colors.popup.bg, ui.popup.closed_alpha),
        border_color = accent,
    }
    if draw_background then background.drawing = true end

    return { align = "center", background = background }
end

-- hooks (all optional):
--   on_open()                  after the popup starts opening
--   on_close()                 as soon as the popup starts closing
--   on_hidden()                after the popup has been hidden
--   escape_only_when_open      ignore popup_escape while closed
--   escape_item_props          extra item properties applied when closed through popup_escape
function ui.popup_controller(item, bracket, accent, hooks)
    hooks = hooks or {}
    local ctl = { visible = false }
    local version = 0

    function ctl.open()
        ctl.visible = true
        version = version + 1

        ui.animate(function()
            item:set({ background = { color = settings.colors.with_alpha(accent, ui.popup.item_open_alpha) } })
        end)

        bracket:set({ popup = { drawing = true } })

        ui.animate(function()
            bracket:set({ popup = { background = popup_background(ui.popup.open_alpha) } })
        end)

        if hooks.on_open then hooks.on_open() end
    end

    function ctl.close(extra_item_props)
        ctl.visible = false
        version = version + 1
        local mine = version

        ui.animate(function()
            local props = { background = { color = settings.colors.with_alpha(accent, ui.popup.item_closed_alpha) } }
            for k, v in pairs(extra_item_props or {}) do props[k] = v end
            item:set(props)

            bracket:set({ popup = { background = popup_background(ui.popup.closed_alpha) } })
        end)

        -- Skipped when the popup was reopened in the meantime.
        sbar.delay(ui.popup.hide_delay, function()
            if mine ~= version then return end
            bracket:set({ popup = { drawing = false } })
            if hooks.on_hidden then hooks.on_hidden() end
        end)

        if hooks.on_close then hooks.on_close() end
    end

    function ctl.toggle()
        if ctl.visible then
            ctl.close()
        else
            ctl.open()
        end
    end

    function ctl.escape()
        if hooks.escape_only_when_open and not ctl.visible then return end
        ctl.close(hooks.escape_item_props)
    end

    return ctl
end

-- Hover label slide-out, click-to-toggle popup and escape handling for a widget.
-- Left click opens the "left" popup, right click the "right" one.
-- opts:
--   bracket_name       item or bracket that owns the popup (default: the item itself)
--   icon_base          icon restored when the popup closes
--   icon_active        icon shown while the popup is open
--   right_popup        false = right click only runs on_right_click and never opens a popup
--   on_hover           runs on mouse enter
--   on_render_popup    function(mode) fills the popup
--   on_clear_popup     runs after the popup was hidden
--   on_left_click / on_right_click
-- Returns { mode = function() -> "left" | "right" | nil, close = function() }
function ui.attach_interactions(item_name, base_color, opts)
    opts = opts or {}
    local target_name = opts.bracket_name or item_name
    local right_popup = opts.right_popup ~= false

    local state = { mode = nil, version = 0 }

    local bg_base = settings.colors.with_alpha(base_color, ui.popup.item_closed_alpha)
    local bg_active = settings.colors.with_alpha(base_color, ui.popup.item_open_alpha)

    local icon_base = opts.icon_base
    local icon_active = opts.icon_active or icon_base

    sbar.set(item_name, { background = { color = bg_base } })

    local function close_popup()
        if not state.mode then return end
        state.mode = nil
        state.version = state.version + 1
        local mine = state.version

        ui.animate(function()
            sbar.set(target_name, { popup = { background = popup_background(ui.popup.closed_alpha) } })
            sbar.set(item_name, {
                background = { color = bg_base },
                icon = icon_base and { string = icon_base, color = base_color } or nil,
            })
        end)

        -- Skipped when the popup was reopened in the meantime.
        sbar.delay(ui.popup.hide_delay, function()
            if mine ~= state.version then return end
            sbar.set(target_name, { popup = { drawing = false } })
            if opts.on_clear_popup then opts.on_clear_popup() end
        end)
    end

    local function open_popup(mode)
        state.mode = mode
        state.version = state.version + 1

        sbar.set(target_name, { popup = { drawing = true } })

        if opts.on_render_popup then opts.on_render_popup(mode) end

        ui.animate(function()
            sbar.set(target_name, { popup = { background = popup_background(ui.popup.open_alpha) } })
            sbar.set(item_name, {
                background = { color = bg_active },
                icon = icon_active and { string = icon_active } or nil,
            })
        end)
    end

    sbar.subscribe(item_name, "mouse.entered", function()
        if opts.on_hover then opts.on_hover() end
        ui.animate(function()
            sbar.set(item_name, { label = { width = "dynamic" } })
        end)
    end)

    sbar.subscribe(item_name, "mouse.exited", function()
        ui.animate(function()
            sbar.set(item_name, { label = { width = 0 } })
        end)
    end)

    sbar.subscribe(item_name, "mouse.clicked", function(env)
        local mode = (env.BUTTON == "right") and "right" or "left"

        if mode == "right" and not right_popup then
            if opts.on_right_click then opts.on_right_click() end
            return
        end

        if state.mode == mode then
            close_popup()
            return
        end

        open_popup(mode)
        if mode == "left" and opts.on_left_click then
            opts.on_left_click()
        elseif mode == "right" and opts.on_right_click then
            opts.on_right_click()
        end
    end)

    sbar.subscribe(item_name, "popup_escape", close_popup)

    return {
        mode = function() return state.mode end,
        close = close_popup,
    }
end

-- == Graphs ==
-- Returns push(entries), entries = { { graph, value }, ... }. The first call fills the whole history.
function ui.graph_feeder(length)
    local initialized = false

    return function(entries)
        local repeats = initialized and 1 or length
        initialized = true

        for _ = 1, repeats do
            for _, entry in ipairs(entries) do
                entry[1]:push({ entry[2] })
            end
        end
    end
end

-- == Colors ==
function ui.level_color(value, high, mid)
    if value >= high then
        return settings.colors.gra1
    elseif value >= mid then
        return settings.colors.gra2
    else
        return settings.colors.gra3
    end
end

return ui
