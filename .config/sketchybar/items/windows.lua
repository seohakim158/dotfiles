-- Ctrl-held popup listing every window on every workspace; click to focus, right-click to close.

-- == Modules ==
local settings = require("config.settings")
local ui = require("config.ui")
local aerospace = require("util.aerospace")

-- == Config ==
local barWidth = 1600
local popupHeight = 36
local itemHeight = 36
local hiddenOffset = -popupHeight - 30
local shownOffset = 10
local special_workspace = "\u{1003A1}" -- not listed

-- == State ==
local windowItems = {}
local isVisible = false
local renderedSignature = nil

-- == Helpers ==
local function sortWindows(windows)
    table.sort(windows, function(a, b)
        if a.workspace == b.workspace then
            return a.title < b.title
        end
        return a.workspace < b.workspace
    end)
end

local function truncateTitle(title, itemWidth)
    local maxTitleLength = math.floor(itemWidth / 10)
    if #title > maxTitleLength then
        return title:sub(1, maxTitleLength - 3) .. "..."
    end
    return title
end

-- == Items ==
sbar.add("item", "WINDOWS_PADDING", {
    position = "left",
    width = 20,
})

local anchor = sbar.add("item", "WINDOWS_ANCHOR", {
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

-- == Actions ==
local function clearPopupItems()
    for _, item in ipairs(windowItems) do sbar.remove(item.name) end
    windowItems = {}
end

local function createWindowItem(w, itemWidth)
    local item = sbar.add("item", "window_" .. w.id, {
        label = {
            string = "[" .. w.workspace .. "] " .. truncateTitle(w.title, itemWidth),
            align = "center",
        },
        icon = {
            font = settings.fonts.icons(),
            string = settings.icons.apps[w.app] or settings.icons.apps.default,
            align = "center",
        },
        width = itemWidth,
        padding_left = 0,
        padding_right = 0,
        position = "popup." .. windowsBracket.name,
        align = "center",
        background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7), height = itemHeight },
    })

    item:subscribe("mouse.entered", function()
        ui.animate(function()
            item:set({ background = { color = settings.colors.with_alpha(settings.colors.gra4, 0.3) } })
        end)
    end)

    item:subscribe("mouse.exited", function()
        ui.animate(function()
            item:set({ background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) } })
        end)
    end)

    item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
            sbar.exec("aerospace close --quit-if-last-window --window-id " .. w.id, aerospace.refresh)
        else
            sbar.exec("aerospace focus --window-id " .. w.id, aerospace.refresh)
        end
    end)

    windowItems[#windowItems + 1] = item
end

-- Rebuilds the popup from the shared aerospace state, but only when what it shows has changed.
local function render(animate)
    if not isVisible then return end

    local windows, parts = {}, {}
    for _, w in ipairs(aerospace.state.windows) do
        if w.workspace ~= special_workspace then
            local title = w.title ~= "" and w.title or w.app
            windows[#windows + 1] = { id = w.id, app = w.app, title = title, workspace = w.workspace }
            parts[#parts + 1] = w.id .. w.workspace .. title
        end
    end

    local signature = table.concat(parts, "\n")
    if signature == renderedSignature and not animate then return end
    renderedSignature = signature

    clearPopupItems()

    if #windows == 0 then
        windowsBracket:set({ popup = { drawing = true, y_offset = -10 } })
        return
    end

    sortWindows(windows)
    local itemWidth = barWidth / #windows
    for _, w in ipairs(windows) do
        createWindowItem(w, itemWidth)
    end

    local popup = { drawing = true, height = popupHeight, width = barWidth }
    if animate then
        popup.y_offset = hiddenOffset
        windowsBracket:set({ popup = popup })
        ui.animate(function()
            windowsBracket:set({ popup = { y_offset = shownOffset } })
        end)
    else
        popup.y_offset = shownOffset
        windowsBracket:set({ popup = popup })
    end
end

local function showWindows()
    if isVisible then return end
    isVisible = true
    render(true)          -- instantly, from the last known state
    aerospace.refresh()   -- and again if anything changed
end

local function hideWindows()
    if not isVisible then return end
    isVisible = false
    renderedSignature = nil

    ui.animate(function()
        windowsBracket:set({ popup = { y_offset = hiddenOffset } })
    end)

    sbar.delay(0.15, function()
        if isVisible then return end
        clearPopupItems()
        windowsBracket:set({ popup = { drawing = false } })
    end)
end

-- == Events ==
anchor:subscribe("ctrl_down_pressed", showWindows)
anchor:subscribe("ctrl_up_released", hideWindows)

aerospace.subscribe(function() render(false) end)
