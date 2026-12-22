-- Workspace indicators: shows the focused workspace and any workspace that has windows.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")
local aerospace = require("util.aerospace")

-- == Config ==
local special_workspace = "\u{1003A1}" -- only drawn while focused

local all_possible_workspaces = {
    "1", "2", "3", "4", "5", "6", "7", "8", "9",
    "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
    "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
    "U", "V", "W", "X", "Y", "Z",
    special_workspace,
}

local box_height = settings.dimens.container.height
local unfocused_padding = settings.dimens.padding.half -- padding inside an unfocused segment (gap between two unfocused = 2x this)
local focused_neighbor_padding = settings.dimens.padding.icon -- padding on the side facing the focused workspace (keeps the focused/unfocused gap unchanged)
local app_icon_gap = settings.dimens.padding.half -- space between the workspace label and its app icons

local transparent = settings.colors.with_alpha(settings.colors.white, 0.0)
local focused_background = settings.colors.white
local focused_text_color = settings.colors.black
local unfocused_text_color = settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.inactive)

-- == Text measurement ==
-- SketchyBar can report the natural width of a text once it is set to dynamic. Measuring the
-- widths up front lets every workspace animate between exact integer widths (dynamic widths snap).
local measure_icon = sbar.add("item", "WORKSPACE_MEASURE_ICON", {
    drawing = false,
    icon = {
        drawing = true,
        width = "dynamic",
        font = {
            family = settings.fonts.text,
            style = settings.fonts.styles.regular,
            size = settings.dimens.text.label,
        },
        padding_left = 0,
        padding_right = 0,
    },
    label = { drawing = false },
    background = { drawing = false },
})

local measure_label = sbar.add("item", "WORKSPACE_MEASURE_LABEL", {
    drawing = false,
    icon = { drawing = false },
    label = {
        drawing = true,
        width = "dynamic",
        font = {
            family = settings.fonts.app_icon,
            size = settings.dimens.text.ws_icon,
        },
        padding_left = 0,
        padding_right = 0,
    },
    background = { drawing = false },
})

local icon_widths = {}
local label_widths = {}

local function icon_width(ws_name, style)
    local key = ws_name .. style
    local cached = icon_widths[key]
    if cached then return cached end

    measure_icon:set({ icon = { string = ws_name, font = { style = style } } })
    measure_icon:set({ icon = { width = "dynamic" } })
    local width = math.floor(measure_icon:query().icon.width + 0.5)
    icon_widths[key] = width
    return width
end

local function label_width(icons)
    if icons == "" then return 0 end
    local cached = label_widths[icons]
    if cached then return cached end

    measure_label:set({ label = { string = icons } })
    measure_label:set({ label = { width = "dynamic" } })
    local width = math.floor(measure_label:query().label.width + 0.5)
    label_widths[icons] = width
    return width
end

-- == Items ==
local workspace_items = {}
local rendered = {} -- workspace -> what is currently shown ("" = hidden), so unchanged items are left alone

for _, ws_name in ipairs(all_possible_workspaces) do
    local item = sbar.add("item", "workspace." .. ws_name, {
        position = "left",
        drawing = true,
        width = 0,
        icon = {
            string = "",
            width = 0,
            color = transparent,
            font = {
                family = settings.fonts.text,
                style = settings.fonts.styles.regular,
                size = settings.dimens.text.label,
            },
            padding_left = unfocused_padding,
            padding_right = 0,
            align = "left",
        },
        label = {
            drawing = true,
            string = "",
            width = 0,
            color = transparent,
            y_offset = settings.dimens.text.ws_icon_offset,
            font = { family = settings.fonts.app_icon, size = settings.dimens.text.ws_icon },
            padding_left = 0,
            padding_right = 0,
            align = "left",
        },
        background = {
            drawing = true,
            color = transparent,
            corner_radius = 0,
            height = box_height,
        },
        padding_left = 0,
        padding_right = 0,
    })

    workspace_items[ws_name] = item
    rendered[ws_name] = ""
end

