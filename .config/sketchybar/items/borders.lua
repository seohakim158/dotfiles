-- Applies a square border to every qutebrowser window (via the `borders` tool).

-- Windows that already have their border, so each one is only handled once.
local applied = {}

local watcher = sbar.add("item", "qutebrowser.borders", {
    drawing = false,
    updates = true,
})

local function updateQutebrowserBorders()
    sbar.exec(
        [[/opt/homebrew/bin/aerospace list-windows --all --format '%{window-id} %{app-name}' 2>/dev/null | awk 'tolower($0) ~ /qutebrowser/ { print $1 }']],
        function(result)
            for id in result:gmatch("%d+") do
                if not applied[id] then
                    applied[id] = true
                    sbar.exec(string.format('/opt/homebrew/bin/borders apply-to="%s" style=square width=7.0 order=below', id))
                end
            end
        end
    )
end

watcher:subscribe("space_windows_change", updateQutebrowserBorders)

updateQutebrowserBorders()
