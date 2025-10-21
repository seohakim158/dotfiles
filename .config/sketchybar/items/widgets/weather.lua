local constants = require("constants")
local settings = require("config.settings")

local weatherItem = sbar.add("item", constants.items.WEATHER .. ".value", {
    position = "right",
    update_freq = 900,
    icon = {
        padding_left = 12,
        string = "􀇃",
        font = { size = 14.0 },
        color = settings.colors.wtr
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
        height = 28,
        border_color = settings.colors.wtr,
    },
    padding_left = 0,
    padding_right = settings.dimens.padding.spacing,
})

local weatherBracket = sbar.add("bracket", constants.items.WEATHER .. ".bracket", { weatherItem.name }, {
    popup = {
        align = "center",
        background = {
            drawing = true,
            height = 28,
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
            border_color = settings.colors.wtr,
        },
    },
})

local iconRow = sbar.add("item", {
    position = "popup." .. weatherBracket.name,
    background = { height = 24 },
    icon = {
        drawing = "off"
    },
    label = {
        string = "􀇃   􀇃   􀇃",
        font = { size = 16.0 },
        padding_left = 15,
        padding_right = 15,
        align = "center",
        width = "dynamic"
    },
})

local tempRow = sbar.add("item", {
    position = "popup." .. weatherBracket.name,
    background = { height = 20 },
    icon = {
        drawing = "off"
    },
    label = {
        string = "??°    ??°    ??°",
        font = { size = settings.dimens.text.label },
        padding_left = 15,
        padding_right = 15,
        align = "center",
        width = "dynamic"
    },
})

local currentTemp = "??"
local currentIcon = "􀇃"
local currentCondition = "Unknown"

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
            echo "??|􀇃"
            echo "??|􀇃"
            echo "??|􀇃"
            exit 0
        fi

        for i in 0 1 2; do
            # Average temperature for the day
            TEMP=$(echo "$DATA" | jq -r ".weather[$i].avgtempC // \"??\"")
            # Representative condition (midday ~ hour[4])
            COND=$(echo "$DATA" | jq -r ".weather[$i].hourly[4].weatherDesc[0].value // \"Unknown\"")
            echo "${TEMP}|${COND}"
        done
    ]], function(output)
        -- Split lines (one per day)
        local lines = {}
        for line in output:gmatch("[^\n]+") do
            table.insert(lines, line:match("^%s*(.-)%s*$"))
        end

        -- Parse temperature and condition for each day
        local temps, icons = {}, {}
        for i = 1, 3 do
            local temp, cond = lines[i]:match("([^|]+)|([^|]+)")
            temp = temp or "??"
            cond = cond or "Unknown"
            table.insert(temps, temp)
            table.insert(icons, getWeatherIcon(cond))
        end

        -- Build two-row strings with proper spacing
        local iconString = table.concat(icons, "   ")
        local tempString = table.concat(temps, "°    ") .. "°"

        iconRow:set({ label = { string = iconString } })
        tempRow:set({ label = { string = tempString } })
    end)
end

local function updateWeather()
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
        local temp, icon, condition = output:match("([^|]*)|([^|]*)|([^|]*)")
        temp = temp or "??"
        icon = icon or "􀇃"
        condition = condition or "Unknown"

        icon = icon:match("^%s*(.-)%s*$")

        currentTemp = temp
        currentCondition = condition

        local hour = tonumber(os.date("%H"))
        icon = adjustIconForNighttime(icon, hour)
        currentIcon = icon

        weatherItem:set({
            icon = { string = icon },
            label = { string = temp .. "°C" }
        })
    end)
end

local function hide_detail()
    weatherItem:set({
        label = {
            width = 0,
        },
    })
end

local function show_detail()
    weatherItem:set({
        label = {
            width = "dynamic",
        },
    })
end

weatherItem:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, show_detail)
end)

weatherItem:subscribe("mouse.exited", function()
    local popupVisible = weatherBracket:query().popup.drawing == "on"
    local bgColor = popupVisible and settings.colors.with_alpha(settings.colors.wtr, 0.3)
        or settings.colors.with_alpha(settings.colors.wtr, 0.0)

    sbar.animate("tanh", 15, function()
        weatherItem:set({ background = { color = bgColor } })
        hide_detail()
    end)
end)

local function togglePopup()
    local popup = weatherBracket:query().popup
    local shouldDraw = popup.drawing == "off"

    if shouldDraw then
        weatherBracket:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            weatherBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }
                }
            })
        end)
        populatePopup()
    else
        sbar.animate("tanh", 15, function()
            weatherBracket:set({
                popup = {
                    background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) }
                }
            })
        end)
        sbar.delay(0.2, function()
            weatherBracket:set({ popup = { drawing = false } })
        end)
    end
end

weatherItem:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'https://wttr.in'")
    else
        togglePopup()
    end
end)

weatherItem:subscribe("popup_escape", function()
    sbar.animate("tanh", 15, function()
        weatherBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
        weatherItem:set({ background = { color = settings.colors.with_alpha(settings.colors.wtr, 0.0) } })
    end)
    sbar.delay(0.2, function()
        weatherBracket:set({ popup = { drawing = false } })
    end)
end)

weatherItem:subscribe("routine", updateWeather)
weatherItem:subscribe("forced", updateWeather)
