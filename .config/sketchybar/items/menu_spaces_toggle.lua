local constants = require("constants")
local settings = require("config.settings")

local function switchToggle(menuToggle)
    local isShowingMenu = menuToggle:query().icon.value == settings.icons.text.switch.on

    menuToggle:set({
        icon = isShowingMenu and settings.icons.text.switch.off or settings.icons.text.switch.on,
        label = isShowingMenu and "Menus" or "Spaces",
        padding_left = isShowingMenu and 10 or -12,
    })

    sbar.trigger(constants.events.SWAP_MENU_AND_SPACES, { isShowingMenu = isShowingMenu })
end

local function addToggle()
    local menuToggle = sbar.add("item", constants.items.MENU_TOGGLE, {
        icon = {
            string = settings.icons.text.switch.on,
            color = settings.colors.acc1,
        },
        label = {
            width = 0,
            color = settings.colors.acc1,
            padding_left = 0,
            padding_right = 3,
            string = "Spaces",
        },
        padding_left = -12,
        padding_right = -10,
    })

    sbar.add("item", constants.items.MENU_TOGGLE .. ".padding", {
        width = settings.dimens.padding.label
    })

    menuToggle:subscribe("mouse.entered", function()
        sbar.animate("tanh", 15, function()
            menuToggle:set({
                label = {
                    width = "dynamic"
                }
            })
        end)
    end)

    menuToggle:subscribe("mouse.exited", function()
        sbar.animate("tanh", 15, function()
            menuToggle:set({
                label = { width = 0 }
            })
        end)
    end)

    menuToggle:subscribe("mouse.clicked", function()
        local isShowingMenu = menuToggle:query().icon.value == settings.icons.text.switch.on
        switchToggle(menuToggle)
        sbar.delay(0.3, function()
            if isShowingMenu then
                sbar.trigger("geek_off")
            else
                sbar.trigger("geek_on")
            end
        end)
    end)

    menuToggle:subscribe(constants.events.AEROSPACE_SWITCH, function()
        switchToggle(menuToggle)
    end)
end

addToggle()
