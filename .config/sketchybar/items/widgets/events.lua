-- Calendar events widget (via icalbuddy): left-click shows today's events, other clicks show upcoming.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local popupRows = require("util.popup")

-- == Config ==
local name = constants.items.EVENTS
local count_ttl = constants.refresh.events_ttl

-- == State ==
local interactions
local count_cache = { value = nil, at = 0 }

-- == Helpers ==
local function trim(s)
    return s and s:match("^%s*(.-)%s*$")
end

-- icalbuddy prints two lines per event: the title, then the time. Returns { { title, detail }, ... }.
local function parsePairs(output)
    local lines = {}
    for line in output:gmatch("[^\r\n]+") do lines[#lines + 1] = line end

    local result = {}
    for i = 1, #lines, 2 do
        result[#result + 1] = { title = trim(lines[i]), detail = trim(lines[i + 1]) or "" }
    end
    return result
end

-- == Items ==
ui.container_gap("widgets.events.gap")

local events = sbar.add("item", name, {
    position = "right",
    update_freq = constants.refresh.events,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        width = "dynamic",
        padding_left = 0,
        padding_right = 0,
        color = settings.colors.white,
    },
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
    background = { drawing = false },
})

sbar.add("bracket", name .. ".bracket", { events.name }, {
    background = ui.container_style(),
})

-- The popup opens from the header and is left aligned with it.
local eventsHeader = ui.header("widgets.events.header", settings.icons.text.headers.events, "right", {
    popup = ui.popup_style(true),
})

local rows = popupRows.new(eventsHeader.name, { accent = settings.colors.white })

-- == Actions ==
local function renderToday(output)
    local today, current = output:match("^(.-)@@\n(.*)$")
    today = today or output

    -- The running event is the first line `eventsNow` prints (its title may carry a trailing " %" note).
    local current_title = current and current:match("[^\r\n]+")
    current_title = current_title and trim(current_title:match("^(.-)%s*%%") or current_title)

    local list = {}
    for _, event in ipairs(parsePairs(today)) do
        list[#list + 1] = {
            title = event.title,
            time = event.detail:match("^(%d%d:%d%d)") or event.detail,
            is_current = current_title ~= nil and event.title == current_title,
        }
    end

    rows.header(name .. ".popup.header.today", string.format("TODAY'S EVENTS [%d]", #list))

    if #list == 0 then
        rows.row(name .. ".popup.row_0", "No events scheduled")
        return
    end

    for i, event in ipairs(list) do
        rows.row(name .. ".popup.today_" .. i, string.format("%s | %s", event.time, event.title),
            { style = event.is_current and "bold" or nil })
    end
end

local function renderUpcoming(output)
    local list = {}
    for _, event in ipairs(parsePairs(output)) do
        local day, time = event.detail:match("(%a+)%s+at%s+(%d%d:%d%d)")
        if event.title and day and time then
            list[#list + 1] = { title = event.title, time = time, date = day:upper():sub(1, 3) }
        end
    end

    rows.header(name .. ".popup.header.upcoming", "UPCOMING EVENTS")

    if #list == 0 then
        rows.row(name .. ".popup.row_0", "No upcoming events")
        return
    end

    for i, event in ipairs(list) do
        rows.row(name .. ".popup.upcoming_" .. i, string.format("%s | %s | %s", event.date, event.time, event.title))
    end
end

local function showCount()
    events:set({ label = { string = tostring(count_cache.value), width = "dynamic" } })
end

local function refreshCount()
    if count_cache.value then showCount() end
    if os.time() - count_cache.at < count_ttl then return end
    count_cache.at = os.time()

    sbar.exec("icalbuddy -n -nc -npn -b '' eventsToday", function(output)
        local count = 0
        for _ in (output or ""):gmatch("[^\r\n]+") do count = count + 1 end
        count_cache.value = count // 2
        showCount()
    end)
end

local function renderPopup(mode)
    rows.clear()

    local command, render
    if mode == "left" then
        command = "icalbuddy -nc -npn -b '' -df '' -tf '%H:%M' eventsToday; echo '@@'; icalbuddy -n -nc -npn -b '' eventsNow"
        render = renderToday
    else
        command = "icalbuddy -nc -b '' -df '%a' -nrd -tf '%H:%M' -li 8 eventsFrom:today+1 to:today+7"
        render = renderUpcoming
    end

    sbar.exec(command, function(output)
        -- The popup may have been closed (or switched) while icalbuddy was running.
        if interactions.mode() ~= mode then return end
        rows.clear()
        render(output or "")
    end)
end

-- == Events ==
interactions = ui.attach_interactions(name, {
    bracket_name = eventsHeader.name,
    click_item = eventsHeader.name,
    on_render_popup = renderPopup,
    on_clear_popup = rows.clear,
})

events:subscribe("routine", refreshCount)

-- == Init ==
refreshCount()
