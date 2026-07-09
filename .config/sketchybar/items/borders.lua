local function updateQutebrowserBorders()
    sbar.exec(
        [[
        /opt/homebrew/bin/aerospace list-windows --all --json | \
        jq -r '.[] | select(.["app-name"] != null and (.["app-name"] | test("qutebrowser"; "i"))) | .["window-id"]'
        ]],
        function(result)
            for id in result:gmatch("%S+") do
                sbar.exec(
                    string.format(
                        '/opt/homebrew/bin/borders apply-to="%s" style=square width=7.0 order=below',
                        id
                    )
                )
            end
        end
    )
end

local qutebrowserBorders = sbar.add("item", "qutebrowser.borders", {
    drawing = false,
    updates = true,
})

qutebrowserBorders:subscribe("space_windows_change", updateQutebrowserBorders)

updateQutebrowserBorders()
