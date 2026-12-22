-- Shared UI behaviour for every bar item. Edit a value or function here and it changes everywhere.
--
--   ui.animate / animate_fast                    animation wrappers (curve + durations), skipped during startup
--   ui.attach_interactions(name, opts)           click popup for the widgets
--   ui.popup_style(draw_background)              popup table for a header
--   ui.popup_controller(popup_owner, hooks)      open / close / toggle / escape for a popup
--   ui.container(name, members)                  gray square bracket behind a group of items
--   ui.header(name, glyph, position)             white square icon attached to a container
--   ui.vbar(name, extra)                         vertical stat bar
--   ui.vbar_set(item, fraction)                  sets a vbar's height from a 0..1 fraction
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

ui.popup = {
    open_alpha = 1.0,        -- popup background while open
    closed_alpha = 0.0,      -- popup background while closed
    hide_delay = 0.2,        -- seconds before the popup is hidden after fading out
}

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

-- == Popups ==
local function popup_background(alpha)
    return { color = settings.colors.with_alpha(settings.colors.popup.bg, alpha) }
end

function ui.popup_style(draw_background)
    local background = {
        color = settings.colors.with_alpha(settings.colors.popup.bg, ui.popup.closed_alpha),
        border_color = settings.colors.white,
        border_width = 1,
        corner_radius = 0,
    }
    if draw_background then background.drawing = true end

    return { align = "left", background = background }
end

