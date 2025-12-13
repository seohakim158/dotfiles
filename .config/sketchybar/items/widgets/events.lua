local constants = require("constants")
local settings = require("config.settings")

local popup_items = {}
local popup_visible = false
local popup_mode = "today"

local events = sbar.add("item", constants.items.EVENTS, {
    position = "right",
    icon = { width = 38, align = "center", string = settings.icons.text.calendar, color = settings.colors.evt },
    label = { width = 0, padding_left = 1, padding_right = 13, color = settings.colors.evt },
    padding_right = settings.dimens.padding.spacing,
    background = { drawing = true, border_color = settings.colors.evt },
    popup = { drawing = "on", background = { border_color = settings.colors.evt } },
})

local function get_current_event()
    local handle = io.popen("icalbuddy -n -nc -npn -b '' eventsNow")
    if not handle then return nil end
    local result = handle:read("*a")
    handle:close()

    if result and result ~= "" then
        local first_line = result:match("[^\r\n]+")
        if first_line then
            local title = first_line:match("^%s*(.-)%s*$")
            title = title:match("^(.-)%s*%%") or title
            return title:match("^%s*(.-)%s*$")
        end
    end
    return nil
end

local function get_today_events()
    local handle = io.popen("icalbuddy -nc -npn -b '' -df '' -tf '%H:%M' eventsToday")
    if not handle then return {} end
    local result = handle:read("*a")
    handle:close()

    local current_event = get_current_event()
    local event_list = {}

    local lines = {}
    for line in result:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    for i = 1, #lines, 2 do
        local title = lines[i] and lines[i]:match("^%s*(.-)%s*$")
        local time_range = lines[i + 1] and lines[i + 1]:match("^%s*(.-)%s*$") or ""
        if title then
            local start_time = time_range:match("^(%d%d:%d%d)")
            local is_current = current_event and title == current_event

            table.insert(event_list, {
                title = title,
                time = start_time or time_range,
                is_current = is_current
            })
        end
    end

    return event_list
end

local function get_upcoming_events()
    local handle = io.popen(
        "icalbuddy -nc -b '' -df '%a' -nrd -tf '%H:%M' -li 8 eventsFrom:today+1 to:today+7"
    )
    if not handle then return {} end
    local result = handle:read("*a")
    handle:close()

    local event_list = {}
    local lines = {}
    for line in result:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    for i = 1, #lines, 2 do
        local title = lines[i] and lines[i]:match("^%s*(.-)%s*$")
        local datetime = lines[i + 1] and lines[i + 1]:match("^%s*(.-)%s*$") or ""

        if title and datetime ~= "" then
            local day_abbrev, time_str = datetime:match("(%a+)%s+at%s+(%d%d:%d%d)")
            if day_abbrev and time_str then
                table.insert(event_list, {
                    title = title,
                    time = time_str,
                    date = day_abbrev:upper():sub(1, 3)
                })
            end
        end
    end

    return event_list
end

local function count_today_events()
    local handle = io.popen("icalbuddy -n -nc -npn -b '' eventsToday")
    if not handle then return 0 end
    local result = handle:read("*a")
    handle:close()
    local count = 0
    for _ in result:gmatch("[^\r\n]+") do
        count = count + 1
    end
    return count // 2
end

local function clear_popup_items()
    for _, name in ipairs(popup_items) do sbar.remove(name) end
    popup_items = {}
end

local function add_wrapped_item(name, text, color, font_style)
    sbar.add("item", name, {
        position = "popup." .. constants.items.EVENTS,
        icon = { drawing = "off" },
        label = {
            string = text,
            color = color,
            font = { size = 11, style = font_style },
            padding_left = 15,
            padding_right = 15,
            y_offset = 0,
            align = "left",
            width = "dynamic"
        },
    })
    table.insert(popup_items, name)
end

local function update_today_popup()
    clear_popup_items()
    local event_list = get_today_events()

    local header = constants.items.EVENTS .. ".popup.header.today"
    sbar.add("item", header, {
        position = "popup." .. constants.items.EVENTS,
        icon = { drawing = "off" },
        label = {
            string = string.format("TODAY'S EVENTS [%d]", #event_list),
            color = settings.colors.evt,
            font = { size = 12, style = "bold" },
            padding_left = 15,
            padding_right = 15,
            width = 220
        },
    })
    table.insert(popup_items, header)

    if #event_list == 0 then
        add_wrapped_item(constants.items.EVENTS .. ".popup.row_0", "No events scheduled", settings.colors.white, nil)
    else
        for i, event in ipairs(event_list) do
            local label_str = string.format("%s | %s", event.time, event.title)
            add_wrapped_item(constants.items.EVENTS .. ".popup.today_" .. i, label_str, settings.colors.white,
                event.is_current and "bold" or nil)
        end
    end
end

local function update_upcoming_popup()
    clear_popup_items()
    local event_list = get_upcoming_events()

    local header = constants.items.EVENTS .. ".popup.header.upcoming"
    sbar.add("item", header, {
        position = "popup." .. constants.items.EVENTS,
        icon = { drawing = "off" },
        label = {
            string = "UPCOMING EVENTS",
            color = settings.colors.evt,
            font = { size = 12, style = "bold" },
            padding_left = 15,
            padding_right = 15,
            width = 220
        },
    })
    table.insert(popup_items, header)

    if #event_list == 0 then
        add_wrapped_item(constants.items.EVENTS .. ".popup.row_0", "No upcoming events", settings.colors.white, nil)
    else
        for i, event in ipairs(event_list) do
            local label_str = string.format("%s | %s | %s", event.date, event.time, event.title)
            add_wrapped_item(constants.items.EVENTS .. ".popup.upcoming_" .. i, label_str, settings.colors.white, nil)
        end
    end
end

local function toggle_popup(mode)
    if popup_visible and popup_mode == mode then
        popup_visible = false
        sbar.animate("tanh", 15, function()
            events:set({ label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.evt, 0.0) } })
        end)
        sbar.delay(0.2, function()
            events:set({ popup = { drawing = false } })
            clear_popup_items()
        end)
        return
    end
    popup_mode = mode
    popup_visible = true
    events:set({ popup = { drawing = true } })
    sbar.delay(0.05, function()
        if mode == "today" then update_today_popup() else update_upcoming_popup() end
        sbar.animate("tanh", 15, function()
            events:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }, width = 240 } })
        end)
    end)
end

events:subscribe("mouse.entered", function()
    events:set({ label = { string = count_today_events() } })
    sbar.animate("tanh", 15, function() events:set({ label = { width = "dynamic" } }) end)
end)

events:subscribe("mouse.exited", function()
    local bgAlpha = popup_visible and 0.3 or 0.0
    sbar.animate("tanh", 15,
        function() events:set({ label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.evt, bgAlpha) } }) end)
end)

events:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then toggle_popup("today") elseif env.BUTTON == "right" then toggle_popup("upcoming") end
end)

events:subscribe("popup_escape", function()
    popup_visible = false
    sbar.animate("tanh", 15, function()
        events:set({ icon = { color = settings.colors.evt }, label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.evt, 0.0) } })
        events:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
    end)
    sbar.delay(0.2, function()
        events:set({ popup = { drawing = false } })
        clear_popup_items()
    end)
end)
