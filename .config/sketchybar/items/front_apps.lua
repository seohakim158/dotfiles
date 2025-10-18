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
    if not name or name == "" then
        return "?"
    end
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
        local color = isSelected and settings.colors.white or settings.colors.grey
        local width = isSelected and app._app_width or 0

        sbar.animate("tanh", 7, function()
            app:set({
                label = { padding_right = isSelected and 0 or 10, string = app._label_full, color = color, width = width },
                icon = { color = color },
                background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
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
                        label = { padding_right = isSelected and 0 or 10, string = app._label_full, width = "dynamic" },
                        -- icon = { color = hoverColor },
                        -- background = { color = isSelected and settings.colors.with_alpha(settings.colors.dirty_white, 0.0) or settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
                    })
                end)
            end)
        end)

        app:subscribe("mouse.exited", function()
            sbar.trigger("geek_on")
            color = isSelected and settings.colors.white or settings.colors.grey
            width = isSelected and app._app_width or 0
            sbar.animate("tanh", 15, function()
                app:set({
                    label = { padding_right = isSelected and 0 or 10, string = app._label_full, color = color, width = width },
                    -- icon = { color = color },
                    -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
                })
            end)
        end)
    end
end

local function updateWindows(windows)
    if windows == lastWindowState then return end
    lastWindowState = windows

    local oldItems = {}
    for name, item in pairs(frontApps) do
        oldItems[name] = item
    end

    for _, item in pairs(oldItems) do
        sbar.animate("tanh", 7, function()
            item:set({
                icon = { color = settings.colors.with_alpha(settings.colors.grey, 0.0) },
                label = { color = settings.colors.with_alpha(settings.colors.grey, 0.0), width = 0 }
            })
        end)
    end

    sbar.delay(0.1, function()
        sbar.remove("/" .. constants.items.FRONT_APPS .. "\\.*/")
        frontApps = {}

        for window in string.gmatch(windows, "[^\n]+") do
            local parsed = {}
            for key, value in string.gmatch(window, "(%w+)=([^,]+)") do parsed[key] = value end

            local windowId, appName, windowName = parsed.id, parsed.app, parsed.name
            appName = appName:gsub("Shottr", "Screenshots")
            local icon = settings.icons.apps[appName] or settings.icons.apps.default
            local itemName = constants.items.FRONT_APPS .. "." .. appName .. "." .. windowId

            local appItem = sbar.add("item", itemName, {
                icon = { string = icon, font = settings.fonts.icons(), padding_right = 0, color = settings.colors.with_alpha(settings.colors.grey, 0.0) },
                label = { string = appName, width = 0, padding_right = 0, color = settings.colors.with_alpha(settings.colors.grey, 0.0) },
                padding_left = 0,
                padding_right = 10,
            })

            appItem._windowId = windowId
            appItem._label_app = appName
            appItem._label_full = appName .. " > " .. clean_window_name(windowName)
            appItem._app_width = #appName * 7.8 + 7.8

            frontApps[itemName] = appItem

            appItem:subscribe("mouse.clicked", function(env)
                if env.BUTTON == "right" then
                    sbar.exec("aerospace close --window-id " .. windowId)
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

        for _, app in pairs(frontApps) do
            sbar.animate("tanh", 10, function()
                local isSelected = false
                sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
                    local id = output:match("id=(%d+)")
                    if id then
                        isSelected = (app._windowId == id)
                    end
                end)
                app:set({
                    icon = { color = settings.colors.grey },
                    label = { color = settings.colors.grey, width = isSelected and app._app_width or 0 },
                })
            end)
        end

        sbar.exec(constants.aerospace.GET_CURRENT_WINDOW, function(output)
            local id = output:match("id=(%d+)")
            if id then selectFocusedWindow(id) end
        end)
    end)
end

function getWindows()
    if isShowingSpaces then
        sbar.delay(0.3, function()
            sbar.exec(constants.aerospace.LIST_WINDOWS, updateWindows)
        end)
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
