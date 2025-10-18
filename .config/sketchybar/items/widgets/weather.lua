local constants = require("constants")
local settings = require("config.settings")

local weatherItem = sbar.add("item", constants.items.WEATHER .. ".value", {
    position = "right",
    icon = { width = 38, align = "center", string = "􀇃", font = { size = 14.0 }, color = settings.colors.wtr },
    label = { string = "??°C", width = 0, color = settings.colors.wtr, padding_left = 0 },
    padding_right = settings.dimens.padding.spacing,
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.wtr,
    },
    update_freq = 900,
})

local function updateWeather()
    sbar.exec([[
        DATA=$(curl -s --max-time 10 'https://wttr.in/?format=j1&lang=en' 2>/dev/null)
        if [ -z "$DATA" ] || [ "$DATA" = "null" ]; then
            echo "??|􀇃"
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

        echo "${TEMP}|${ICON}"
    ]], function(output)
        local temp, icon = output:match("([^|]*)|([^|]*)")
        temp = temp or "??"
        icon = icon or "􀇃"

        icon = icon:match("^%s*(.-)%s*$")

        local hour = tonumber(os.date("%H"))
        if hour >= 18 or hour < 6 then
            if icon == "􀆮" then
                icon = "􀆺"
            elseif icon == "􀇕" then
                icon = "􀇛"
            elseif icon == "􀇗" then
                icon = "􀇝"
            end
        end

        weatherItem:set({
            icon = { string = icon },
            label = { string = temp .. "°C" }
        })
    end)
end

weatherItem:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function()
        weatherItem:set({
            -- icon = { color = settings.colors.black },
            label = {
                -- color = settings.colors.black,
                width = "dynamic",
            },
            -- background = {
            --     color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0)
            -- },
        })
    end)
end)

weatherItem:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, function()
        weatherItem:set({
            -- icon = { color = settings.colors.wtr },
            label = {
                -- color = settings.colors.wtr,
                width = 0,
            },
            -- background = {
            --     color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0)
            -- },
        })
    end)
end)

weatherItem:subscribe("routine", updateWeather)
weatherItem:subscribe("forced", updateWeather)
