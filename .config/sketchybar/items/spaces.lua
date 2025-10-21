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

local function selectCurrentWorkspace(focusedWorkspaceName)
    focusedWorkspace = focusedWorkspaceName
    for sid, item in pairs(spaces) do
        if item ~= nil then
            local isSelected = sid == constants.items.SPACES .. "." .. focusedWorkspaceName
            sbar.animate("tanh", 7, function()
                item:set({
                    icon = { color = isSelected and settings.colors.white or settings.colors.grey },
                    label = { color = isSelected and settings.colors.white or settings.colors.grey },
                    background = { color = settings.colors.transparent },
                    padding_right = isSelected and 5 or 0
                })
            end)
        end
    end
end

local function updateLabel(workspaceName)
    local spaceName = constants.items.SPACES .. "." .. workspaceName
    local item = spaces[spaceName]
    if not item then return end

    -- Only update if visible
    if not isShowingSpaces then return end

    local cmd = 'aerospace list-windows --workspace "' .. workspaceName .. '" --json | jq -r ".[].\\\"app-name\\\""'
    sbar.exec(cmd, function(output)
        local icons_str = ""
        for appName in output:gmatch("[^\r\n]+") do
            local icon = settings.icons.apps[appName] or settings.icons.apps["default"]
            icons_str = icons_str .. icon .. " "
        end

        sbar.animate("tanh", 7, function()
            if icons_str ~= "" or workspaceName == focusedWorkspace then
                item:set({
                    label = { string = icons_str, width = (workspaceName == focusedWorkspace) and 0 or "dynamic" },
                    drawing = isShowingSpaces
                })
                sbar.set(spaceName .. ".padding", { drawing = isShowingSpaces })
            else
                item:set({ drawing = false })
                sbar.set(spaceName .. ".padding", { drawing = false })
            end
        end)
    end)
end

local function addWorkspaceItem(workspaceName)
    local spaceName = constants.items.SPACES .. "." .. workspaceName

    spaces[spaceName] = sbar.add("item", spaceName, {
        drawing = isShowingSpaces,
        label = {
            padding_left = 0,
            font = { family = "sketchybar-app-font" },
            y_offset = -2,
        },
        icon = {
            string = workspaceName,
            color = settings.colors.white,
            font = {
                style = "Regular",
                size = 15.0,
            },
        },
        background = {
            color = settings.colors.bg1,
        },
        click_script = "aerospace workspace " .. workspaceName,
    })

    updateLabel(workspaceName)

    spaces[spaceName]:subscribe("mouse.entered", function()
        local isFocused = workspaceName == focusedWorkspace
        sbar.animate("tanh", 15, function()
            spaces[spaceName]:set({
                icon = { color = isFocused and settings.colors.white or settings.colors.dirty_white },
                label = {
                    color = isFocused and settings.colors.white or settings.colors.dirty_white,
                    width = "dynamic",
                },
            })
        end)
    end)

    spaces[spaceName]:subscribe("mouse.exited", function()
        local isFocused = workspaceName == focusedWorkspace
        sbar.animate("tanh", 15, function()
            spaces[spaceName]:set({
                icon = { color = isFocused and settings.colors.white or settings.colors.grey },
                label = {
                    color = isFocused and settings.colors.white or settings.colors.grey,
                    width = isFocused and 0 or nil,
                },
            })
        end)
    end)

    for _, event in ipairs({
        "aerospace_workspace_change",
        "front_app_switched",
        "space_windows_change",
    }) do
        spaces[spaceName]:subscribe(event, function()
            updateLabel(workspaceName)
        end)
    end

    sbar.add("item", spaceName .. ".padding", {
        drawing = isShowingSpaces,
        width = 7,
    })
end

local function createWorkspaces()
    resetAllWorkspaces()

    sbar.exec(constants.aerospace.GET_CURRENT_WORKSPACE, function(focusedWorkspaceOutput)
        focusedWorkspace = focusedWorkspaceOutput:match("[^\r\n]+")

        sbar.exec(constants.aerospace.LIST_ALL_WORKSPACES, function(allWorkspacesOutput)
            local workspaceBuffer = {}
            for workspaceName in allWorkspacesOutput:gmatch("[^\r\n]+") do
                table.insert(workspaceBuffer, workspaceName)
            end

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
            selectCurrentWorkspace(focusedWorkspace)
        end)
    end)
end

currentWorkspaceWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
    isShowingSpaces = env.isShowingMenu == "off"

    if isShowingSpaces then
        -- Show all workspaces and update labels
        sbar.delay(0, function()
            for spaceName, _ in pairs(spaces) do
                local workspaceName = spaceName:match("%.([^.]+)$")
                if workspaceName then
                    updateLabel(workspaceName)
                end
            end
        end)

        sbar.trigger("aerospace_workspace_change")
    else
        -- Hide all workspace items and their paddings immediately
        for spaceName, _ in pairs(spaces) do
            sbar.set(spaceName, { drawing = false })
            sbar.set(spaceName .. ".padding", { drawing = false })
        end
    end
end)

currentWorkspaceWatcher:subscribe("aerospace_workspace_change", function(env)
    local focused = env.FOCUSED_WORKSPACE
    if focused then
        local spaceName = constants.items.SPACES .. "." .. focused
        if not spaces[spaceName] then
            addWorkspaceItem(focused)
        end
        selectCurrentWorkspace(focused)
    end

    -- Batch update labels
    sbar.delay(0, function()
        for spaceName, _ in pairs(spaces) do
            local wsName = spaceName:match("%.([^.]+)$")
            if wsName then
                updateLabel(wsName)
            end
        end
    end)
end)

createWorkspaces()
