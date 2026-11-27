local utils = require 'mp.utils'

local xscreensaver_available = false

-- Check once whether the command exists
local check = utils.subprocess({
    args = {"sh", "-c", "command -v xscreensaver-command >/dev/null"},
    playback_only = false,
})

if check.status == 0 then
    xscreensaver_available = true
end

if xscreensaver_available then
    mp.msg.info("xscreensaver-command found → periodic -deactivate enabled (only while playing)")
else
    mp.msg.warn("xscreensaver-command not found → deactivation disabled")
end

if xscreensaver_available then
    local function heartbeat()
        -- Skip when paused or when mpv is idle (no file loaded)
        if mp.get_property_bool("pause") or mp.get_property_bool("idle-active") then
            return
        end

        utils.subprocess({
            args = {"xscreensaver-command", "-deactivate"},
            playback_only = false,   -- still safe even if called while idle
        })
    end

    -- Keep the timer always running; the guard above does the real work
    mp.add_periodic_timer(30, heartbeat)

    -- Optional but nice: also run the check immediately on relevant state changes
    for _, prop in ipairs({"pause", "idle-active"}) do
        mp.observe_property(prop, "bool", heartbeat)
    end
end
