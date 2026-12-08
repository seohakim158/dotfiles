-- Persistent state shared across reloads, in one merged file:
-- ~/.config/sketchybar/state.txt ([bar] mode/theme, [reminders], [apps]).
-- Writers must preserve sections they don't own.

local path = os.getenv("HOME") .. "/.config/sketchybar/state.txt"

local M = {}

local function read_lines()
    local lines = {}
    local file = io.open(path, "r")
    if not file then return lines end
    for line in file:lines() do
        lines[#lines + 1] = line
    end
    file:close()
    return lines
end

local function is_header(line)
    return line:match("^%[%w+%]$") ~= nil
end

-- [bar]: mode (0 mac, 1 windows) and theme name.
function M.read()
    local mode, theme = 0, "normal"
    local in_bar = false
    for _, line in ipairs(read_lines()) do
        if is_header(line) then
            in_bar = (line == "[bar]")
        elseif in_bar then
            local key, value = line:match("^([^=]+)=(.*)$")
            if key == "mode" then
                mode = tonumber(value) or 0
            elseif key == "theme" then
                theme = value
            end
        end
    end
    return mode, theme
end

function M.write(mode, theme)
    -- Keep every section except [bar] verbatim, then write [bar] on top.
    local others, in_bar = {}, false
    for _, line in ipairs(read_lines()) do
        if is_header(line) then
            in_bar = (line == "[bar]")
            if not in_bar then others[#others + 1] = line end
        elseif not in_bar then
            others[#others + 1] = line
        end
    end

    local file = io.open(path, "w")
    if not file then return end
    file:write("[bar]\nmode=" .. mode .. "\ntheme=" .. theme .. "\n")
    for _, line in ipairs(others) do
        file:write(line .. "\n")
    end
    file:close()
end

return M
