-- local constants = require("constants")
-- local settings = require("config.settings")

-- local frontApps = {}
-- local isShowingSpaces = true

-- sbar.add("bracket", constants.items.FRONT_APPS, {}, { position = "left" })

-- local frontAppWatcher = sbar.add("item", { drawing = false, updates = true })
-- local swapWatcher = sbar.add("item", { drawing = false, updates = true })

-- local lastWindowState = nil

-- local function selectFocusedWindow(focusedWindowId)
--     for _, app in pairs(frontApps) do
--         local itemWindowId = app._windowId
--         local isSelected = itemWindowId == focusedWindowId
--         local color = isSelected and settings.colors.acc1 or settings.colors.acc2
--         local labelWidth = isSelected and "dynamic" or 0

--         sbar.animate("tanh", 7, function()
--             app:set({
--                 icon = { color = color, padding_left = 10, padding_right = 7 },
--                 label = { padding_right = 10, string = app._label_app, color = color, width = labelWidth },
--                 background = {
--                     color = settings.colors.with_alpha(settings.colors.acc1, 0.0),
--                     border_color = color,
--                 },
--                 padding_left = 0,
--                 padding_right = 7,
--             })

--             app._bracket:set({
--                 popup = {
--                     background = {
--                         border_color = color,
--                     }
--                 }
--             })

--             app._popup_label:set({
--                 icon = { color = color },
--                 label = { color = color }
--             })
--         end)
--     end
-- end

-- local function showWindowPopup(app)
--     local isSelected = false
--     sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
--         local id = output:match("id=(%d+)")
--         if id then
--             isSelected = (app._windowId == id)
--         end

--         local color = isSelected and settings.colors.acc1 or settings.colors.acc2

--         sbar.exec(constants.aerospace.LIST_WINDOWS, function(allWindows)
--             for line in string.gmatch(allWindows, "[^\n]+") do
--                 local parsed = {}
--                 for key, value in string.gmatch(line, "(%w+)=([^,]+)") do
--                     parsed[key] = value
--                 end
--                 if parsed.id == tostring(app._windowId) then
--                     local windowName = parsed.name or "?"
--                     app._window_name = windowName

--                     app._popup_label:set({
--                         icon = { string = app._label_app, width = 0, color = color },
--                         label = { string = "> " .. windowName, width = 0, color = color }
--                     })

--                     app._bracket:set({
--                         popup = {
--                             drawing = true,
--                             background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }
--                         }
--                     })

--                     sbar.animate("tanh", 15, function()
--                         app._popup_label:set({
--                             icon = { width = "dynamic" },
--                             label = { width = "dynamic" }
--                         })
--                     end)
--                 end
--             end
--         end)
--     end)
-- end

-- local function hideWindowPopup(app)
--     sbar.animate("tanh", 15, function()
--         app._popup_label:set({
--             icon = { width = 0 },
--             label = { width = 0 }
--         })
--     end)

--     sbar.delay(0.2, function()
--         app._bracket:set({ popup = { drawing = false } })
--     end)

--     sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
--         local id = output:match("id=(%d+)")
--         local isSelected = id and (app._windowId == id)
--         local color = isSelected and settings.colors.acc1 or settings.colors.acc2

--         sbar.animate("tanh", 15, function()
--             app:set({
--                 icon = { color = color },
--                 label = { color = color },
--                 background = { color = settings.colors.transparent, border_color = color }
--             })
--         end)
--     end)
-- end

-- local function updateWindows(windows)
--     if windows == lastWindowState then return end
--     lastWindowState = windows

--     local oldItems = {}
--     for name, item in pairs(frontApps) do
--         oldItems[name] = item
--     end

--     for _, item in pairs(oldItems) do
--         sbar.animate("tanh", 7, function()
--             item:set({
--                 icon = { color = settings.colors.with_alpha(settings.colors.acc2, 0.0) },
--                 label = { color = settings.colors.with_alpha(settings.colors.acc2, 0.0), width = 0 },
--                 background = {
--                     border_color = settings.colors.acc2,
--                 }
--             })
--         end)
--     end

--     sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")
--     frontApps = {}

--     for window in string.gmatch(windows, "[^\n]+") do
--         local parsed = {}
--         for key, value in string.gmatch(window, "(%w+)=([^,]+)") do parsed[key] = value end

--         local windowId, appName, windowName = parsed.id, parsed.app, parsed.name
--         appName = appName:gsub("Shottr", "Screenshots")
--         local icon = settings.icons.apps[appName] or settings.icons.apps.default
--         local itemName = constants.items.FRONT_APPS .. "." .. appName .. "." .. windowId

