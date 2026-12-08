local M = {}

-- Quotes a string for safe use as one shell word.
function M.quote(s)
    return "'" .. (tostring(s):gsub("'", "'\\''")) .. "'"
end

-- Quotes a string as an AppleScript string literal.
function M.applescript(s)
    return '"' .. (tostring(s):gsub('[\\"]', "\\%0")) .. '"'
end

function M.trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

return M
