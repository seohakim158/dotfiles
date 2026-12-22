-- Wi-Fi widget: SSID on change, connection details popup, hotspot detection.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")

-- == Config ==
local popupWidth <const> = settings.dimens.graphics.popup.width
local bracket_name = constants.items.WIFI .. ".bracket"
local popup_position -- "popup.<header name>", set once the header exists

-- == Helpers ==
local function makePopupItem(labelText)
    local popup = settings.dimens.graphics.popup
    return sbar.add("item", {
        position = popup_position,
        icon = {
            align = "left",
            string = labelText,
            width = popup.row_icon_width,
            font = { size = settings.dimens.text.label },
            padding_left = 0,
            padding_right = 0,
        },
        label = {
            align = "left",
            string = "—",
            width = popup.width - 2 * popup.row_padding - popup.row_icon_width,
            padding_left = 0,
            padding_right = 0,
        },
        padding_left = popup.row_padding,
        padding_right = popup.row_padding,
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
ui.container_gap("widgets.wifi.gap")

local wifi = sbar.add("item", constants.items.WIFI, {
    position = "right",
    padding_left = settings.dimens.container.padding,
    padding_right = settings.dimens.container.padding,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = { padding_left = 0, padding_right = 0, width = "dynamic" },
    background = { drawing = false },
})

sbar.add("bracket", bracket_name, { wifi.name }, {
    background = ui.container_style(),
})

-- The popup opens from the header and is left aligned with it.
local wifiHeader = ui.header("widgets.wifi.header", settings.icons.text.headers.wifi, "right", {
    popup = ui.popup_style(true),
})
popup_position = "popup." .. wifiHeader.name

local ssid = sbar.add("item", {
    align = "left",
    position = popup_position,
    width = popupWidth - 2 * settings.dimens.graphics.popup.row_padding,
    padding_left = settings.dimens.graphics.popup.row_padding,
    padding_right = settings.dimens.graphics.popup.row_padding,
    icon = { drawing = false, padding_left = 0, padding_right = 0 },
    label = {
        font = { style = settings.fonts.styles.bold, size = settings.dimens.text.label },
        string = "Loading…",
        color = settings.colors.white,
        padding_left = 0,
        padding_right = 0,
    },
})

local ip     = makePopupItem("IPv4:")
local router = makePopupItem("Router:")
local bssid  = makePopupItem("BSSID:")
local mac    = makePopupItem("MAC:")
local sec    = makePopupItem("Security:")

-- == Actions ==
local function updateWifiDisplay()
    sbar.exec("/usr/sbin/ipconfig getsummary " .. constants.network_interface ..
        " | awk -F' : ' '/ SSID/ { print $2 }'", function(output)
        local currentSSID = (output or ""):gsub("%s+$", "")

        if currentSSID == "" then
            wifi:set({
                label = { string = "Disconnected", color = settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim), padding_left = 0, width = "dynamic" },
            })
            return
        end

        wifi:set({
            label = { string = currentSSID, color = settings.colors.white, padding_left = 0, width = "dynamic" },
        })
    end)
end

-- One shell call fills the whole popup.
local function populatePopup()
    for _, row in ipairs({ ip, router, bssid, mac, sec }) do row:set({ label = "—" }) end

    sbar.exec(
        "ipconfig getifaddr " .. constants.network_interface ..
        "; echo '@@'; ipconfig getoption " .. constants.network_interface ..
        " router; echo '@@'; /usr/sbin/ipconfig getsummary " .. constants.network_interface ..
        "; echo '@@'; ifconfig " .. constants.network_interface .. " | awk '/ether/ {print $2}'",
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
ui.attach_interactions(wifi.name, {
    bracket_name = wifiHeader.name,
    click_item = wifiHeader.name,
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