--         local appItem = sbar.add("item", itemName, {
--             icon = {
--                 string = icon,
--                 font = settings.fonts.icons(),
--                 padding_right = 7,
--                 padding_left = 10,
--                 color = settings.colors.with_alpha(settings.colors.acc2, 0.0)
--             },
--             label = {
--                 string = appName,
--                 width = 0,
--                 padding_right = 10,
--                 padding_left = 0,
--                 color = settings.colors.with_alpha(settings.colors.acc2, 0.0)
--             },
--             background = {
--                 border_color = settings.colors.acc2,
--                 padding_left = 2,
--                 padding_right = 2,
--             },
--             padding_left = 0,
--             padding_right = 7,
--         })

--         local bracket = sbar.add("bracket", itemName .. ".bracket", { appItem.name }, {
--             popup = {
--                 align = "left",
--                 background = {
--                     drawing = true,
--                     color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7),
--                     border_color = settings.colors.acc2,
--                     border_width = 2,
--                 },
--             },
--         })

--         local popupLabel = sbar.add("item", {
--             position = "popup." .. bracket.name,
--             icon = {
--                 string = appName,
--                 font = { size = settings.dimens.text.label, style = "Bold" },
--                 padding_left = 15,
--                 padding_right = 7,
--                 width = 0,
--                 color = settings.colors.acc2
--             },
--             label = {
--                 string = windowName or "?",
--                 font = { size = settings.dimens.text.label },
--                 padding_left = 0,
--                 padding_right = 15,
--                 align = "left",
--                 width = 0,
--                 color = settings.colors.acc2
--             },
--         })

--         appItem._windowId = windowId
--         appItem._label_app = appName
--         appItem._window_name = windowName or "?"
--         appItem._bracket = bracket
--         appItem._popup_label = popupLabel

--         frontApps[itemName] = appItem

--         appItem:subscribe("mouse.clicked", function(env)
--             if env.BUTTON == "right" then
--                 sbar.exec("aerospace close --quit-if-last-window --window-id " .. windowId)
--                 getWindows()
--             else
--                 sbar.exec("aerospace focus --window-id " .. windowId)
--                 selectFocusedWindow(windowId)
--                 hideWindowPopup(appItem)
--             end
--         end)

--         appItem:subscribe("mouse.entered", function()
--             showWindowPopup(appItem)
--         end)

--         appItem:subscribe("mouse.exited", function()
--             hideWindowPopup(appItem)
--         end)

--         appItem:subscribe(constants.events.FRONT_APP_SWITCHED, function()
--             sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
--                 local id = output:match("id=(%d+)")
--                 if id then selectFocusedWindow(id) end
--             end)
--         end)

--         appItem:subscribe("popup_escape", function()
--             hideWindowPopup(appItem)
--         end)
--     end

--     for _, app in pairs(frontApps) do
--         sbar.animate("tanh", 10, function()
--             app:set({
--                 icon = { color = settings.colors.acc2 },
--                 label = { color = settings.colors.acc2, width = 0 },
--                 background = {
--                     border_color = settings.colors.acc2,
--                 }
--             })
--         end)
--     end

--     sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
--         local id = output:match("id=(%d+)")
--         if id then selectFocusedWindow(id) end
--     end)
-- end

-- local function getWindows()
--     if isShowingSpaces then
--         sbar.exec(constants.aerospace.LIST_WINDOWS, updateWindows)
--     end
-- end

-- frontAppWatcher:subscribe({
--     "aerospace_workspace_change",
--     "front_app_switched",
--     "space_windows_change",
-- }, getWindows)

-- swapWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
--     isShowingSpaces = env.isShowingMenu == "off"
--     sbar.set("/" .. constants.items.FRONT_APPS .. "\\..*/", { drawing = isShowingSpaces })
-- end)

local constants = require("constants")
local settings = require("config.settings")

local frontApps = {}
local isShowingSpaces = true

sbar.add("bracket", constants.items.FRONT_APPS, {}, { position = "left" })

local frontAppWatcher = sbar.add("item", { drawing = false, updates = true })
local swapWatcher = sbar.add("item", { drawing = false, updates = true })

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

local function clean_window_name(name)
    if not name or name == "" then return "?" end
    return utf8_truncate(
        name
        :gsub("/Users/davidseohakim", "~")
        :gsub("tmux", "Terminal")
        :gsub("-Elements Settings", "")
        :gsub("- qutebrowser", "")
        :gsub("@pupils.nlcsjeju.kr -- North London Collegiate School Jeju Mail", "")
        :gsub("@gmail.com", "")
        :gsub("Spotify Free", "Spotify"),
        25
    )
end

local lastWindowState = nil