-- hooks (all optional):
--   on_open()                  after the popup starts opening
--   on_close()                 as soon as the popup starts closing
--   on_hidden()                after the popup has been hidden
function ui.popup_controller(popup_owner, hooks)
    hooks = hooks or {}
    local ctl = { visible = false }
    local version = 0

    function ctl.open()
        ctl.visible = true
        version = version + 1

        popup_owner:set({ popup = { drawing = true } })

        ui.animate(function()
            popup_owner:set({ popup = { background = popup_background(ui.popup.open_alpha) } })
        end)

        if hooks.on_open then hooks.on_open() end
    end

    function ctl.close()
        ctl.visible = false
        version = version + 1
        local mine = version

        ui.animate(function()
            popup_owner:set({ popup = { background = popup_background(ui.popup.closed_alpha) } })
        end)

        -- Skipped when the popup was reopened in the meantime.
        sbar.delay(ui.popup.hide_delay, function()
            if mine ~= version then return end
            popup_owner:set({ popup = { drawing = false } })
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
        ctl.close()
    end

    return ctl
end

-- Click-to-toggle popup and escape handling for a widget.
-- Left click opens the "left" popup, right click the "right" one.
-- opts:
--   bracket_name       item or bracket that owns the popup (default: the item itself)
--   click_item         item that receives the clicks (default: the item itself)
--   right_popup        false = right click only runs on_right_click and never opens a popup
--   on_render_popup    function(mode) fills the popup
--   on_clear_popup     runs after the popup was hidden
--   on_left_click / on_right_click
-- Returns { mode = function() -> "left" | "right" | nil, close = function() }
function ui.attach_interactions(item_name, opts)
    opts = opts or {}
    local target_name = opts.bracket_name or item_name
    local click_name = opts.click_item or item_name
    local right_popup = opts.right_popup ~= false

    local state = { mode = nil, version = 0 }

    local function close_popup()
        if not state.mode then return end
        state.mode = nil
        state.version = state.version + 1
        local mine = state.version

        ui.animate(function()
            sbar.set(target_name, { popup = { background = popup_background(ui.popup.closed_alpha) } })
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
        end)
    end

    sbar.subscribe(click_name, "mouse.clicked", function(env)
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

    sbar.subscribe(click_name, "popup_escape", close_popup)

    return {
        mode = function() return state.mode end,
        close = close_popup,
    }
end

-- == Containers ==
-- Gray square background shared by the grouped bar sections.
function ui.container_style()
    return {
        drawing = true,
        color = settings.colors.container,
        corner_radius = 0,
        border_width = 0,
        height = settings.dimens.container.height,
    }
end

function ui.container(name, members)
    return sbar.add("bracket", name, members, { background = ui.container_style() })
end

-- Invisible gap between two containers.
function ui.container_gap(name, position, width)
    return sbar.add("item", name, {
        position = position or "right",
        width = width or settings.dimens.container.gap,
        icon = { drawing = false, padding_left = 0, padding_right = 0 },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = { drawing = false },
        padding_left = 0,
        padding_right = 0,
    })
end

-- White square with an icon, attached to the left of a container.
function ui.header(name, glyph, position, extra)
    local size = settings.dimens.container.height
    local props = {
        position = position or "right",
        width = size,
        icon = {
            string = glyph,
            width = size,
            align = "center",
            color = settings.colors.black,
            font = { size = settings.dimens.container.header_font },
            padding_left = 0,
            padding_right = 0,
        },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = {
            drawing = true,
            color = settings.colors.white,
            corner_radius = 0,
            height = size,
        },
        padding_left = 0,
        padding_right = 0,
    }
    for k, v in pairs(extra or {}) do props[k] = v end
    return sbar.add("item", name, props)
end

-- == Stats ==
-- Vertical bar item: a graph item bar_width points wide; pushing the same
-- fraction bar_width times renders a flat white bar filling that fraction
-- of the background height from the bottom (the grey container behind
-- shows as the empty track, and the fill can never leave the background).
-- Spacing between bars is handled by gap items, not padding. Height is
-- driven by ui.vbar_set.
function ui.vbar(name, extra)
    local props = {
        position = "q",
        icon = { drawing = false, padding_left = 0, padding_right = 0 },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = {
            drawing = true,
            color = settings.colors.with_alpha(settings.colors.white, 0.0),
            corner_radius = 0,
            height = settings.dimens.container.height,
        },
        graph = {
            color = settings.colors.white,
            fill_color = settings.colors.white,
        },
        padding_left = 0,
        padding_right = 0,
    }
    local stagger = 0
    if extra then
        stagger = extra.stagger or 0
        extra.stagger = nil
    end
    for k, v in pairs(extra or {}) do props[k] = v end
    local item = sbar.add("graph", name, settings.dimens.stats.bar_width, props)
    item._bar_stagger = stagger
    item._bar_fraction = 0
    return item
end

-- Sets a vbar's height from a 0..1 fraction of the container height.
-- The fraction is applied directly and unchanged heights are skipped.
-- Animation is stepped manually (one push per frame for ui.duration.normal
-- frames, smoothstep-eased): each step pushes the stepped fraction
-- bar_width times, rendering a flat bar at that height anchored to the
-- bottom of the background, so the bottom never moves. A newer call
-- supersedes an in-flight animation via a version counter.
function ui.vbar_set(item, fraction)
    local box_height = settings.dimens.container.height
    fraction = math.max(0, math.min(1, fraction or 0))
    local target_h = math.floor(fraction * box_height + 0.5)
    local current_h = math.floor((item._bar_fraction or 0) * box_height + 0.5)
    if target_h == current_h then return end

    local function push_flat(f)
        local points = {}
        for _ = 1, settings.dimens.stats.bar_width do
            points[#points + 1] = f
        end
        item:push(points)
        item._bar_fraction = f
    end

    item._bar_version = (item._bar_version or 0) + 1
    local version = item._bar_version

    if not _G.allowAnimation then
        push_flat(fraction)
        return
    end

    local start_fraction = item._bar_fraction or 0
    local steps = ui.duration.normal
    local step_seconds = (ui.duration.normal / 60) / steps
    local stagger = item._bar_stagger or 0
    for step = 1, steps do
        sbar.delay(stagger + step * step_seconds, function()
            if item._bar_version ~= version then return end
            local t = step / steps
            local eased = t * t * (3 - 2 * t)
            push_flat(start_fraction + (fraction - start_fraction) * eased)
        end)
    end
end

return ui
