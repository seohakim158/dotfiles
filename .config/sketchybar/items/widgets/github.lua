-- Homebrew update watcher for a fixed list of packages; popup links to each project's GitHub page.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local popupRows = require("util.popup")

-- == Config ==
local name = constants.items.GITHUB

local packages = {
    { "aerospace", "nikitabobko/AeroSpace" },
    { "neovim", "neovim/neovim" },
    { "qutebrowser", "qutebrowser/qutebrowser" },
    { "sketchybar", "FelixKratz/SketchyBar" },
    { "tinycast", "abue-ammar/tinycast" },
    { "atoll", "Ebullioscopic/Atoll" },
    { "macshot", "sw33tLie/macshot" },
}

-- Called directly instead of through a login shell, which would load the whole zsh profile every time.
local brew_cmd = "HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1 /opt/homebrew/bin/brew outdated --verbose"
local update_freq = 1800
local wake_min_gap = 600 -- seconds between checks triggered by waking up

-- == State ==
local updates = {} -- package -> "old -> new"
local update_count = 0
local last_check = 0
local interactions

-- == Helpers ==
-- Parses one line of `brew outdated --verbose` into name, old version, new version.
local function parse_brew_line(line)
    local pkg, old_v, new_v = line:match("^([^%s]+)%s+%(?([^%s%)]+)%)?%s+<%s+([^%s]+)")

    if not pkg then
        pkg, new_v, old_v = line:match("^([^%s]+)%s+([^%s]+)%s+>%s+([^%s]+)")
    end

    if not pkg then
        pkg = line:match("^([^%s]+)")
        old_v, new_v = "?", "!"
    end

    return pkg, old_v, new_v
end

-- == Items ==
local github_item = sbar.add("item", name, {
    position = "right",
    update_freq = update_freq,
    icon = {
        width = 38,
        align = "center",
        string = settings.icons.text.github.cat,
        color = settings.colors.ghb,
    },
    label = {
        width = 0,
        padding_left = 1,
        padding_right = 13,
        color = settings.colors.ghb,
        string = "0",
    },
    padding_right = settings.dimens.padding.spacing,
    background = { drawing = true, border_color = settings.colors.ghb },
    popup = { drawing = false, background = { border_color = settings.colors.ghb } },
})

local rows = popupRows.new(name, { accent = settings.colors.ghb, padding_left = 7 })

-- == Actions ==
local function build_popup()
    rows.header(name .. ".popup.header", string.format("WATCHLIST [%d]", #packages))

    for i, package in ipairs(packages) do
        local pkg, repo = package[1], package[2]
        local version_info = updates[pkg]

        rows.row(name .. ".popup.pkg_" .. i,
            version_info and string.format("%s (%s)", pkg, version_info) or pkg,
            {
                color = version_info and settings.colors.gra3 or settings.colors.white,
                style = version_info and "bold" or nil,
                on_click = function(env)
                    if env.BUTTON == "left" then
                        sbar.exec("open 'https://github.com/" .. repo .. "'")
                        interactions.close()
                    end
                end,
            })
    end
end

local function refresh_updates()
    last_check = os.time()

    sbar.exec(brew_cmd, function(out)
        local outdated = {}
        for line in (out or ""):gmatch("[^\n]+") do
            local pkg, old_v, new_v = parse_brew_line(line)
            if pkg then
                local short = pkg:match("([^/]+)$") or pkg
                outdated[short] = new_v ~= "!" and string.format("%s -> %s", old_v, new_v) or "Update Available"
            end
        end

        update_count = 0
        for _, package in ipairs(packages) do
            local version_str = outdated[package[1]]
            updates[package[1]] = version_str
            if version_str then update_count = update_count + 1 end
        end

        github_item:set({ label = { string = tostring(update_count) } })
    end)
end

-- == Events ==
interactions = ui.attach_interactions(name, settings.colors.ghb, {
    icon_base = settings.icons.text.github.cat,
    on_clear_popup = rows.clear,

    on_hover = function()
        github_item:set({ label = { string = tostring(update_count) } })
    end,

    on_render_popup = function()
        rows.clear()
        build_popup()
    end,
})

github_item:subscribe("routine", refresh_updates)
github_item:subscribe("system_woke", function()
    if os.time() - last_check >= wake_min_gap then refresh_updates() end
end)

-- == Init ==
refresh_updates()
