-- Makes SbarLua available (installing it on first run) and keeps the C helpers built.

local home = os.getenv("HOME")
local sbar_lua_dir = home .. "/.local/share/sketchybar_lua/"
local config_dir = os.getenv("CONFIG_DIR") or (home .. "/.config/sketchybar")

local function file_exists(path)
    local f = io.open(path, "r")
    if f then f:close() end
    return f ~= nil
end

if not file_exists(sbar_lua_dir .. "sketchybar.so") then
    os.execute(
        "git clone https://github.com/FelixKratz/SbarLua.git /tmp/SbarLua && cd /tmp/SbarLua && make install && rm -rf /tmp/SbarLua/"
    )
end

package.cpath = package.cpath .. ";" .. sbar_lua_dir .. "?.so"

-- Incremental: a no-op unless a helper's source changed or its binary is missing.
os.execute("make -s -C '" .. config_dir .. "/helpers' >/dev/null 2>&1")
