local M = {}

-- Quotes a string for safe use as one shell word.
function M.quote(s)
    return "'" .. (tostring(s):gsub("'", "'\\''")) .. "'"
end

function M.trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

return M
