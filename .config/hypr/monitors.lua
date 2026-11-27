-- monitors.lua
-- https://wiki.hypr.land/Configuring/Monitors/
--
-- Numbered workspaces are GLOBAL in Hyprland: workspace 3 exists once, on one
-- monitor. "A set of workspaces per screen" therefore means a block of ids per
-- monitor: monitor id 0 owns 1..10, id 1 owns 11..20, and so on. Keybinds use
-- the monitor-relative selector (m~N), so SUPER+N always means "slot N on the
-- screen that has focus" and lands in that screen's block.

local SLOTS = 10

-- 1. Every connected output: preferred mode, automatic placement.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- 2. Optional per-machine overrides from the Quickshell display settings.
--    It may add position/scale/rotation rules; a broken file cannot take the
--    defaults above down with it.
local home = os.getenv("HOME")
if home then
    local path = home .. "/.config/quickshell/state/display.lua"
    local f = io.open(path, "r")
    if f then
        f:close()
        pcall(dofile, path)
    end
end

-- 3. One block of ids per monitor, pinned so the slots exist before you press
--    a key. Blocks are keyed by monitor id, so they stay put if another screen
--    is plugged in or removed.
local applied = {}

local function apply_blocks()
    for _, mon in ipairs(hl.get_monitors() or {}) do
        local name = mon.name
        if name and not applied[name] then
            local base = (mon.id or 0) * SLOTS
            for slot = 1, SLOTS do
                hl.workspace_rule({
                    workspace = tostring(base + slot),
                    monitor = name,
                    persistent = true,
                    default = (slot == 1),
                })
            end
            applied[name] = true
        end
    end
end

apply_blocks()
-- Config load can run before outputs are known; catch screens that appear later.
hl.on("monitor.added", apply_blocks)
