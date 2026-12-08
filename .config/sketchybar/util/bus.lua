-- Tiny in-process event bus: lets items talk to each other without a round trip through sketchybar.

local handlers = {}

return {
    on = function(name, fn)
        handlers[name] = handlers[name] or {}
        table.insert(handlers[name], fn)
    end,

    emit = function(name, ...)
        for _, fn in ipairs(handlers[name] or {}) do fn(...) end
    end,
}
