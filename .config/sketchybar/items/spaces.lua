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

local focused_color = settings.colors.white
local unfocused_color = 0xff8a8a8a

-- == Items ==
local workspace_items = {}
local rendered = {} -- workspace -> what is currently shown ("" = hidden), so unchanged items are left alone

for _, ws_name in ipairs(all_possible_workspaces) do
    local item = sbar.add("item", "workspace." .. ws_name, {
        position = "left",
        drawing = false,
        icon = { font = { size = 15 } },
        label = { y_offset = -1, font = { family = "sketchybar-app-font", size = 11 }, padding_left = 0, padding_right = 2 },
        background = { drawing = false },
    })
    item:subscribe("mouse.clicked", function()
        sbar.exec("aerospace workspace '" .. ws_name .. "'")
    end)

    workspace_items[ws_name] = item
    rendered[ws_name] = ""
end

-- == Actions ==
local function show(item, ws_name, is_focused, icons)
    item:set({
        drawing = true,
        icon = {
            string = ws_name,
            color = is_focused and focused_color or unfocused_color,
            font = { style = is_focused and "Bold" or "Regular", size = is_focused and 16 or 15 },
            width = is_focused and 20 or 27,
        },
        label = { string = icons, color = is_focused and focused_color or unfocused_color },
    })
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

    local changes = {}
    for _, ws_name in ipairs(all_possible_workspaces) do
        local is_focused = ws_name == state.workspace
        local has_windows = app_icons[ws_name] ~= nil
        local draw = is_focused or (has_windows and ws_name ~= special_workspace)

        local icons = (draw and not is_focused) and table.concat(app_icons[ws_name], " ") or ""
        local signature = draw and ((is_focused and "F" or "U") .. icons) or ""

        if rendered[ws_name] ~= signature then
            rendered[ws_name] = signature
            changes[#changes + 1] = { ws_name, draw, is_focused, icons }
        end
    end

    if #changes == 0 then return end

    ui.animate_fast(function()
        for _, change in ipairs(changes) do
            local ws_name, draw, is_focused, icons = table.unpack(change)
            if draw then
                show(workspace_items[ws_name], ws_name, is_focused, icons)
            else
                workspace_items[ws_name]:set({ drawing = false })
            end
        end
    end)
end

-- == Events ==
aerospace.subscribe(render)
