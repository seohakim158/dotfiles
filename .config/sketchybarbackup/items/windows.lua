local constants = require("constants")
local settings = require("config.settings")

local windowItems = {}
local isVisible = false
local lastFocusedWorkspace = nil
local barWidth = 1600

sbar.add("item", "WINDOWS_PADDING", {
    drawing = true,
    position = "left",
    width = 20,
})

local anchor = sbar.add("item", "WINDOWS_ANCHOR", {
    drawing = true,
    position = "left",
    width = 0,
})

local windowsBracket = sbar.add("bracket", "WINDOWS_BRACKET", { anchor.name }, {
    popup = {
        align = "left",
        background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7), border_width = 0 },
        drawing = false,
        horizontal = true,
    },
})

local function clearPopupItems()
    for _, item in pairs(windowItems) do sbar.remove(item) end
    windowItems = {}
end

local function updateWindows(animate)
    if not isVisible then return end

    sbar.exec(constants.aerospace.GET_CURRENT_WORKSPACE, function(focusedWorkspace)
        focusedWorkspace = focusedWorkspace:gsub("\n", ""):match("%S+")
        if not focusedWorkspace then return end

        if focusedWorkspace == lastFocusedWorkspace and not animate then
            return
        end

        lastFocusedWorkspace = focusedWorkspace

        clearPopupItems()

        sbar.exec(constants.aerospace.LIST_ALL_WORKSPACES, function(allWorkspacesOutput)
            local nonFocusedWorkspaces = {}
            for ws in allWorkspacesOutput:gmatch("[^\n]+") do
                if ws ~= focusedWorkspace then table.insert(nonFocusedWorkspaces, ws) end
            end

            local windows = {}
            local counter = 1
            local pending = #nonFocusedWorkspaces
            if pending == 0 then
                windowsBracket:set({ popup = { drawing = true, y_offset = -10 } })
                return
            end

            for _, ws in ipairs(nonFocusedWorkspaces) do
                sbar.exec(
                    "aerospace list-windows --workspace " ..
                    ws .. " --format 'id=%{window-id},app=%{app-name},name=%{window-title}'", function(output)
                        for line in output:gmatch("[^\n]+") do
                            local id, app, title = line:match("id=(%d+),app=([^,]+),name=(.+)")
                            if id and app then
                                if not title or title == "" then title = app .. "-" .. counter end
                                table.insert(windows, { id = id, app = app, title = title, workspace = ws })
                                counter = counter + 1
                            end
                        end

                        pending = pending - 1
                        if pending == 0 then
                            table.sort(windows, function(a, b)
                                if a.workspace == b.workspace then
                                    return a.title < b.title
                                else
                                    return a.workspace < b.workspace
                                end
                            end)

                            local numWindows = #windows

                            local itemWidth = barWidth / numWindows

                            for _, w in ipairs(windows) do
                                local itemId = "window_" .. w.id

                                local displayTitle = w.title
                                local maxTitleLength = math.floor(itemWidth / 10)
                                if #displayTitle > maxTitleLength then
                                    displayTitle = displayTitle:sub(1, maxTitleLength - 3) .. "..."
                                end

                                local item = sbar.add("item", itemId, {
                                    label = {
                                        string = "[" .. w.workspace .. "] " .. displayTitle,
                                        color = settings.colors.white,
                                        align = "center",
                                    },
                                    icon = {
                                        font = settings.fonts.icons(),
                                        string = settings.icons.apps[w.app] or settings.icons.apps.default,
                                        color = settings.colors.white,
                                        align = "center",
                                    },
                                    width = itemWidth,
                                    padding_left = 0,
                                    padding_right = 0,
                                    position = "popup." .. windowsBracket.name,
                                    align = "center",
                                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7), height = 36 },
                                })

                                item:subscribe("mouse.entered", function()
                                    sbar.animate("tanh", 15, function()
                                        item:set({
                                            background = { color = settings.colors.with_alpha(settings.colors.gra4, 0.3) }
                                        })
                                    end)
                                end)

                                item:subscribe("mouse.exited", function()
                                    sbar.animate("tanh", 15, function()
                                        item:set({
                                            background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }
                                        })
                                    end)
                                end)

                                item:subscribe("mouse.clicked", function(env)
                                    if env.BUTTON == "right" then
                                        sbar.exec("aerospace close --quit-if-last-window --window-id " .. w.id,
                                            function()
                                                sbar.remove(item)
                                                for i, itm in ipairs(windowItems) do
                                                    if itm == item then
                                                        table.remove(windowItems, i)
                                                        break
                                                    end
                                                end

                                                local numRemaining = #windowItems
                                                if numRemaining > 0 then
                                                    local newItemWidth = barWidth / numRemaining
                                                    for _, itm in ipairs(windowItems) do
                                                        itm:set({
                                                            width = newItemWidth,
                                                        })
                                                    end
                                                end

                                                updateWindows(false)
                                            end)
                                    else
                                        sbar.exec("aerospace focus --window-id " .. w.id, function()
                                            updateWindows(false)
                                        end)
                                    end
                                end)
                                windowItems[#windowItems + 1] = item
                            end

                            local popupHeight = 36
                            local popupWidth = barWidth

                            if animate then
                                windowsBracket:set({
                                    popup = {
                                        drawing = true,
                                        y_offset = -popupHeight - 30,
                                        height = popupHeight,
                                        width = popupWidth,
                                    }
                                })
                                sbar.animate("tanh", 15, function()
                                    windowsBracket:set({ popup = { y_offset = 10 } })
                                end)
                            else
                                windowsBracket:set({
                                    popup = {
                                        drawing = true,
                                        y_offset = 10,
                                        height = popupHeight,
                                        width = popupWidth,
                                    }
                                })
                            end
                        end
                    end)
            end
        end)
    end)
end

local function showWindows()
    if isVisible then return end
    isVisible = true
    updateWindows(true)
end

local function hideWindows()
    if not isVisible then return end
    isVisible = false

    local popupHeight = 36

    sbar.animate("tanh", 15, function()
        windowsBracket:set({ popup = { y_offset = -popupHeight - 30 } })
    end)

    sbar.delay(0.15, function()
        clearPopupItems()
        windowsBracket:set({ popup = { drawing = false } })
    end)
end

anchor:subscribe("ctrl_down_pressed", function()
    showWindows()
end)

anchor:subscribe("ctrl_up_released", function()
    hideWindows()
end)

anchor:subscribe({
    "aerospace_workspace_changed",
    "front_app_switched",
    "update_windows",
}, function()
    updateWindows(false)
end)
