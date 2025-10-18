local constants        = require("constants")
local settings         = require("config.settings")

local maxItems <const> = 15
local menuItems        = {}
local menuOpenState    = {}
local hovering         = {}
local isShowingMenu    = false

local frontAppWatcher  = sbar.add("item", { drawing = false, updates = true })
local swapWatcher      = sbar.add("item", { drawing = false, updates = true })

sbar.add("event", "menu_closed")
local menuCloseWatcher = sbar.add("item", { drawing = false, updates = true })
menuCloseWatcher:subscribe("menu_closed", function(env)
    local idx = tonumber(env.INDEX)
    if idx and menuItems[idx] and menuOpenState[idx] then
        menuOpenState[idx] = false
        sbar.animate("tanh", 15, function()
            menuItems[idx]:set({
                label = { color = settings.colors.white },
                background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) }
            })
        end)
    end
end)

local function setMenuVisual(idx, animated)
    local it = menuItems[idx]
    if not it then return end

    local alpha = 0.0
    local labelColor = settings.colors.white

    if hovering[idx] then
        alpha = 1.0
        labelColor = settings.colors.black
    elseif menuOpenState[idx] then
        alpha = 0.3
        labelColor = settings.colors.white
    end

    sbar.animate("tanh", 15, function()
        it:set({
            background = { color = settings.colors.with_alpha(settings.colors.dirty_white, alpha) }
        })
    end)

    if animated then
        sbar.animate("tanh", 15, function()
            it:set({ label = { color = labelColor } })
        end)
    else
        it:set({ label = { color = labelColor } })
    end
end

local function closeAllMenus()
    for idx, open in pairs(menuOpenState) do
        if open then
            menuOpenState[idx] = false
            setMenuVisual(idx, true)
        end
    end
end

local function anyMenuOpen()
    for _, open in pairs(menuOpenState) do
        if open then return true end
    end
    return false
end

local function createPlaceholders()
    for index = 1, maxItems do
        menuOpenState[index] = false
        hovering[index] = false

        local item = sbar.add("item", constants.items.MENU .. "." .. index, {
            drawing = false,
            icon = { drawing = false },
            width = "dynamic",
            label = {
                font = {
                    style = index == 1 and settings.fonts.styles.bold or settings.fonts.styles.regular,
                    size = 12,
                },
                color = settings.colors.white,
                padding_left = 11,
                padding_right = 11,
            },
            height = 36,
            background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
            click_script = "$CONFIG_DIR/bridge/menus/bin/menus -s " .. index,
        })

        item:subscribe("mouse.clicked", function()
            closeAllMenus()
            menuOpenState[index] = true
            setMenuVisual(index, true)
        end)

        item:subscribe("mouse.entered", function()
            hovering[index] = true
            if anyMenuOpen() and not menuOpenState[index] then
                closeAllMenus()
                menuOpenState[index] = true
            end
            setMenuVisual(index, true)
        end)

        item:subscribe("mouse.exited", function()
            hovering[index] = false
            setMenuVisual(index, true)
        end)

        menuItems[index] = item
    end
end

local function updateMenus()
    sbar.exec("$CONFIG_DIR/bridge/menus/bin/menus -l", function(menusOut)
        local idx = 1
        for labelText in string.gmatch(menusOut, "[^\r\n]+") do
            labelText = labelText:gsub("Shottr", "ScrShts")
            if idx > maxItems then break end
            local it = menuItems[idx]
            if it then
                it:set({ label = labelText, width = "dynamic" })
                setMenuVisual(idx, false)
                it:set({ drawing = isShowingMenu })
            end
            idx = idx + 1
        end

        for i = idx, maxItems do
            menuOpenState[i] = false
            hovering[i] = false
            local it = menuItems[i]
            if it then
                sbar.animate("tanh", 15, function()
                    it:set({
                        drawing = false,
                        width = 0,
                        label = { color = settings.colors.transparent or settings.colors.white },
                        background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
                    })
                end)
            end
        end
    end)

    sbar.set(constants.items.MENU .. ".padding", { drawing = isShowingMenu })
end

frontAppWatcher:subscribe(constants.events.FRONT_APP_SWITCHED, updateMenus)
frontAppWatcher:subscribe("space_windows_change", updateMenus)

swapWatcher:subscribe(constants.events.SWAP_MENU_AND_SPACES, function(env)
    isShowingMenu = env.isShowingMenu == "on"
    updateMenus()
end)

sbar.add("event", "popup_escape")
local escapeWatcher = sbar.add("item", { drawing = false, updates = true })
escapeWatcher:subscribe("popup_escape", function()
    closeAllMenus()
end)

createPlaceholders()
