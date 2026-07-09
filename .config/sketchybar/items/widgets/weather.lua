local constants = require("constants")
local settings = require("config.settings")
local animations = require("config.animations")

local weatherItem = sbar.add("item", constants.items.WEATHER .. ".value", {
    position = "right",
    update_freq = 900,
    icon = {
        width = 38,
        align = "center",
        string = "􀇃",
        font = { size = 14.0 },
        color = settings.colors.wtr,
    },
    label = {
        font = { size = 12.0 },
        string = "??°C",
        width = 0,
        padding_left = 0,
        padding_right = 12,
        color = settings.colors.wtr
    },
    background = {
        drawing = true,
        border_color = settings.colors.wtr
    },
    padding_left = 0,
    padding_right = settings.dimens.padding.spacing,
})

local weatherBracket = sbar.add("bracket", constants.items.WEATHER .. ".bracket", { weatherItem.name }, {
    popup = {
        align = "center",
        background = {
            drawing = true,
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.wtr,
        },
    },
})

local todayIndex = tonumber(os.date("%w"))
local days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }

local popupRows = {}
for i = 1, 3 do
    local dayName = days[((todayIndex + i) % 7) + 1] or "???"
    local placeholder = string.format("%s  |  ??  |  ?°C", dayName)

    popupRows[i] = sbar.add("item", {
        position = "popup." .. weatherBracket.name,
        background = { height = 22 },
        icon = { drawing = "off" },
        label = {
            string = placeholder,
            font = { size = settings.dimens.text.label },
            padding_left = 10,
            padding_right = 10,
            align = "center",
            width = "dynamic"
        },
    })
end

local function getWeatherIcon(condition)
    local icon = "􀇃"
    local cond = condition:lower()

    if cond:match("clear") or cond:match("sunny") then
        icon = "􀆮"
    elseif cond:match("partly cloudy") then
        icon = "􀇕"
    elseif cond:match("cloudy") or cond:match("overcast") then
        icon = "􀇃"
    elseif cond:match("light rain") or cond:match("patchy rain") then
        icon = "􀇗"
    elseif cond:match("moderate rain") or cond:match("heavy rain") or cond:match("rain") or cond:match("drizzle") then
        icon = "􀇇"
    elseif cond:match("thunder") or cond:match("storm") then
        icon = "􀇟"
    elseif cond:match("snow") then
        icon = "􀇏"
    elseif cond:match("mist") or cond:match("fog") then
        icon = "􀇣"
    end

    return icon
end

local function adjustIconForNighttime(icon, hour)
    if hour >= 18 or hour < 6 then
        if icon == "􀆮" then
            return "􀆺"
        elseif icon == "􀇕" then
            return "􀇛"
        elseif icon == "􀇗" then
            return "􀇝"
        end
    end
    return icon
end

local function fetchWeather()
    sbar.exec([[
        DATA=$(curl -s --max-time 10 'https://wttr.in/?format=j1&lang=en' 2>/dev/null)
        if [ -z "$DATA" ] || [ "$DATA" = "null" ]; then
            echo "??|􀇃|Unknown"
            for i in 1 2 3; do echo "??|Unknown"; done
            exit 0
        fi

        TEMP=$(echo "$DATA" | jq -r '.current_condition[0].temp_C // "??"')
        COND=$(echo "$DATA" | jq -r '.current_condition[0].weatherDesc[0].value // "Unknown"')
        echo "${TEMP}|${COND}"

        for i in 0 1 2; do
            DAYTEMP=$(echo "$DATA" | jq -r ".weather[$i].avgtempC // \"??\"")
            DAYCOND=$(echo "$DATA" | jq -r ".weather[$i].hourly[4].weatherDesc[0].value // \"Unknown\"")
            echo "${DAYTEMP}|${DAYCOND}"
        done
    ]], function(output)
        local lines = {}
        for line in output:gmatch("[^\n]+") do
            table.insert(lines, line:match("^%s*(.-)%s*$"))
        end

        local hour = tonumber(os.date("%H"))
        local currentDayIndex = tonumber(os.date("%w"))

        local temp, cond = lines[1]:match("([^|]+)|([^|]+)")
        temp = temp or "??"
        cond = cond or "Unknown"
        local icon = adjustIconForNighttime(getWeatherIcon(cond), hour)
        weatherItem:set({
            icon = { string = icon },
            label = { string = temp .. "°C" }
        })

        for i = 1, 3 do
            local dayTemp, dayCond = (lines[i + 1] or ""):match("([^|]+)|([^|]+)")
            dayTemp = dayTemp or "??"
            dayCond = dayCond or "Unknown"
            local dayIcon = adjustIconForNighttime(getWeatherIcon(dayCond), hour)
            local dayName = days[((currentDayIndex + i) % 7) + 1] or "???"
            popupRows[i]:set({ label = { string = string.format("%s  |  %s  |  %s°C", dayName, dayIcon, dayTemp) } })
        end
    end)
end

local function updateWeather()
    sbar.delay(0.15, fetchWeather)
end

animations.attach_interactions(weatherItem.name, settings.colors.wtr, {
    bracket_name = weatherBracket.name,
    on_left_click = function()
        local currentDayIndex = tonumber(os.date("%w"))
        local days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
        for i = 1, 3 do
            local dayName = days[((currentDayIndex + i) % 7) + 1] or "???"
            popupRows[i]:set({ label = { string = string.format("%s  |  ??  |  ?°C", dayName) } })
        end
        fetchWeather()
    end,
    on_right_click = function()
        sbar.exec("open 'https://wttr.in'")
    end,
})

weatherItem:subscribe("routine", updateWeather)
weatherItem:subscribe("forced", updateWeather)
