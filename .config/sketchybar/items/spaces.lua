local settings = require("config.settings")
local icon_settings = require("config.icons")

local all_possible_workspaces = {
    "1", "2", "3", "4", "5", "6", "7", "8", "9",
    "A", "B", "C", "D", "E", "F", "G", "H", "I", "J",
    "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T",
    "U", "V", "W", "X", "Y", "Z",
    "􀎡",
}
local workspace_items = {}

sbar.add("item", "workspace_right_anchor", { position = "left", drawing = true, width = 7 })

for _, ws_name in ipairs(all_possible_workspaces) do
    local itemName = "workspace." .. ws_name
    workspace_items[ws_name] = sbar.add("item", itemName, {
        position = "left",
        drawing = false,
        icon = { font = { size = 15 } },
        label = { y_offset = -1, font = { family = "sketchybar-app-font", size = 11 }, padding_left = 0, padding_right = 2 },
    })

    workspace_items[ws_name]:subscribe("mouse.clicked", function()
        sbar.exec("aerospace workspace " .. ws_name)
    end)
end

local function update_workspaces()
    sbar.exec('aerospace list-windows --monitor focused --format "workspace=%{workspace}, app=%{app-name}"', function(windows_output)
        sbar.exec('aerospace list-workspaces --focused', function(focus_output)

            local focused_workspace = focus_output:gsub("[%s\r\n]+", "")
            local workspaces_map = {}

            for line in string.gmatch(windows_output, "[^\r\n]+") do
                local ws, app = line:match("workspace=([^,]+), app=(.+)")
                if ws and app then
                    ws = ws:gsub("^%s*(.-)%s*$", "%1"):gsub("\r", "")
                    app = app:gsub("^%s*(.-)%s*$", "%1"):gsub("\r", "")

                    if not workspaces_map[ws] then
                        workspaces_map[ws] = {}
                    end
                    table.insert(workspaces_map[ws], app)
                end
            end

            if focused_workspace ~= "" then
                workspaces_map[focused_workspace] = workspaces_map[focused_workspace] or {}
            end

            for _, ws_name in ipairs(all_possible_workspaces) do
                local item = workspace_items[ws_name]
                local active_apps = workspaces_map[ws_name]
                local is_focused = (ws_name == focused_workspace)

                -- CRITICAL FIX: Explicit visibility logic rule
                local should_draw = false
                if ws_name == "􀎡" then
                    should_draw = is_focused -- Padlock ONLY shows if it is strictly focused
                else
                    should_draw = (active_apps ~= nil) -- Normal spaces show if they have apps or are focused
                end

                if should_draw then
                    local accent_color = is_focused and 0xffffffff or 0xff8a8a8a
                    local font_style = is_focused and "Bold" or "Regular"
                    local icon_width = is_focused and 20 or 27

                    local icons = {}
                    if not is_focused then
                        for _, app_name in ipairs(active_apps) do
                            local icon = icon_settings.apps[app_name] or icon_settings.apps["default"] or "?"
                            table.insert(icons, icon)
                        end
                    end

                    sbar.animate("tanh", 7, function()
                        item:set({
                            drawing = true,
                            icon = {
                                string = ws_name,
                                color = accent_color,
                                font = { style = font_style },
                                width = icon_width
                            },
                            label = { string = table.concat(icons, " "), color = accent_color, padding_left = 0, padding_right = 2 },
                        })
                    end)
                else
                    item:set({ drawing = false })
                end
            end
        end)
    end)
end

local workspaceWatcher = sbar.add("item", { drawing = false, updates = true })
workspaceWatcher:subscribe({
    "aerospace_workspace_change",
    "front_app_switched",
    "space_windows_change",
}, update_workspaces)

update_workspaces()
