-- Modifier keys currently held, as squares right of the notch ('e' position).
-- ⌃⌥⇧⌘ state comes from the modifier_keys event provider. ⇪ lights while the
-- caps lock key is held: it is remapped to F19 (Nook leader), so Karabiner
-- sends caps_down / caps_up instead of a modifier flag.

-- == Modules ==
local settings = require("config.settings")

-- == Config ==
local square = settings.dimens.container.height -- match the other bar items (26)

local modifiers = {
    { id = "shift", glyph = "\u{21E7}" },
    { id = "ctrl",  glyph = "\u{2303}" },
    { id = "opt",   glyph = "\u{2325}" },
    { id = "cmd",   glyph = "\u{2318}" },
}

local active_background = settings.colors.white
local inactive_background = settings.colors.with_alpha(settings.colors.white, 0.15)
local active_color = settings.colors.black
local inactive_color = settings.colors.with_alpha(settings.colors.white, settings.colors.alpha.dim)

-- == Items ==
local squares = {}

local function add_square(id, glyph)
    squares[id] = sbar.add("item", "modifiers." .. id, {
        position = "e",
        width = square,
        icon = {
            string = glyph,
            font = { family = "SF Pro", size = 12.0 }, -- SpaceMono has no ⌃⌥⇧⌘ glyphs
            align = "center",
            width = square,
            color = inactive_color,
            padding_left = 0,
            padding_right = 0,
        },
        label = { drawing = false, padding_left = 0, padding_right = 0 },
        background = {
            drawing = true,
            color = inactive_background,
            corner_radius = 0,
            height = square,
        },
        padding_left = 1,
        padding_right = 1,
    })
end

add_square("caps", "\u{21EA}")
for _, modifier in ipairs(modifiers) do add_square(modifier.id, modifier.glyph) end

-- == Actions ==
local function set_pressed(id, pressed)
    squares[id]:set({
        icon = { color = pressed and active_color or inactive_color },
        background = { color = pressed and active_background or inactive_background },
    })
end

-- == Events ==
-- ⇪ is white while caps lock is engaged (AlphaShift) or the caps key is held
-- (caps_down/up from Karabiner, since caps itself is remapped to F19).
local caps_held = false
local caps_locked = false

local function set_caps()
    set_pressed("caps", caps_held or caps_locked)
end

squares.ctrl:subscribe("modifier_changed", function(env)
    for _, modifier in ipairs(modifiers) do
        set_pressed(modifier.id, env[modifier.id] == "1")
    end
    caps_locked = env.caps == "1"
    set_caps()
end)

squares.caps:subscribe("caps_down", function()
    caps_held = true
    set_caps()
end)

squares.caps:subscribe("caps_up", function()
    caps_held = false
    set_caps()
end)

-- == Init ==
sbar.exec("killall modifier_keys >/dev/null 2>&1; $CONFIG_DIR/helpers/event_providers/modifier_keys/bin/modifier_keys modifier_changed 0.05 &")
