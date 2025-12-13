local constants = require("constants")
local settings = require("config.settings")

local spaces = {}
local focusedWorkspace = nil
local isShowingSpaces = true

local currentWorkspaceWatcher = sbar.add("item", {
    drawing = false,
    updates = true,
})

local function resetAllWorkspaces()
    for name in pairs(spaces) do
        sbar.set(name, { drawing = false })
        sbar.set(name .. ".padding", { drawing = false })
    end
    spaces = {}
end

-- Optimized: Only update the two workspaces that changed
local function selectWorkspaces(currentWorkspace, prevWorkspace)
    focusedWorkspace = currentWorkspace

    local function updateWorkspace(ws, isSelected)
        local wsId = constants.items.SPACES .. "." .. ws
        if spaces[wsId] then
            local color = isSelected and settings.colors.acc1 or settings.colors.acc2
            spaces[wsId]:set({
                icon = { color = color, width = isSelected and 34 or "dynamic" },
                label = { color = color, width = isSelected and 0 or "dynamic" },
                background = {
                    color = settings.colors.transparent,
                    border_color = color,
                }
            })
        end
    end

    sbar.animate("tanh", 7, function()
        updateWorkspace(currentWorkspace, true)
        if prevWorkspace and prevWorkspace ~= currentWorkspace then
            updateWorkspace(prevWorkspace, false)
        end
    end)
end

local labelCache = {}

local function updateLabel(workspaceName, forceShow)
    local spaceName = constants.items.SPACES .. "." .. workspaceName
    local item = spaces[spaceName]
    if not item then return end

    local cmd = 'aerospace list-windows --workspace "' .. workspaceName .. '" --format %{app-name}'
    sbar.exec(cmd, function(output)
        local icons_str = ""
        for appName in output:gmatch("[^\r\n]+") do
            local icon = settings.icons.apps[appName] or settings.icons.apps["default"]
            icons_str = icons_str .. icon .. " "
        end

        local focused = workspaceName == focusedWorkspace
        if labelCache[workspaceName] == icons_str and labelCache[workspaceName .. "_focused"] == focused then
            return
        end
        labelCache[workspaceName] = icons_str
        labelCache[workspaceName .. "_focused"] = focused

        -- Only hide label if not forced to show for hover
        local shouldDraw = (workspaceName ~= "􀎡" and (icons_str ~= "" or focused)) or (workspaceName == "􀎡" and focused)
        if not shouldDraw and not forceShow then
            item:set({ drawing = false })
            sbar.set(spaceName .. ".padding", { drawing = false })
            return
        end

        sbar.animate("tanh", 15, function()
            item:set({
                label = { string = icons_str, width = (focused and not forceShow) and 0 or "dynamic" },
                drawing = isShowingSpaces
            })
        end)
        sbar.set(spaceName .. ".padding", { width = 7, drawing = isShowingSpaces })
    end)
end

local function addWorkspaceItem(workspaceName)
    local spaceName = constants.items.SPACES .. "." .. workspaceName
    local isFocused = workspaceName == focusedWorkspace
    local initialColor = isFocused and settings.colors.acc1 or settings.colors.acc2

    spaces[spaceName] = sbar.add("item", spaceName, {
        drawing = isShowingSpaces,
        label = {
            padding_left = 0,
            font = { family = "sketchybar-app-font" },
            y_offset = -2,
            color = initialColor,
            width = isFocused and 0 or "dynamic"
        },
        icon = {
            align = "center",
            string = workspaceName,
            color = initialColor,
            width = isFocused and 34 or "dynamic",
            font = { style = "Bold", size = 15.0 }
        },
        background = {
            color = settings.colors.transparent,
            border_color = initialColor,
        },
        click_script = "aerospace workspace " .. workspaceName,
    })

    updateLabel(workspaceName)

    spaces[spaceName]:subscribe("mouse.entered", function()
        updateLabel(workspaceName, true)
        local isFocused = workspaceName == focusedWorkspace
        local hoverColor = isFocused and settings.colors.acc1 or settings.colors.acc3
        sbar.animate("tanh", 15, function()
            spaces[spaceName]:set({
                icon = { color = hoverColor },
                label = { color = hoverColor, width = "dynamic" },
                background = {
                    border_color = hoverColor
                }
            })
        end)
    end)

    spaces[spaceName]:subscribe("mouse.exited", function()
        local isFocused = workspaceName == focusedWorkspace
        local normalColor = isFocused and settings.colors.acc1 or settings.colors.acc2
        sbar.animate("tanh", 15, function()
            spaces[spaceName]:set({
                icon = { color = normalColor },
                label = { color = normalColor, width = isFocused and 0 or nil },
                background = {
                    border_color = normalColor,
                }
            })
        end)
    end)

    sbar.add("item", spaceName .. ".padding", { drawing = isShowingSpaces, width = 7 })
end

local function createWorkspaces()
    resetAllWorkspaces()
    sbar.exec(constants.aerospace.GET_CURRENT_WORKSPACE, function(focusedWorkspaceOutput)
        focusedWorkspace = focusedWorkspaceOutput:match("[^\r\n]+")
        sbar.exec(constants.aerospace.LIST_ALL_WORKSPACES, function(allWorkspacesOutput)
            local workspaceBuffer = {}
            for workspaceName in allWorkspacesOutput:gmatch("[^\r\n]+") do table.insert(workspaceBuffer, workspaceName) end
            table.sort(workspaceBuffer, function(a, b)
                local an, bn = tonumber(a), tonumber(b)
                if an and bn then return an < bn end
                if an then return true end
                if bn then return false end
                return a < b
            end)
            local ordered = {}
            for _, workspaceName in ipairs(workspaceBuffer) do
                addWorkspaceItem(workspaceName)
                if workspaceName ~= focusedWorkspace then
                    sbar.set(constants.items.SPACES .. "." .. workspaceName, { drawing = false })
                    sbar.set(constants.items.SPACES .. "." .. workspaceName .. ".padding", { drawing = false })
                end
                table.insert(ordered, constants.items.SPACES .. "." .. workspaceName)
                table.insert(ordered, constants.items.SPACES .. "." .. workspaceName .. ".padding")
            end
            sbar.set(constants.items.SPACES_BRACKET, { children = ordered })
            selectWorkspaces(focusedWorkspace, nil)
        end)
    end)
end

-- Update only the changed workspaces (previous and current)
local function updateChangedWorkspaces(current, previous)
    if current then
        updateLabel(current)
    end
    if previous and previous ~= current then
        updateLabel(previous)
    end
end

-- Batch update labels for all workspaces instead of one at a time
local function updateAllLabels()
    for spaceName in pairs(spaces) do
        local workspaceName = spaceName:match("%.([^.]+)$")
        if workspaceName then updateLabel(workspaceName) end
    end
end

currentWorkspaceWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
    isShowingSpaces = env.isShowingMenu == "off"
    updateAllLabels()
    if not isShowingSpaces then
        for spaceName in pairs(spaces) do
            sbar.set(spaceName, { drawing = false })
            sbar.set(spaceName .. ".padding", { drawing = false })
        end
    end
    sbar.trigger("aerospace_workspace_change")
end)

currentWorkspaceWatcher:subscribe("aerospace_workspace_change", function(env)
    local focused = env.FOCUSED_WORKSPACE
    local prev = env.PREV_WORKSPACE

    if focused then
        local spaceName = constants.items.SPACES .. "." .. focused
        if not spaces[spaceName] then addWorkspaceItem(focused) end

        selectWorkspaces(focused, prev)

        updateChangedWorkspaces(focused, prev)
    end
end)

createWorkspaces()
