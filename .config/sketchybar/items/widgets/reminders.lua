local constants       = require("constants")
local settings        = require("config.settings")

local reminder_file   = os.getenv("HOME") .. "/.dotfiles/.config/reminders.txt"

local todos           = {}
local dailies         = {}
local daily_completed = {}

local popup_items     = {}
local popup_visible   = false
local adding          = false

local function clear_popup_items()
    for _, name in ipairs(popup_items) do
        sbar.remove(name)
    end
    popup_items = {}
end

local function load_reminders()
    todos = {}
    dailies = {}
    daily_completed = {}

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
        local done_flag = daily_completed[item] and "1" or "0"
        file:write(string.format("daily:%s|%s\n", item, done_flag))
    end
    for _, item in ipairs(todos) do
        file:write("todo:" .. item .. "\n")
    end
    file:close()
end

local function update_popup()
    if not popup_visible then return end
    clear_popup_items()

    local header_daily = constants.items.REMINDERS .. ".popup.header.daily"
    sbar.add("item", header_daily, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = {
            string = "DAILY",
            color = settings.colors.gray,
            font = { size = 12, style = "bold" },
            padding_left = 7,
            padding_right = 15,
        },
    })
    table.insert(popup_items, header_daily)

    if #dailies == 0 then
        local empty = constants.items.REMINDERS .. ".popup.daily.empty"
        sbar.add("item", empty, {
            position = "popup." .. constants.items.REMINDERS,
            icon = { drawing = "off" },
            label = {
                string = "No daily tasks",
                color = settings.colors.gray,
                font = { size = 11, style = "italic" },
                padding_left = 7,
                padding_right = 15,
            },
        })
        table.insert(popup_items, empty)
    else
        for i, item in ipairs(dailies) do
            local done = daily_completed[item]
            local name = constants.items.REMINDERS .. ".popup.daily_" .. i
            sbar.add("item", name, {
                position = "popup." .. constants.items.REMINDERS,
                icon = { drawing = "off" },
                label = {
                    string = (done and "✓ " or "• ") .. item,
                    color = done and settings.colors.gray or settings.colors.white,
                    font = { size = 11, style = done and "italic" or nil },
                    padding_left = 7,
                    padding_right = 15,
                },
                click_script = string.format("sketchybar --trigger toggle_daily index=%d", i),
            })
            table.insert(popup_items, name)
        end
    end

    local spacer = constants.items.REMINDERS .. ".popup.spacer"
    sbar.add("item", spacer, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = {
            string = "-",
            color = settings.colors.gray,
            font = { size = 30, style = "bold" },
            padding_left = 7,
            padding_right = 15,
        },
    })
    table.insert(popup_items, spacer)

    local header_todo = constants.items.REMINDERS .. ".popup.header.todo"
    sbar.add("item", header_todo, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = {
            string = "TO-DO",
            color = settings.colors.gray,
            font = { size = 12, style = "bold" },
            padding_left = 7,
            padding_right = 15,
        },
    })
    table.insert(popup_items, header_todo)

    for i, item in ipairs(todos) do
        local name = constants.items.REMINDERS .. ".popup.todo_" .. i
        sbar.add("item", name, {
            position = "popup." .. constants.items.REMINDERS,
            icon = { drawing = "off" },
            label = {
                string = "• " .. item,
                color = settings.colors.white,
                font = { size = 11 },
                padding_left = 7,
                padding_right = 15,
            },
            click_script = string.format("sketchybar --trigger delete_todo index=%d", i),
        })
        table.insert(popup_items, name)
    end

    local add_name = constants.items.REMINDERS .. ".popup.add"
    sbar.add("item", add_name, {
        position = "popup." .. constants.items.REMINDERS,
        icon = { drawing = "off" },
        label = {
            string = adding and "Waiting for input..." or "+ Add...",
            color = settings.colors.gray,
            font = { size = 11 },
            padding_left = 7,
            padding_right = 15,
        },
        click_script = "sketchybar --trigger add_reminder",
    })
    table.insert(popup_items, add_name)
end

local function add_reminder()
    if adding then return end
    adding = true
    update_popup()

    local input_handle = io.popen(
        [[osascript -e 'display dialog "New To-Do Reminder:" default answer ""' -e 'text returned of result']])
    local input = input_handle and input_handle:read("*a"):gsub("^%s+", ""):gsub("%s+$", "")
    input_handle:close()

    if input ~= "" then
        table.insert(todos, input)
        save_reminders()
    end

    adding = false
    if popup_visible then update_popup() end
end

