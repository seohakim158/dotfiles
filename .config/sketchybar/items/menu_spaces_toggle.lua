local constants = require("constants")
local settings = require("config.settings")

local menuToggle = sbar.add("item", constants.items.MENU_TOGGLE, {
    icon = {
        width = 34,
        align = "center",
        string = settings.icons.text.switch.on,
        color = settings.colors.acc1,
    },
    label = { drawing = false },
    background = {
        drawing = true,
        border_color = settings.colors.acc1,
    },
    padding_left = -20,
    padding_right = -3,
})

local function switchToggle()
    local isShowingMenu = menuToggle:query().icon.value == settings.icons.text.switch.on
    menuToggle:set({
        icon = isShowingMenu and settings.icons.text.switch.off or settings.icons.text.switch.on,
        padding_left = isShowingMenu and 10 or -20,
    })
    sbar.trigger(constants.events.SWAP_MENU_AND_SPACES, { isShowingMenu = isShowingMenu })
end

menuToggle:subscribe("mouse.entered", function()
    sbar.animate("tanh", 15, function()
        menuToggle:set({
            icon = { color = settings.colors.black },
            background = { color = settings.colors.with_alpha(settings.colors.acc2, 1.0) }
        })
    end)
end)

menuToggle:subscribe("mouse.exited", function()
    sbar.animate("tanh", 15, function()
        menuToggle:set({
            icon = { color = settings.colors.acc1 },
            background = { color = settings.colors.with_alpha(settings.colors.acc1, 0.0) }
        })
    end)
end)

menuToggle:subscribe("mouse.clicked", function()
    local isShowingMenu = menuToggle:query().icon.value == settings.icons.text.switch.on
    switchToggle()
    sbar.delay(0.3, function()
        if isShowingMenu then
            sbar.trigger("geek_off")
        else
            sbar.trigger("geek_on")
        end
    end)
end)

menuToggle:subscribe(constants.events.AEROSPACE_SWITCH, function()
    switchToggle()
end)
