local constants = require("constants")
local settings = require("config.settings")

local calendarPopupItems = {}

local events = sbar.add("item", constants.items.EVENTS, {
    position = "right",
    icon = {
        string = settings.icons.text.calendar,
        color = settings.colors.evt,
        width = 38,
        align = "center",
    },
    label = {
        width = 0,
        padding_left = 0,
        padding_right = 7 + 6, --HARD CODED
        color = settings.colors.evt,
    },
    padding_right = settings.dimens.padding.spacing,
    -- background = { color = settings.colors.bg1 },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.evt,
    },
    popup = {
        background = {
            color = settings.colors.black,
            border_color = settings.colors.evt,
        },
        height = 30,
    },
})

local function get_upcoming_events()
    local handle = io.popen(
        "icalbuddy -n -nc -npn -b '' -ps '|%|' -po title,datetime -iep title,datetime -tf '%H:%M' -df '%Y-%m-%d' eventsToday+7")
    if not handle then return {} end
    local result = handle:read("*a")
    handle:close()

    local event_list = {}
    for line in result:gmatch("[^\r\n]+") do
        local title, datetime = line:match("^(.-)%%(.*)$")
        if title and datetime then
            title = title:match("^%s*(.-)%s*$")
            datetime = datetime:match("^%s*(.-)%s*$")

            local date_part, time_part = "", ""
            datetime = datetime:lower()
            time_part = datetime:match("(%d%d:%d%d)")
            local base = datetime:gsub("(%d%d:%d%d)", ""):gsub("%s+", " ")

            if base:find("day after tomorrow") then
                date_part = os.date("%Y-%m-%d", os.time() + 2 * 86400)
            elseif base:find("tomorrow") then
                date_part = os.date("%Y-%m-%d", os.time() + 86400)
            elseif base:find("today") then
                date_part = os.date("%Y-%m-%d")
            else
                date_part = datetime:match("%d%d%d%d%-%d%d%-%d%d") or ""
            end

            local day_abbrev = ""
            if date_part ~= "" then
                local y, m, d = date_part:match("(%d+)-(%d+)-(%d+)")
                if y and m and d then
                    local timestamp = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d) })
                    day_abbrev = os.date("%a", timestamp):upper():sub(1, 3)
                end
            end

            if #title > 40 then
                title = title:sub(1, 37) .. "..."
            end

            table.insert(event_list,
                { title = title, time = time_part or "", date = day_abbrev or "", raw_date = date_part })
        end
    end

    local limited = {}
    for i = 1, math.min(7, #event_list) do
        table.insert(limited, event_list[i])
    end

    return limited
end

local function count_today_events()
    local today = os.date("%Y-%m-%d")
    local handle = io.popen(
        "icalbuddy -n -nc -npn -b '' -ps '|%|' -po title,datetime -iep title,datetime -tf '%H:%M' -df '%Y-%m-%d' eventsToday")
    if not handle then return 0 end
    local result = handle:read("*a")
    handle:close()
    local count = 0
    for _ in result:gmatch("[^\r\n]+") do
        count = count + 1
    end
    return count
end

local function clear_popup_items()
    for _, name in ipairs(calendarPopupItems) do
        sbar.remove(name)
    end
    calendarPopupItems = {}
end

local function update_popup()
    clear_popup_items()

    local event_list = get_upcoming_events()

    if #event_list == 0 then
        events:set({
            icon = { string = settings.icons.text.calendar }
        })
        local name = constants.items.EVENTS .. ".popup.row_0"
        sbar.add("item", name, {
            position = "popup." .. events.name,
            icon = { drawing = "off" },
            label = {
                string = "No events scheduled",
                color = settings.colors.white,
                font = { size = 11 },
            },
        })
        table.insert(calendarPopupItems, name)
    else
        for i, event in ipairs(event_list) do
            local name = constants.items.EVENTS .. ".popup.row_" .. i
            sbar.add("item", name, {
                position = "popup." .. events.name,
                icon = { drawing = "off" },
                label = {
                    string = string.format("%s %s | %s", event.date, event.time ~= "" and event.time or " | ",
                        event.title),
                    color = settings.colors.white,
                    font = { size = 11 },
                },
            })
            table.insert(calendarPopupItems, name)
        end
    end
end

events:subscribe("mouse.entered", function()
    events:set({ label = { string = count_today_events() } })

    sbar.animate("tanh", 15, function()
        events:set({
            -- icon = { color = settings.colors.black },
            label = { width = "dynamic" },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) },
        })
    end)
end)

local popup_visible = false

events:subscribe("mouse.exited", function()
    local bgAlpha = popup_visible and 0.3 or 0.0
    sbar.animate("tanh", 15, function()
        events:set({
            -- icon = { color = settings.colors.evt },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.evt, bgAlpha) },
        })
    end)
end)

events:subscribe("mouse.clicked", function()
    popup_visible = not popup_visible

    if popup_visible then
        update_popup()
        events:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            events:set({
                popup = { label = { color = settings.colors.with_alpha(settings.colors.white, 1.0) }, background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 1.0) } },
            })
        end)
    else
        sbar.animate("tanh", 15, function()
            events:set({
                popup = { label = { color = settings.colors.with_alpha(settings.colors.white, 0.0) }, background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } },
            })
        end)

        sbar.delay(0.2, function()
            events:set({ popup = { drawing = false } })
            clear_popup_items()
        end)
    end
end)

events:subscribe("popup_escape", function()
    popup_visible = false
    sbar.animate("tanh", 15, function()
        events:set({
            icon = { color = settings.colors.evt },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.evt, 0.0) },
        })
        events:set({
            popup = { label = { color = settings.colors.with_alpha(settings.colors.white, 0.0) }, background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } },
        })
    end)
    sbar.delay(0.2, function()
        events:set({ popup = { drawing = false } })
        clear_popup_items()
    end)
end)
