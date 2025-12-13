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

local todayIndex = tonumber(os.date("%w")) -- 0=Sunday, 6=Saturday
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

local function populatePopup()
    sbar.exec([[
        DATA=$(curl -s --max-time 10 'https://wttr.in/?format=j1&lang=en' 2>/dev/null)
        if [ -z "$DATA" ] || [ "$DATA" = "null" ]; then
            echo "??|Unknown"
            echo "??|Unknown"
            echo "??|Unknown"
            exit 0
        fi

        for i in 0 1 2; do
            TEMP=$(echo "$DATA" | jq -r ".weather[$i].avgtempC // \"??\"")
            COND=$(echo "$DATA" | jq -r ".weather[$i].hourly[4].weatherDesc[0].value // \"Unknown\"")
            echo "${TEMP}|${COND}"
        done
    ]], function(output)
        local lines = {}
        for line in output:gmatch("[^\n]+") do
            table.insert(lines, line:match("^%s*(.-)%s*$"))
        end

        local hour = tonumber(os.date("%H"))
        local todayIndex = tonumber(os.date("%w")) -- 0=Sunday, 6=Saturday
        local days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }

        for i = 1, 3 do
            local temp, cond = lines[i]:match("([^|]+)|([^|]+)")
            temp = temp or "??"
            cond = cond or "Unknown"

            local icon = adjustIconForNighttime(getWeatherIcon(cond), hour)
            local dayName = days[((todayIndex + i) % 7) + 1] or "???"
            local labelStr = string.format("%s  |  %s  |  %s°C", dayName, icon, temp)

            popupRows[i]:set({ label = { string = labelStr } })
        end
    end)
end

local function updateWeather()
    sbar.delay(0.15, function()
        sbar.exec([[
            DATA=$(curl -s --max-time 10 'https://wttr.in/?format=j1&lang=en' 2>/dev/null)
            if [ -z "$DATA" ] || [ "$DATA" = "null" ]; then
                echo "??|􀇃|Unknown"
                exit 0
            fi

            TEMP=$(echo "$DATA" | jq -r '.current_condition[0].temp_C // "??"')
            COND=$(echo "$DATA" | jq -r '.current_condition[0].weatherDesc[0].value // "Unknown"')

            ICON="􀇃"
            case "$COND" in
                *"Clear"*|*"Sunny"*) ICON="􀆮";;
                *"Partly cloudy"*) ICON="􀇕";;
                *"Cloudy"*|*"Overcast"*) ICON="􀇃";;
                *"Light rain"*|*"Patchy rain"*) ICON="􀇗";;
                *"Moderate rain"*|*"Heavy rain"*|*"Rain"*|*"Drizzle"*) ICON="􀇇";;
                *"Thunder"*|*"Storm"*) ICON="􀇟";;
                *"Snow"*) ICON="􀇏";;
                *"Mist"*|*"Fog"*) ICON="􀇣";;
            esac

            echo "${TEMP}|${ICON}|${COND}"
        ]], function(output)
            local temp, icon = output:match("([^|]*)|([^|]*)")
            temp = temp or "??"
            icon = icon or "􀇃"
            icon = icon:match("^%s*(.-)%s*$")

            local hour = tonumber(os.date("%H"))
            icon = adjustIconForNighttime(icon, hour)

            weatherItem:set({
                icon = { string = icon },
                label = { string = temp .. "°C" }
            })
        end)
    end)
end

animations.attach_interactions(weatherItem.name, settings.colors.wtr, {
    bracket_name = weatherBracket.name,
    on_left_click = function()
        local todayIndex = tonumber(os.date("%w"))
        local days = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }

        for i = 1, 3 do
            local dayName = days[((todayIndex + i) % 7) + 1] or "???"
            popupRows[i]:set({
                label = { string = string.format("%s  |  ??  |  ?°C", dayName) }
            })
        end

        populatePopup()
    end,
    on_right_click = function()
        sbar.exec("open 'https://wttr.in'")
    end,
})

weatherItem:subscribe("routine", updateWeather)
weatherItem:subscribe("forced", updateWeather)
