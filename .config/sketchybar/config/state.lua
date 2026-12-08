-- Persistent state shared across reloads: line 1 = bar mode (0 mac, 1 windows), line 2 = theme name.

local path = os.getenv("HOME") .. "/.dotfiles/.config/startup.txt"

local M = {}

function M.read()
    local file = io.open(path, "r")
    if not file then return 0, "normal" end

    local mode = tonumber(file:read("*l")) or 0
    local theme = file:read("*l") or "normal"
    file:close()
    return mode, theme
end

function M.write(mode, theme)
    local file = io.open(path, "w")
    if not file then return end
    file:write(mode .. "\n" .. theme .. "\n")
    file:close()
end

return M
