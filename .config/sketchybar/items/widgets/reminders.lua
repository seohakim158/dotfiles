-- Reminders widget: to-do list and daily tasks stored in a text file, edited through popup rows.
-- Left click = to-do list (click a row to finish it, right-click to edit); right click = daily tasks.

-- == Modules ==
local constants = require("constants")
local settings = require("config.settings")
local ui = require("config.ui")
local shell = require("util.shell")
local popupRows = require("util.popup")

-- == Config ==
local name = constants.items.REMINDERS
local reminder_file = os.getenv("HOME") .. "/.dotfiles/.config/reminders.txt"

-- == State ==
local todos = {}   -- { "text", ... }
local dailies = {} -- { { text = "...", done = bool }, ... }
local interactions

-- == Storage ==
local function load_reminders()
    todos, dailies = {}, {}

    local file = io.open(reminder_file, "r")
    if not file then
        local created = io.open(reminder_file, "w")
        if created then created:close() end
        return
    end

    for line in file:lines() do
        if line:match("^todo:") then
            todos[#todos + 1] = line:sub(6)
        elseif line:match("^daily:") then
            local text, done = line:match("^daily:(.*)|([01])$")
            dailies[#dailies + 1] = { text = text or line:sub(7), done = done == "1" }
        end
    end
    file:close()
end

local function save_reminders()
    local file = io.open(reminder_file, "w")
    if not file then return end
    for _, daily in ipairs(dailies) do
        file:write(string.format("daily:%s|%s\n", daily.text, daily.done and "1" or "0"))
    end
    for _, text in ipairs(todos) do
        file:write("todo:" .. text .. "\n")
    end
    file:close()
end

local function reminder_counts()
    local open = 0
    for _, daily in ipairs(dailies) do
        if not daily.done then open = open + 1 end
    end
    return string.format("%d/%d", open, #todos)
end

-- Asks for text in a macOS dialog without blocking the bar. callback only runs for non-empty input.
local function ask(prompt, default, callback)
    local script = string.format("display dialog %s default answer %s", shell.applescript(prompt), shell.applescript(default))
    sbar.exec("osascript -e " .. shell.quote(script) .. " -e 'text returned of result'", function(output)
        local text = shell.trim(output)
        if text ~= "" then callback(text) end
    end)
end

-- == Items ==
local reminders_item = sbar.add("item", name, {
    position = "right",
    icon = {
        width = 38,
        align = "center",
        string = settings.icons.text.reminders,
        color = settings.colors.rmd,
    },
    label = {
        width = 0,
        padding_left = 1,
        padding_right = 13,
        color = settings.colors.rmd,
    },
    padding_right = settings.dimens.padding.spacing,
    background = { drawing = true, border_color = settings.colors.rmd },
    popup = { drawing = false, background = { border_color = settings.colors.rmd } },
})

local rows = popupRows.new(name, { accent = settings.colors.rmd, padding_left = 7 })

-- == Actions ==
local render

local function dailyLabel(daily)
    return (daily.done and "✓ " or "• ") .. daily.text
end

local function renderTodos()
    rows.header(name .. ".popup.header.todo", string.format("TO-DO LIST [%d]", #todos))

    for i, text in ipairs(todos) do
        rows.row(name .. ".popup.todo_" .. i, "• " .. text, {
            on_click = function(env)
                if env.BUTTON == "right" then
                    ask("Edit To-Do:", text, function(input)
                        if input == text then return end
                        todos[i] = input
                        save_reminders()
                        render("left")
                    end)
                else
                    table.remove(todos, i)
                    save_reminders()
                    render("left")
                end
            end,
        })
    end

    rows.row(name .. ".popup.add", "+ Add...", {
        on_click = function()
            ask("New To-Do Reminder:", "", function(input)
                todos[#todos + 1] = input
                save_reminders()
                render("left")
            end)
        end,
    })
end

local function renderDailies()
    rows.header(name .. ".popup.header.daily", string.format("DAILY TASKS [%d]", #dailies))

    for i, daily in ipairs(dailies) do
        local row
        row = rows.row(name .. ".popup.daily_" .. i, dailyLabel(daily), {
            color = daily.done and settings.colors.gray or settings.colors.white,
            style = daily.done and "italic" or nil,
            on_click = function(env)
                if env.BUTTON == "left" then
                    daily.done = not daily.done
                    save_reminders()
                    row:set({
                        label = {
                            string = dailyLabel(daily),
                            color = daily.done and settings.colors.gray or settings.colors.white,
                            font = { size = 11, style = daily.done and "italic" or "Regular" },
                        },
                    })
                else
                    table.remove(dailies, i)
                    save_reminders()
                    render("right")
                end
            end,
        })
    end

    rows.row(name .. ".popup.daily.add", "+ Add...", {
        on_click = function()
            ask("New Daily Task:", "", function(input)
                dailies[#dailies + 1] = { text = input, done = false }
                save_reminders()
                render("right")
            end)
        end,
    })
end

-- Rebuilds the popup, unless it was closed (or switched to the other list) in the meantime.
render = function(mode)
    if interactions.mode() ~= mode then return end
    rows.clear()
    if mode == "left" then renderTodos() else renderDailies() end
end

-- == Events ==
interactions = ui.attach_interactions(name, settings.colors.rmd, {
    on_clear_popup = rows.clear,

    on_hover = function()
        reminders_item:set({ label = { string = reminder_counts() } })
    end,

    on_render_popup = function(mode)
        rows.clear()
        if mode == "left" then renderTodos() else renderDailies() end
    end,
})

-- == Init ==
load_reminders()