local function selectFocusedWindow(focusedWindowId)
    for _, app in pairs(frontApps) do
        local itemWindowId = app._windowId
        local isSelected = itemWindowId == focusedWindowId
        local color = isSelected and settings.colors.acc1 or settings.colors.acc2
        local width = isSelected and app._app_width or 0

        sbar.animate("tanh", 7, function()
            app:set({
                icon = { color = color, padding_left = 10, padding_right = 7 },
                label = { padding_right = 10, string = app._label_full, color = color, width = width },
                background = {
                    color = settings.colors.with_alpha(settings.colors.acc3, 0.0),
                    border_color = color,
                },
                padding_left = 0,
                padding_right = 7,
            })
        end)

        app:subscribe("mouse.entered", function()
            sbar.trigger("geek_off")
            sbar.exec(constants.aerospace.LIST_WINDOWS, function(allWindows)
                for line in string.gmatch(allWindows, "[^\n]+") do
                    local parsed = {}
                    for key, value in string.gmatch(line, "(%w+)=([^,]+)") do
                        parsed[key] = value
                    end
                    if parsed.id == tostring(app._windowId) then
                        app._label_full = app._label_app .. " > " .. clean_window_name(parsed.name)
                        break
                    end
                end

                sbar.animate("tanh", 15, function()
                    app:set({
                        label = { padding_right = 10, padding_left = 2, string = app._label_full, width = "dynamic" },
                    })
                end)
            end)
        end)

        app:subscribe("mouse.exited", function()
            sbar.trigger("geek_on")
            color = isSelected and settings.colors.acc1 or settings.colors.acc2
            width = isSelected and app._app_width or 0
            sbar.animate("tanh", 15, function()
                app:set({
                    label = { padding_right = isSelected and 0 or 10, padding_left = 0, string = app._label_full, color = color, width = width },
                })
            end)
        end)
    end
end

local function updateWindows(windows)
    if windows == lastWindowState then return end
    lastWindowState = windows

    for _, item in pairs(frontApps) do
        sbar.animate("tanh", 7, function()
            item:set({
                icon = { color = settings.colors.with_alpha(settings.colors.acc2, 0.0) },
                label = { color = settings.colors.with_alpha(settings.colors.acc2, 0.0), width = 0 },
                background = { border_color = settings.colors.acc2 }
            })
        end)
    end

    sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")
    frontApps = {}

    local windowList = {}
    for window in string.gmatch(windows, "[^\n]+") do
        local parsed = {}
        for key, value in string.gmatch(window, "(%w+)=([^,]+)") do
            parsed[key] = value
        end
        table.insert(windowList, parsed)
    end

    for _, parsed in ipairs(windowList) do
        local windowId, appName, windowName = parsed.id, parsed.app, parsed.name
        appName = appName:gsub("Shottr", "Screenshots")
        local icon = settings.icons.apps[appName] or settings.icons.apps.default
        local itemName = constants.items.FRONT_APPS .. "." .. appName .. "." .. windowId

        local appItem = sbar.add("item", itemName, {
            icon = {
                string = icon,
                font = settings.fonts.icons(),
                width = 34,
                color = settings.colors.with_alpha(settings.colors.acc2, 0.0)
            },
            label = {
                string = appName,
                width = 0,
                padding_right = 0,
                padding_left = 0,
                color = settings.colors.with_alpha(settings.colors.acc2, 0.0)
            },
            background = {
                border_color = settings.colors.acc2,
                padding_left = 2,
                padding_right = 2,
            },
            padding_left = 0,
            padding_right = 7,
        })

        appItem._windowId = windowId
        appItem._label_app = appName
        appItem._label_full = appName .. " > " .. clean_window_name(windowName)
        appItem._app_width = #appName * 7.3 + 11

        frontApps[itemName] = appItem

        appItem:subscribe("mouse.clicked", function(env)
            if env.BUTTON == "right" then
                sbar.exec("aerospace close --quit-if-last-window --window-id " .. windowId)
                getWindows()
            else
                sbar.exec("aerospace focus --window-id " .. windowId)
                selectFocusedWindow(windowId)
            end
        end)

        appItem:subscribe(constants.events.FRONT_APP_SWITCHED, function()
            sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
                local id = output:match("id=(%d+)")
                if id then selectFocusedWindow(id) end
            end)
        end)
    end

    -- Single aerospace call to get focused window, then update all at once
    sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
        local focusedId = output:match("id=(%d+)")

        -- Batch update all items
        for _, app in pairs(frontApps) do
            local isSelected = (focusedId and app._windowId == focusedId)
            local color = isSelected and settings.colors.acc1 or settings.colors.acc2
            local width = isSelected and app._app_width or 0

            sbar.animate("tanh", 10, function()
                app:set({
                    icon = { color = color },
                    label = { color = color, width = width },
                    background = { border_color = color }
                })
            end)
        end

        -- Update selection after animation
        if focusedId then
            selectFocusedWindow(focusedId)
        end
    end)
end

local function getWindows()
    if isShowingSpaces then
        sbar.exec(constants.aerospace.LIST_WINDOWS, updateWindows)
    end
end

frontAppWatcher:subscribe({
    "aerospace_workspace_change",
    "front_app_switched",
    "space_windows_change",
}, getWindows)

swapWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
    isShowingSpaces = env.isShowingMenu == "off"
    sbar.set("/" .. constants.items.FRONT_APPS .. "\\..*/", { drawing = isShowingSpaces })
end)
