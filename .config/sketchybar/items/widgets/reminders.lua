local constants       = require("constants")
local settings        = require("config.settings")

local reminder_file   = os.getenv("HOME") .. "/.dotfiles/.config/reminders.txt"

local todos           = {}
local dailies         = {}
local daily_completed = {}

local popup_items     = {}
local popup_visible   = false
local popup_mode      = "todo"
local adding          = false

local reminders_item  = sbar.add("item", constants.items.REMINDERS, {
    position = "right",
    icon = { width = 38, align = "center", string = settings.icons.text.reminders, color = settings.colors.rmd },
    label = { width = 0, padding_left = 1, padding_right = 13, color = settings.colors.rmd },
    padding_right = settings.dimens.padding.spacing,
    background = { drawing = true, height = 28, border_color = settings.colors.rmd },
    popup = { drawing = "on", width = 240, background = { border_color = settings.colors.rmd } },
})

local function reminder_counts()
    local incomplete_dailies = 0
    for _, item in ipairs(dailies) do
        if not daily_completed[item] then
            incomplete_dailies = incomplete_dailies + 1
        end
    end
    return string.format("%d/%d", incomplete_dailies, #todos)
end

local function clear_popup_items()
    for _, name in ipairs(popup_items) do sbar.remove(name) end
    popup_items = {}
end

local function load_reminders()
    todos, dailies, daily_completed = {}, {}, {}
    local file = io.open(reminder_file, "r")
    if not file then
        io.open(reminder_file, "w"):close()
        return
    end
    for line in file:lines() do
        if line:match("^todo:") then
            table.insert(todos, line:sub(6))
        elseif line:match("^daily:") then
            local text, done = line:match("^daily:(.-)|?(%d?)$")
            if text then
                table.insert(dailies, text)
                daily_completed[text] = (done == "1")
            end
        end
    end
    file:close()
end

local function save_reminders()
    local file = io.open(reminder_file, "w")
    if not file then return end
    for _, item in ipairs(dailies) do
        file:write(string.format("daily:%s|%s\n", item, daily_completed[item] and "1" or "0"))
    end
    for _, item in ipairs(todos) do
        file:write("todo:" .. item .. "\n")
    end
    file:close()
end

local function add_wrapped_item(name, text, color, font_style, click_script)
    sbar.add("item", name, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = { string = text, color = color, font = { size = 11, style = font_style }, padding_left = 7, padding_right = 15, y_offset = 0, align = "left", width = "dynamic" },
        click_script = click_script or "",
    })
    table.insert(popup_items, name)
end

local function update_daily_popup()
    clear_popup_items()
    local header = constants.items.REMINDERS .. ".popup.header.daily"
    sbar.add("item", header, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = { string = string.format("DAILY TASKS [%d]", #dailies), color = settings.colors.gray, font = { size = 12, style = "bold" }, padding_left = 7, padding_right = 15, width = 220 },
    })
    table.insert(popup_items, header)
    for i, item in ipairs(dailies) do
        local done = daily_completed[item]
        add_wrapped_item(
            constants.items.REMINDERS .. ".popup.daily_" .. i,
            (done and "✓ " or "• ") .. item,
            done and settings.colors.gray or settings.colors.white,
            done and "italic" or nil,
            string.format(
                "if [ \"$BUTTON\" = 'left' ]; then sketchybar --trigger toggle_daily index=%d; else sketchybar --trigger delete_daily index=%d; fi",
                i, i)
        )
    end
    add_wrapped_item(constants.items.REMINDERS .. ".popup.daily.add", "+ Add...", settings.colors.gray, nil,
        "sketchybar --trigger add_daily")
end

local function update_todo_popup()
    clear_popup_items()
    local header = constants.items.REMINDERS .. ".popup.header.todo"
    sbar.add("item", header, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = { string = string.format("TO-DO LIST [%d]", #todos), color = settings.colors.gray, font = { size = 12, style = "bold" }, padding_left = 7, padding_right = 15, width = 220 },
    })
    table.insert(popup_items, header)
    for i, item in ipairs(todos) do
        add_wrapped_item(
            constants.items.REMINDERS .. ".popup.todo_" .. i,
            "• " .. item,
            settings.colors.white,
            nil,
            string.format([[
                if [ "$BUTTON" = "left" ]; then
                    sketchybar --trigger delete_todo index=%d
                elif [ "$BUTTON" = "right" ]; then
                    sketchybar --trigger edit_todo index=%d
                fi
            ]], i, i)
        )
    end
    add_wrapped_item(constants.items.REMINDERS .. ".popup.add", "+ Add...", settings.colors.gray, nil,
        "sketchybar --trigger add_reminder")
end

local function add_reminder()
    if adding then return end
    adding = true
    popup_visible = true
    reminders_item:set({ popup = { drawing = true } })
    sbar.delay(0.01, function()
        local input = io.popen(
            [[osascript -e 'display dialog "New To-Do Reminder:" default answer ""' -e 'text returned of result']]):read(
            "*a"):gsub("^%s+", ""):gsub("%s+$", "")
        if input ~= "" then
            table.insert(todos, input); save_reminders()
        end
        adding = false
        if popup_visible then update_todo_popup() end
    end)
end

local function add_daily()
    if adding then return end
    adding = true
    popup_visible = true
    reminders_item:set({ popup = { drawing = true } })
    sbar.delay(0.01, function()
        local input = io.popen(
                [[osascript -e 'display dialog "New Daily Task:" default answer ""' -e 'text returned of result']]):read(
                "*a")
            :gsub("^%s+", ""):gsub("%s+$", "")
        if input ~= "" then
            table.insert(dailies, input); daily_completed[input] = false; save_reminders()
        end
        adding = false
        if popup_visible then update_daily_popup() end
    end)
end

local function toggle_popup(mode)
    if popup_visible and popup_mode == mode then
        popup_visible = false
        sbar.animate("tanh", 15, function()
            reminders_item:set({ label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.rmd, 0.0) } })
        end)
        sbar.delay(0.2, function()
            reminders_item:set({ popup = { drawing = false } }); clear_popup_items()
        end)
        return
    end
    popup_mode = mode
    popup_visible = true
    reminders_item:set({ popup = { drawing = true } })
    if mode == "todo" then update_todo_popup() else update_daily_popup() end
    sbar.animate("tanh", 15, function()
        reminders_item:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.7) }, width = 240 } })
    end)
