-- Weather widget (wttr.in): current temp + icon, three-day forecast popup, cached in /tmp.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local cache_file = "/tmp/sketchybar_weather_cache.txt"
local days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
local max_age = 600 -- seconds before the data is fetched again

local icons = {
    cloudy        = "\u{1001C3}",
    clear         = "\u{1001AE}",
    partly_cloudy = "\u{1001D5}",
    light_rain    = "\u{1001D7}",
    rain          = "\u{1001C7}",
    thunder       = "\u{1001DF}",
    snow          = "\u{1001CF}",
    fog           = "\u{1001E3}",
    clear_night   = "\u{1001BA}",
    partly_night  = "\u{1001DB}",
    rain_night    = "\u{1001DD}",
}

-- First match wins, so the more specific conditions come first.
local condition_icons = {
    { "thunder", icons.thunder },
    { "storm", icons.thunder },
    { "snow", icons.snow },
    { "sleet", icons.snow },
    { "blizzard", icons.snow },
    { "light rain", icons.light_rain },
    { "patchy rain", icons.light_rain },
    { "rain", icons.rain },
    { "drizzle", icons.rain },
    { "mist", icons.fog },
    { "fog", icons.fog },
    { "partly cloudy", icons.partly_cloudy },
    { "cloudy", icons.cloudy },
    { "overcast", icons.cloudy },
    { "clear", icons.clear },
    { "sunny", icons.clear },
}

local night_icons = {
    [icons.clear] = icons.clear_night,
    [icons.partly_cloudy] = icons.partly_night,
    [icons.light_rain] = icons.rain_night,
}

-- == State ==
local last_fetch = 0
local popupRows = {}

-- == Helpers ==
local function getWeatherIcon(condition)
    local cond = condition:lower()
    for _, rule in ipairs(condition_icons) do
        if cond:find(rule[1], 1, true) then return rule[2] end
    end
    return icons.cloudy
end

local function isNight()
    local hour = tonumber(os.date("%H"))
    return hour >= 18 or hour < 6
end

local function dayNameFor(offset)
    return days[((tonumber(os.date("%w")) + offset) % 7) + 1]
end

local function placeholderRow(i)
    return string.format("%s  |  ??  |  ?°C", dayNameFor(i))
end

-- == Items ==
local weatherItem = sbar.add("item", constants.items.WEATHER .. ".value", {
    position = "right",
    update_freq = 900,
    icon = {
        width = 38,
        align = "center",
        string = icons.cloudy,
        font = { size = 14.0 },
        color = settings.colors.wtr,
    },
    label = {
        font = { size = 12.0 },
        string = "??°C",
        width = 0,
        padding_left = 0,
        padding_right = 12,
        color = settings.colors.wtr,
    },
    background = {
        drawing = true,
        border_color = settings.colors.wtr,
    },
    padding_left = 0,
    padding_right = settings.dimens.padding.spacing,
})

local weatherBracket = sbar.add("bracket", constants.items.WEATHER .. ".bracket", { weatherItem.name }, {
    popup = ui.popup_style(settings.colors.wtr, true),
})

for i = 1, 3 do
    popupRows[i] = sbar.add("item", {
        position = "popup." .. weatherBracket.name,
        background = { height = 22 },
        icon = { drawing = false },
        label = {
            string = placeholderRow(i),
            font = { size = settings.dimens.text.label },
            padding_left = 10,
            padding_right = 10,
            align = "center",
            width = "dynamic",
        },
    })
end

-- == Actions ==
-- lines: current "temp|condition", then one "temp|condition" per forecast day.
local function render(lines)
    local temp, cond = (lines[1] or ""):match("([^|]+)|([^|]+)")
    if not temp then return false end

    local icon = getWeatherIcon(cond)
    if isNight() then icon = night_icons[icon] or icon end

    weatherItem:set({ icon = { string = icon }, label = { string = temp .. "°C" } })

    for i = 1, 3 do
        local dayTemp, dayCond = (lines[i + 1] or ""):match("([^|]+)|([^|]+)")
        popupRows[i]:set({
            label = {
                string = string.format("%s  |  %s  |  %s°C", dayNameFor(i), getWeatherIcon(dayCond or "Unknown"), dayTemp or "??"),
            },
        })
    end
    return true
end

-- Cache format: first line = unix time of the fetch, then the lines render() understands.
local function loadCache()
    local file = io.open(cache_file, "r")
    if not file then return false end

    local lines = {}
    for line in file:lines() do lines[#lines + 1] = line end
    file:close()

    local fetched_at = tonumber(lines[1])
    if fetched_at then
        last_fetch = fetched_at
        table.remove(lines, 1)
    end

    return #lines >= 4 and render(lines)
end

local function saveCache(lines)
    local file = io.open(cache_file, "w")
    if not file then return end
    file:write(os.time() .. "\n" .. table.concat(lines, "\n") .. "\n")
    file:close()
end

local function fetchWeather()
    last_fetch = os.time()

    -- One curl and one jq for everything.
    sbar.exec([[
        curl -s --max-time 6 'https://wttr.in/?format=j1&lang=en' | jq -r '
            (.current_condition[0] | "\(.temp_C // "??")|\(.weatherDesc[0].value // "Unknown")"),
            (.weather[0:3][] | "\(.avgtempC // "??")|\(.hourly[4].weatherDesc[0].value // "Unknown")")
        '
    ]], function(output, exit_code)
        local lines = {}
        for line in (output or ""):gmatch("[^\r\n]+") do lines[#lines + 1] = line end

        if exit_code ~= 0 or #lines < 4 or not render(lines) then
            last_fetch = 0 -- try again next time
            if not loadCache() then
                weatherItem:set({ label = { string = "??°C" } })
            end
            return
        end

        saveCache(lines)
    end)
end

local function fetchIfStale()
    if os.time() - last_fetch >= max_age then fetchWeather() end
end

local function renderForecastPopup(mode)
    if mode ~= "left" then return end
    fetchIfStale()
end

-- == Events ==
ui.attach_interactions(weatherItem.name, settings.colors.wtr, {
    bracket_name = weatherBracket.name,
    right_popup = false,
    on_render_popup = renderForecastPopup,
    on_right_click = function()
        sbar.exec("open 'https://wttr.in'")
    end,
})

weatherItem:subscribe("routine", fetchWeather)

-- == Init ==
loadCache()
fetchIfStale()
