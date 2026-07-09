local settings = require("config.settings")

local disk_color = settings.colors.gra3

local disk_back = sbar.add("item", "ssd.background", {
    position = "q",
    icon = { drawing = false },
    label = { drawing = false },
    background = {
        border_color = settings.colors.gra3,
        height = 30,
        drawing = true,
    },
    width = 44,
    padding_right = 8,
})

local disk = sbar.add("graph", "ssd", 50, {
    position = "q",
    graph = {
        color = settings.colors.gra3,
    },
    background = {
        color = { alpha = 0 },
        border_color = { alpha = 0 },
        drawing = true,
    },
    icon = { drawing = false },
    label = {
        string = "",
        width = 0,
        align = "right",
        y_offset = 5,
        padding_right = 0,
        font = { size = 10.0 },
    },
    padding_right = -39,
})

local function get_ssd_info()
    local h = io.popen("diskutil info /System/Volumes/Data")
    if not h then
        return 0, "0/0"
    end

    local total_bytes, used_bytes

    for line in h:lines() do
        local key, value = line:match("^%s*(.-):%s*(.-)%s*$")

        if key == "Container Total Space" or key == "Disk Size" then
            total_bytes = tonumber(value:match("%((%d+) Bytes%)"))
        elseif key == "Volume Used Space" then
            used_bytes = tonumber(value:match("%((%d+) Bytes%)"))
        end
    end

    h:close()

    if not total_bytes or not used_bytes then
        return 0, "0/0"
    end

    local percent = math.floor(used_bytes / total_bytes * 100)
    local used = math.floor(used_bytes / (1024 ^ 3))
    local total = math.floor(total_bytes / (1024 ^ 3))

    return percent, string.format("%d/%d", used, total)
end

local function update_ssd(show_detail)
    local percent, detail = get_ssd_info()

    if percent >= 80 then
        disk_color = settings.colors.gra1
    elseif percent >= 50 then
        disk_color = settings.colors.gra2
    else
        disk_color = settings.colors.gra3
    end

    disk:push({ percent / 100 })

    disk:set({
        graph = {
            color = disk_color,
        },
        label = {
            string = show_detail
                and detail
                or string.format("%s - %02d%%", settings.icons.text.geek.disk, percent),
            color = disk_color,
        },
    })

    disk_back:set({
        background = {
            border_color = disk_color,
        },
    })
end

disk:subscribe("mouse.entered", function()
    update_ssd(true)
end)

disk:subscribe("mouse.exited", function()
    update_ssd(false)
end)

disk:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
        update_ssd(false)
        sbar.exec("open -a 'Disk Utility'")
    else
        update_ssd(false)
    end
end)

do
    local percent = select(1, get_ssd_info())

    for _ = 1, 50 do
        disk:push({ percent / 100 })
    end
end

update_ssd(false)