-- == Container ==
local workspace_names = {}
for _, ws_name in ipairs(all_possible_workspaces) do
    workspace_names[#workspace_names + 1] = "workspace." .. ws_name
end
ui.container("WORKSPACES_CONTAINER", workspace_names)

-- == Actions ==
local function target_for(ws_name, draw, is_focused, icons, left_padding, right_padding)
    local has_icons = icons ~= ""

    if not draw then
        return {
            width = 0,
            icon = {
                string = ws_name,
                color = transparent,
                width = 0,
            },
            label = {
                string = icons,
                color = transparent,
                width = 0,
                padding_left = 0,
            },
            background = { color = transparent },
        }
    end

    if is_focused then
        return {
            width = box_height,
            icon = {
                string = ws_name,
                color = focused_text_color,
                width = box_height,
                align = "center",
                padding_left = 0,
                padding_right = 0,
                font = {
                    style = settings.fonts.styles.bold,
                    size = settings.dimens.text.label,
                },
            },
            label = {
                string = icons,
                color = transparent,
                width = 0,
                padding_left = 0,
            },
            background = { color = focused_background },
        }
    end

    local glyph = icon_width(ws_name, settings.fonts.styles.regular)
    local icons_width = label_width(icons)
    left_padding = left_padding or unfocused_padding
    right_padding = right_padding or unfocused_padding
    return {
        width = left_padding + glyph
            + (has_icons and (app_icon_gap + icons_width) or 0)
            + right_padding,
        icon = {
            string = ws_name,
            color = unfocused_text_color,
            width = left_padding + glyph,
            align = "left",
            padding_left = left_padding,
            padding_right = 0,
            font = {
                style = settings.fonts.styles.regular,
                size = settings.dimens.text.label,
            },
        },
        label = {
            string = icons,
            color = unfocused_text_color,
            width = icons_width,
            padding_left = has_icons and app_icon_gap or 0,
        },
        background = { color = transparent },
    }
end

local function render(state)
    local app_icons = {}
    for _, window in ipairs(state.windows) do
        local list = app_icons[window.workspace]
        if not list then
            list = {}
            app_icons[window.workspace] = list
        end
        list[#list + 1] = settings.icons.apps[window.app] or settings.icons.apps.default
    end

    local states = {}
    for _, ws_name in ipairs(all_possible_workspaces) do
        local is_focused = ws_name == state.workspace
        local has_windows = app_icons[ws_name] ~= nil
        local draw = is_focused or (has_windows and ws_name ~= special_workspace)
        local icons = has_windows and table.concat(app_icons[ws_name], " ") or ""
        states[#states + 1] = { ws_name, draw, is_focused, icons }
    end

    -- Padding facing the focused workspace stays at the old value; every
    -- other side of an unfocused segment uses the tighter padding.
    local drawn = {}
    for _, entry in ipairs(states) do
        if entry[2] then drawn[#drawn + 1] = entry end
    end

    local changes = {}
    for index, entry in ipairs(states) do
        local ws_name, draw, is_focused, icons = table.unpack(entry)
        local left_padding, right_padding
        if draw and not is_focused then
            local drawn_index = nil
            for i, drawn_entry in ipairs(drawn) do
                if drawn_entry == entry then drawn_index = i break end
            end
            local prev = drawn_index and drawn[drawn_index - 1] or nil
            local next_entry = drawn_index and drawn[drawn_index + 1] or nil
            left_padding = (prev and prev[3]) and focused_neighbor_padding or unfocused_padding
            right_padding = (next_entry and next_entry[3]) and focused_neighbor_padding or unfocused_padding
        end

        local signature = ""
        if draw then
            if is_focused then
                signature = "F" .. icons
            else
                signature = "U" .. left_padding .. "_" .. right_padding .. icons
            end
        end

        if rendered[ws_name] ~= signature then
            rendered[ws_name] = signature
            changes[#changes + 1] = { ws_name, draw, is_focused, icons, left_padding, right_padding }
        end
    end

    if #changes == 0 then return end

    local updates = {}
    for _, change in ipairs(changes) do
        local ws_name, draw, is_focused, icons, left_padding, right_padding = table.unpack(change)
        updates[#updates + 1] = { workspace_items[ws_name], target_for(ws_name, draw, is_focused, icons, left_padding, right_padding) }
    end

    ui.animate(function()
        for _, update in ipairs(updates) do
            update[1]:set(update[2])
        end
    end)
end

-- == Events ==
aerospace.subscribe(render)
