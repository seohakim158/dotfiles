-- Wi-Fi widget: SSID on change, connection details popup, hotspot detection.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local popupWidth <const> = settings.dimens.graphics.popup.width + 50
local bracket_name = constants.items.WIFI .. ".bracket"
local popup_position = "popup." .. bracket_name

-- == Helpers ==
local function makePopupItem(labelText)
    return sbar.add("item", {
        position = popup_position,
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

-- Reads "  Key : value" lines out of `ipconfig getsummary`.
local function parseSummary(summary)
    local fields = {}
    for line in summary:gmatch("[^\r\n]+") do
        local key, value = line:match("^%s*(%S+)%s*:%s*(.-)%s*$")
        if key and not fields[key] then fields[key] = value end
    end
    return fields
end

-- == Items ==
local wifi = sbar.add("item", constants.items.WIFI, {
    position = "right",
    padding_right = settings.dimens.padding.spacing - 3,
    icon = { width = 38, align = "center" },
    label = { padding_right = 12, width = 0 },
    background = {
        drawing = true,
        border_color = settings.colors.wfi,
    },
})

local wifiBracket = sbar.add("bracket", bracket_name, { wifi.name }, {
    popup = ui.popup_style(settings.colors.wfi, true),
})

local ssid = sbar.add("item", {
    align = "center",
    position = popup_position,
    width = popupWidth,
    background = { height = 16 },
    icon = { drawing = false },
    label = {
        font = { style = settings.fonts.styles.bold, size = settings.dimens.text.label },
        max_chars = 18,
        string = "Loading…",
        color = settings.colors.wfi,
    },
})

local ip     = makePopupItem("IPv4:")
local router = makePopupItem("Router:")
local bssid  = makePopupItem("BSSID:")
local mac    = makePopupItem("MAC:")
local sec    = makePopupItem("Security:")

-- == Actions ==
local flashLabel = ui.label_flash(wifi)

local function updateWifiDisplay()
    sbar.exec("/usr/sbin/ipconfig getsummary en0 | awk -F' : ' '/ SSID/ { print $2 }'", function(output)
        local currentSSID = (output or ""):gsub("%s+$", "")

        if currentSSID == "" then
            wifi:set({
                icon = { string = settings.icons.text.wifi.disconnected, color = settings.colors.gra1 },
                label = { string = "Disconnected", color = settings.colors.gra1, padding_left = 0, width = 0 },
            })
            return
        end

        local truncatedSSID = (#currentSSID > 10) and (currentSSID:sub(1, 10) .. "…") or currentSSID
        local isHotspot = currentSSID:find("iPhone") ~= nil
        local color = isHotspot and settings.colors.gra3 or settings.colors.wfi
        local icon = isHotspot and settings.icons.text.wifi.hotspot or settings.icons.text.wifi.connected

        wifi:set({
            icon = { string = icon, color = color },
            label = { string = truncatedSSID, color = color, padding_left = 0, width = ui.startup_label_width() },
        })
        flashLabel()
    end)
end

-- One shell call fills the whole popup.
local function populatePopup()
    for _, row in ipairs({ ip, router, bssid, mac, sec }) do row:set({ label = "—" }) end

    sbar.exec(
        "ipconfig getifaddr en0; echo '@@'; ipconfig getoption en0 router; echo '@@'; " ..
        "/usr/sbin/ipconfig getsummary en0; echo '@@'; ifconfig en0 | awk '/ether/ {print $2}'",
        function(output)
            local parts = {}
            for part in (output .. "@@\n"):gmatch("(.-)@@\n") do parts[#parts + 1] = part end

            local function value(text)
                text = (text or ""):gsub("%s+$", "")
                return text ~= "" and text or "Unknown"
            end

            local summary = parseSummary(parts[3] or "")

            ip:set({ label = value(parts[1]) })
            router:set({ label = value(parts[2]) })
            ssid:set({ label = value(summary.SSID) })
            bssid:set({ label = value(summary.BSSID) })
            sec:set({ label = value(summary.Security) })
            mac:set({ label = value(parts[4]) })
        end
    )
end

-- == Events ==
ui.attach_interactions(wifi.name, settings.colors.wfi, {
    bracket_name = wifiBracket.name,
    right_popup = false,
    on_render_popup = populatePopup,
    on_right_click = function()
        sbar.exec("open 'x-apple.systempreferences:com.apple.Network-Settings.extension'")
    end,
})

local refresh = ui.debounce(1, updateWifiDisplay)
wifi:subscribe({ "wifi_change", "system_woke" }, function() refresh() end)

-- == Init ==
updateWifiDisplay()