local reminders_item = sbar.add("item", constants.items.REMINDERS, {
    position = "right",
    icon = { width = 38, align = "center", string = settings.icons.text.reminders, color = settings.colors.rmd },
    label = { width = 0, padding_left = 1, padding_right = 7 + 6, color = settings.colors.rmd }, --HARD CODED
    padding_right = settings.dimens.padding.spacing,
    -- background = { color = settings.colors.bg1 },
    background = {
        drawing = true,
        height = 28,
        border_color = settings.colors.rmd,
    },
    popup = {
        drawing = "on",
        background = {
            border_color = settings.colors.rmd,
        },
        height = 30,
    },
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

reminders_item:subscribe("mouse.entered", function()
    reminders_item:set({ label = { string = reminder_counts() } })
    sbar.animate("tanh", 15, function()
        reminders_item:set({
            -- icon = { color = settings.colors.black },
            label = { width = "dynamic" },
            -- background = { color = settings.colors.with_alpha(settings.colors.dirty_white, 1.0) },
        })
    end)
end)

reminders_item:subscribe("mouse.exited", function()
    local bgAlpha = popup_visible and 0.3 or 0.0
    sbar.animate("tanh", 15, function()
        reminders_item:set({
            -- icon = { color = settings.colors.rmd },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.rmd, bgAlpha) },
        })
    end)
end)

reminders_item:subscribe("mouse.clicked", function()
    popup_visible = not popup_visible
    local bgAlpha = popup_visible and 1.0 or 0.0

    if popup_visible then
        reminders_item:set({ popup = { drawing = true } })
        update_popup()
    else
        sbar.delay(0.2, function()
            reminders_item:set({ popup = { drawing = false } })
            clear_popup_items()
        end)
    end

    sbar.animate("tanh", 15, function()
        reminders_item:set({
            popup = {
                label = { color = settings.colors.with_alpha(settings.colors.white, bgAlpha) },
                background = { color = settings.colors.with_alpha(settings.colors.popup.bg, bgAlpha) },
            },
        })
    end)
end)

sbar.add("event", "add_reminder")
sbar.subscribe(constants.items.REMINDERS, "add_reminder", function()
    add_reminder()
end)

sbar.add("event", "delete_reminder")
sbar.subscribe(constants.items.REMINDERS, "delete_reminder", function(env)
    local index = tonumber(env.index)
    if index and reminders[index] then
        table.remove(reminders, index)
        save_reminders()
        update_popup()
    end
end)

sbar.subscribe(constants.items.REMINDERS, "toggle_daily", function(env)
    local index = tonumber(env.index)
    if not index or not dailies[index] then return end

    local item = dailies[index]
    daily_completed[item] = not daily_completed[item]
    save_reminders()

    local row_name = constants.items.REMINDERS .. ".popup.daily_" .. index
    local done = daily_completed[item]

    sbar.set(row_name, {
        label = {
            string = (done and "✓ " or "• ") .. item,
            color  = done and settings.colors.gray or settings.colors.white,
            font   = { size = 11, style = done and "italic" or "" },
        },
    })
end)

sbar.subscribe(constants.items.REMINDERS, "delete_todo", function(env)
    local index = tonumber(env.index)
    if not index or not todos[index] then return end

    table.remove(todos, index)
    save_reminders()

    local row_name = constants.items.REMINDERS .. ".popup.todo_" .. index
    sbar.remove(row_name)
    table.remove(popup_items, table.find(popup_items, row_name))

    for i, item in ipairs(todos) do
        local old_name = constants.items.REMINDERS .. ".popup.todo_" .. (i + 1)
        local new_name = constants.items.REMINDERS .. ".popup.todo_" .. i
        if sbar.exists(old_name) then
            sbar.rename(old_name, new_name)
            sbar.set(new_name, {
                click_script = string.format("sketchybar --trigger delete_todo index=%d", i)
            })
        end
    end
end)

sbar.subscribe(constants.items.REMINDERS, "popup_escape", function()
    popup_visible = false
    sbar.animate("tanh", 15, function()
        reminders_item:set({
            icon = { color = settings.colors.rmd },
            label = { width = 0 },
            background = { color = settings.colors.with_alpha(settings.colors.rmd, 0.0) },
        })
        reminders_item:set({
            popup = {
                label = { color = settings.colors.with_alpha(settings.colors.white, 0.0) },
                background = { color = settings.colors.with_alpha(settings.colors.popup.bg, 0.0) },
            },
        })
    end)
    sbar.delay(0.2, function()
        reminders_item:set({ popup = { drawing = false } })
        clear_popup_items()
    end)
end)

load_reminders()
