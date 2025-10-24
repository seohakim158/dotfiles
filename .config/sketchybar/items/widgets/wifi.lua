local constants = require("constants")
local settings = require("config.settings")

local popupWidth <const> = settings.dimens.graphics.popup.width + 50
local currentWifiColor = settings.colors.white

local wifi = sbar.add("item", constants.items.WIFI, {
    position = "right",
    padding_right = settings.dimens.padding.spacing,
    icon = { width = 38, align = "center" },
    label = { padding_right = 12 },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.wfi,
    },
})

local wifiBracket = sbar.add("bracket", constants.items.WIFI .. ".bracket", { wifi.name }, {
    popup = {
        align = "center",
        background = {
            drawing = true,
            height = 28,
            border_color = settings.colors.wfi,
            color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0),
        },
    },
})

local ssid = sbar.add("item", {
    align = "center",
    position = "popup." .. wifiBracket.name,
    width = popupWidth,
    height = 16,
    icon = { drawing = "off" },
    label = {
        font = { style = settings.fonts.styles.bold, size = settings.dimens.text.label },
        max_chars = 18,
        string = "Loading…",
    },
})

local function makePopupItem(labelText)
    return sbar.add("item", {
        position = "popup." .. wifiBracket.name,
        background = { height = 16 },
        icon = {
            align = "left",
            string = labelText,
            width = popupWidth / 2,
            font = { size = settings.dimens.text.label },
        },
        label = { align = "right", string = "—", width = popupWidth / 2 },
    })
end

local ip     = makePopupItem("IPv4:")
local router = makePopupItem("Router:")
local bssid  = makePopupItem("BSSID:")
local mac    = makePopupItem("MAC:")
local sec    = makePopupItem("Security:")

local function animateLabel(wifiItem, width)
    sbar.animate("tanh", 15, function()
        wifiItem:set({ label = { width = width } })
    end)
end

local function updateWifiDisplay(isStartup)
    currentWifiColor = settings.colors.magenta
    wifi:set({
        icon = { string = settings.icons.text.wifi.disconnected, color = currentWifiColor },
        label = { string = "Disconnected", color = currentWifiColor, padding_left = 0 },
    })
    animateLabel(wifi, 0)

    sbar.exec("/usr/sbin/ipconfig getsummary en0 | awk -F' : ' '/ SSID/ { print $2 }'", function(currentSSID)
        currentSSID = currentSSID:gsub("%s+$", "")
        if currentSSID ~= "" then
            local truncatedSSID = (#currentSSID > 10) and (currentSSID:sub(1, 10) .. "…") or currentSSID
            local isHotspot = currentSSID:find("iPhone") ~= nil
            currentWifiColor = isHotspot and settings.colors.green or settings.colors.wfi
            local icon = isHotspot and settings.icons.text.wifi.hotspot or settings.icons.text.wifi.connected

            wifi:set({
                icon = { string = icon, color = currentWifiColor },
                label = { string = truncatedSSID, color = currentWifiColor, padding_left = 0 },
            })

            if not isStartup then
                animateLabel(wifi, "dynamic")
                sbar.delay(1, function() animateLabel(wifi, 0) end)
            end
        end
    end)
end

local function populatePopup()
    ip:set({ label = "—" })
    router:set({ label = "—" })
    bssid:set({ label = "—" })
    mac:set({ label = "—" })
    sec:set({ label = "—" })

    sbar.exec("ipconfig getifaddr en0", function(v) ip:set({ label = v ~= "" and v or "Unknown" }) end)
    sbar.exec("ipconfig getoption en0 router", function(v) router:set({ label = v ~= "" and v or "Unknown" }) end)
    sbar.exec("/usr/sbin/ipconfig getsummary en0 | awk -F' : ' '/ SSID/ { print $2 }'", function(v)
        ssid:set({ label = v ~= "" and v or "Unknown" })
    end)
    sbar.exec("/usr/sbin/ipconfig getsummary en0 | awk -F' : ' '/ BSSID/ { print $2 }'", function(v)
        bssid:set({ label = v ~= "" and v or "Unknown" })
    end)
    sbar.exec("/usr/sbin/ipconfig getsummary en0 | awk -F' : ' '/ Security/ { print $2 }'", function(v)
        sec:set({ label = v ~= "" and v or "Unknown" })
    end)
    sbar.exec("ifconfig en0 | awk '/ether/ {print $2}'", function(v)
        mac:set({ label = v ~= "" and v or "Unknown" })
    end)
end

wifi:subscribe({ "wifi_change", "system_woke" }, function()
    sbar.delay(1, function() updateWifiDisplay(false) end)
end)

updateWifiDisplay(true)

wifi:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function()
        wifi:set({ label = { width = "dynamic" } })
    end)
end)

wifi:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, function()
        wifi:set({ label = { width = 0 } })
    end)
end)

local function toggleDetails()
    local popup = wifiBracket:query().popup
    local shouldDraw = popup.drawing == "off"

    if shouldDraw then
        wifiBracket:set({ popup = { drawing = true } })
        sbar.animate("tanh", 15, function()
            wifiBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) } } })
        end)
        populatePopup()
    else
        sbar.animate("tanh", 15, function()
            wifiBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
        end)
        sbar.delay(0.2, function()
            wifiBracket:set({ popup = { drawing = false } })
        end)
    end
end

wifi:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        sbar.exec("open 'x-apple.systempreferences:com.apple.Network-Settings.extension'")
        return
    end

    local shouldDraw = wifiBracket:query().popup.drawing == "off"
    local bgColor = shouldDraw
        and settings.colors.with_alpha(settings.colors.wfi, 0.3)
        or settings.colors.with_alpha(settings.colors.wfi, 0.0)

    sbar.animate("tanh", 15, function()
        wifi:set({ background = { color = bgColor } })
    end)

    toggleDetails()
end)

wifi:subscribe("popup_escape", function()
    sbar.animate("tanh", 15, function()
        wifi:set({
            icon = { color = currentWifiColor },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 0.0) },
        })
        wifiBracket:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
    end)
    sbar.delay(0.2, function()
        wifiBracket:set({ popup = { drawing = false } })
    end)
end)