end

reminders_item:subscribe("mouse.entered", function()
    reminders_item:set({ label = { string = reminder_counts() } })
    sbar.animate("tanh", 15, function() reminders_item:set({ label = { width = "dynamic" } }) end)
end)

reminders_item:subscribe("mouse.exited", function()
    local bgAlpha = popup_visible and 0.3 or 0.0
    sbar.animate("tanh", 15,
        function() reminders_item:set({ label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.rmd, bgAlpha) } }) end)
end)

reminders_item:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "left" then toggle_popup("todo") elseif env.BUTTON == "right" then toggle_popup("daily") end
end)

sbar.subscribe(constants.items.REMINDERS, "add_reminder", add_reminder)

sbar.subscribe(constants.items.REMINDERS, "add_daily", add_daily)

sbar.subscribe(constants.items.REMINDERS, "toggle_daily", function(env)
    local index = tonumber(env.index)
    if not index or not dailies[index] then return end
    local item = dailies[index]
    daily_completed[item] = not daily_completed[item]
    save_reminders()
    local row_name = constants.items.REMINDERS .. ".popup.daily_" .. index
    local done = daily_completed[item]
    sbar.set(row_name,
        { label = { string = (done and "✓ " or "• ") .. item, color = done and settings.colors.gray or settings.colors.white, font = { size = 11, style = done and "italic" or "" } } })
end)

sbar.subscribe(constants.items.REMINDERS, "edit_todo", function(env)
    local index = tonumber(env.index)
    if not index or not todos[index] then return end

    local old = todos[index]
    local cmd = string.format(
        [[osascript -e 'display dialog "Edit To-Do:" default answer "%s"' -e 'text returned of result']],
        old:gsub('"', '\\"')
    )

    local input = io.popen(cmd):read("*a"):gsub("^%s+", ""):gsub("%s+$", "")
    if input ~= "" and input ~= old then
        todos[index] = input
        save_reminders()         -- persist the change
        -- rebuild popup after SketchyBar's auto-close; your double-toggle works:
        toggle_popup("todo")     -- close (if open)
        sbar.delay(0.2, function()
            toggle_popup("todo") -- reopen and rebuild the popup
            -- or, if you prefer not to rely on toggle, explicitly refresh:
            -- if popup_mode == "todo" then update_todo_popup() end
        end)
    end
end)

sbar.subscribe(constants.items.REMINDERS, "delete_todo", function(env)
    local index = tonumber(env.index)
    if not index or not todos[index] then return end
    table.remove(todos, index)
    save_reminders()
    if popup_mode == "todo" then update_todo_popup() end
end)

sbar.subscribe(constants.items.REMINDERS, "delete_daily", function(env)
    local index = tonumber(env.index)
    if not index or not dailies[index] then return end
    local item = dailies[index]
    table.remove(dailies, index)
    daily_completed[item] = nil
    save_reminders()
    if popup_mode == "daily" then update_daily_popup() end
end)

sbar.subscribe(constants.items.REMINDERS, "popup_escape", function()
    popup_visible = false
    adding = false
    sbar.animate("tanh", 15, function()
        reminders_item:set({ icon = { color = settings.colors.rmd }, label = { width = 0 }, background = { color = settings.colors.with_alpha(settings.colors.rmd, 0.0) } })
        reminders_item:set({ popup = { background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) } } })
    end)
    sbar.delay(0.2, function()
        reminders_item:set({ popup = { drawing = false } }); clear_popup_items()
    end)
end)

load_reminders()
