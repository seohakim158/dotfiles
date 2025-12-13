local constants = require("constants")
local settings = require("config.settings")

local kakaotalkItem = sbar.add("item", constants.items.KAKAOTALK .. ".value", {
    position = "right",
    icon = {
        align = "center",
        string = ":kakaotalk:",
        font = { family = "sketchybar-app-font", size = 15.0 },
        width = 38,
        color = settings.colors.ktk,
    },
    label = {
        drawing = false,
        font = { style = "Bold", size = 10.0 },
        y_offset = 3,
        color = settings.colors.ktk,
        padding_left = -7,
    },
    background = {
        drawing = false,
        border_color = settings.colors.ktk,
    },
    padding_left = 0,
    padding_right = 7,
})

local function trim(s)
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

local function getBadgeCount(callback)
    sbar.exec([[
        APP="KakaoTalk"
        if ! pgrep -x "$APP" >/dev/null; then
            echo "NOT_RUNNING"
            exit 0
        fi

        LABEL=$(lsappinfo -all list | grep -A 1 "\"$APP\"" | grep "StatusLabel" | sed 's/.*"label"=//; s/"//g; s/ }.*//')
        if [ -z "$LABEL" ] || [ "$LABEL" = "0" ] || [ "$LABEL" = "kCFNULL" ]; then
            echo "NO_BADGE"
        else
            echo "$LABEL"
        fi
    ]], function(output)
        callback(trim(output))
    end)
end

local function updateKakaoTalk()
    sbar.exec("aerospace list-apps --format %{app-name}", function(output)
        local running = false
        for app in output:gmatch("[^\n]+") do
            if app == "KakaoTalk" then
                running = true
                break
            end
        end

        if not running then
            kakaotalkItem:set({
                icon = { drawing = false },
                label = { drawing = false, width = 0 },
                background = { drawing = false },
            })
            return
        end

        kakaotalkItem:set({
            icon = { drawing = true },
            background = { drawing = true },
        })

        getBadgeCount(function(status)
            if status == "NOT_RUNNING" or status == "NO_BADGE" then
                sbar.animate("tanh", 15, function()
                    kakaotalkItem:set({ label = { width = 0 } })
                end)
                kakaotalkItem:set({ label = { drawing = false } })
            else
                kakaotalkItem:set({
                    label = {
                        drawing = true,
                        string = status,
                        width = 0,
                    },
                })
                sbar.animate("tanh", 15, function()
                    kakaotalkItem:set({ label = { width = "dynamic" } })
                end)
            end
        end)
    end)
end

kakaotalkItem:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then
        sbar.exec('aerospace focus --app "KakaoTalk" || open -a "KakaoTalk"')
    end
end)

kakaotalkItem:subscribe("front_app_switched", updateKakaoTalk)
kakaotalkItem:subscribe("routine", updateKakaoTalk)

updateKakaoTalk()
