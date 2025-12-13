local settings = require("config.settings")

local animations = {}

function animations.attach_interactions(item_name, color, opts)
    local bracket_name = opts and opts.bracket_name
    local target_name = bracket_name or item_name

    local base_alpha = 0.0
    local active_alpha = 0.3
    local bg_base = settings.colors.with_alpha(color, base_alpha)
    local bg_active = settings.colors.with_alpha(color, active_alpha)

    sbar.subscribe(item_name, "mouse.entered", function()
        sbar.animate("tanh", 15, function()
            sbar.set(item_name, { label = { width = "dynamic" } })
        end)
    end)

    sbar.subscribe(item_name, "mouse.exited", function()
        sbar.animate("tanh", 15, function()
            sbar.set(item_name, { label = { width = 0 } })
        end)
    end)

    sbar.subscribe(item_name, "mouse.clicked", function(env)
        if env.BUTTON == "left" then
            local popup_info = sbar.query(target_name).popup or {}
            local showing = popup_info.drawing == "on" or popup_info.drawing == true

            if not showing then
                sbar.set(target_name, { popup = { drawing = true } })
                sbar.animate("tanh", 15, function()
                    sbar.set(target_name, {
                        popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) } },
                    })
                end)
                sbar.set(item_name, { background = { color = bg_active } })
                if opts and opts.on_left_click then opts.on_left_click() end
            else
                sbar.animate("tanh", 15, function()
                    sbar.set(target_name, {
                        popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } },
                    })
                end)
                sbar.delay(0.2, function()
                    sbar.set(target_name, { popup = { drawing = false } })
                end)
                sbar.set(item_name, { background = { color = bg_base } })
            end
        elseif env.BUTTON == "right" then
            if opts and opts.on_right_click then opts.on_right_click() end
            sbar.set(item_name, { background = { color = bg_base } })
        end
    end)

    sbar.subscribe(item_name, "popup_escape", function()
        sbar.animate("tanh", 15, function()
            sbar.set(target_name, {
                popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } },
            })
            sbar.set(item_name, { background = { color = bg_base } })
        end)
        sbar.delay(0.2, function()
            sbar.set(target_name, { popup = { drawing = false } })
        end)
    end)
end

return animations
