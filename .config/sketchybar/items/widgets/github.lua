local constants     = require("constants")
local settings      = require("config.settings")

local packages      = {
    "aerospace",
    "neovim",
    "qutebrowser",
    "sketchybar",
    "supercmd",
    "atoll",
    "macshot"
}

local repo_map      = {
    aerospace   = "nikitabobko/AeroSpace",
    neovim      = "neovim/neovim",
    qutebrowser = "qutebrowser/qutebrowser",
    sketchybar  = "FelixKratz/SketchyBar",
    supercmd    = "SuperCmdLabs/SuperCmd",
    atoll       = "Ebullioscopic/Atoll",
    macshot     = "sw33tLie/macshot"
}

local updates       = {}
local update_count  = 0
local popup_items   = {}
local row_items     = {}
local popup_visible = false

local github_item   = sbar.add("item", constants.items.GITHUB, {
    position      = "right",
    icon          = {
        width  = 38,
        align  = "center",
        string = settings.icons.text.github.cat,
        color  = settings.colors.ghb
    },
    label         = {
        width         = 0,
        padding_left  = 1,
        padding_right = 13,
        color         = settings.colors.ghb,
        string        = "0"
    },
    padding_right = settings.dimens.padding.spacing,
    background    = { drawing = true, border_color = settings.colors.ghb },
    popup         = { drawing = "on", background = { border_color = settings.colors.ghb } },
})

local function clear_popup_items()
    for _, name in ipairs(popup_items) do
        sbar.remove(name)
    end
    popup_items = {}
    row_items   = {}
end

local function close_popup()
    popup_visible = false
    sbar.animate("tanh", 15, function()
        github_item:set({
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.ghb, 0.0) }
        })
        github_item:set({
            popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } }
        })
    end)

    sbar.delay(0.2, function()
        github_item:set({ popup = { drawing = false } })
        clear_popup_items()
    end)
end

local function add_row(i, pkg)
    local name = constants.items.GITHUB .. ".popup.pkg_" .. i
    local repo = repo_map[pkg] or ""
    local display = pkg:match("([^/]+)$") or pkg

    local version_info = updates[pkg]
    local label_string = version_info and string.format("%s (%s)", display, version_info) or display

    sbar.add("item", name, {
        position = "popup." .. constants.items.GITHUB,
        icon = { drawing = "off" },
        label = {
            string        = label_string,
            color         = version_info and settings.colors.green or settings.colors.white,
            font          = { size = 11, style = version_info and "bold" or "Regular" },
            padding_left  = 7,
            padding_right = 15,
            align         = "left",
            width         = "dynamic"
        },
        click_script = string.format([[
if [ "$BUTTON" = "left" ]; then
    open "https://github.com/%s"
    sketchybar --trigger close_github_popup
fi
]], repo)
    })

    row_items[pkg] = name
    table.insert(popup_items, name)
end

local function build_popup()
    clear_popup_items()
    local header = constants.items.GITHUB .. ".popup.header"
    sbar.add("item", header, {
        position = "popup." .. constants.items.GITHUB,
        icon     = { drawing = "off" },
        label    = {
            string        = string.format("WATCHLIST [%d]", #packages),
            color         = settings.colors.ghb,
            font          = { size = 12, style = "bold" },
            padding_left  = 7,
            padding_right = 15,
            width         = 220
        },
    })
    table.insert(popup_items, header)
    for i, pkg in ipairs(packages) do add_row(i, pkg) end
end

local function update_rows()
    for _, pkg in ipairs(packages) do
        local name = row_items[pkg]
        if name then
            local display = pkg:match("([^/]+)$") or pkg
            local version_info = updates[pkg]
            local label_string = version_info and string.format("%s (%s)", display, version_info) or display

            sbar.set(name, {
                label = {
                    string = label_string,
                    color  = version_info and settings.colors.green or settings.colors.white,
                    font   = { size = 11, style = version_info and "bold" or "Regular" }
                }
            })
        end
    end
end

local function refresh_updates()
    local brew_cmd = "/opt/homebrew/bin/brew outdated --verbose"
    local shell_cmd = string.format("zsh -l -c '%s'", brew_cmd)

    sbar.exec(shell_cmd, function(out)
        local new_updates = {}
        local new_count   = 0

        for line in (out or ""):gmatch("[^\n]+") do
            local name, old_v, new_v = line:match("^([^%s]+)%s+%(?([^%s%)]+)%)?%s+<%s+([^%s]+)")

            if not name then
                name, new_v, old_v = line:match("^([^%s]+)%s+([^%s]+)%s+>%s+([^%s]+)")
            end

            if not name then
                name = line:match("^([^%s]+)")
                old_v, new_v = "?", "!"
            end

            if name then
                local short = name:match("([^/]+)$") or name
                if new_v ~= "!" then
                    new_updates[short] = string.format("%s -> %s", old_v, new_v)
                else
                    new_updates[short] = "Update Available"
                end
            end
        end

        for _, pkg in ipairs(packages) do
            local short_pkg = pkg:match("([^/]+)$") or pkg
            local version_str = new_updates[short_pkg]

            updates[pkg] = version_str
            if version_str then new_count = new_count + 1 end
        end

        update_count = new_count
        github_item:set({ label = { string = tostring(update_count) } })

        if popup_visible then update_rows() end
    end)
end

local function toggle_popup()
    if popup_visible then
        close_popup()
        return
    end
    popup_visible = true
    github_item:set({ popup = { drawing = true } })
    build_popup()
    sbar.animate("tanh", 15, function()
        github_item:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) } } })
    end)
end

github_item:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function() github_item:set({ label = { width = "dynamic" } }) end)
end)

github_item:subscribe("mouse.exited", function()
    local bgAlpha = popup_visible and 0.3 or 0.0
    sbar.animate("tanh", 15, function()
        github_item:set({
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.ghb, bgAlpha) }
        })
    end)
end)

github_item:subscribe("mouse.clicked", toggle_popup)
github_item:subscribe("system_woke", refresh_updates)
github_item:subscribe("routine", refresh_updates)
github_item:set({ update_freq = 1800 })

sbar.subscribe(constants.items.GITHUB, "popup_escape", close_popup)
sbar.subscribe(constants.items.GITHUB, "close_github_popup", close_popup)

refresh_updates()
