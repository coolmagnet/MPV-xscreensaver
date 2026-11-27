local utils = require 'mp.utils'

local xscreensaver_available = false

-- Check once whether the command exists (using command -v, more portable)
local check = utils.subprocess({
    args = {"sh", "-c", "command -v xscreensaver-command >/dev/null"},
    playback_only = false,
})

-- status == 0 means the command was found in PATH
if check.status == 0 then
    xscreensaver_available = true
end

-- Optional logging (visible with --msg-level=lua=info or higher)
if xscreensaver_available then
    mp.msg.info("xscreensaver-command found → periodic -deactivate enabled")
else
    mp.msg.warn("xscreensaver-command not found → deactivation disabled")
end

-- Only create the timer if available
if xscreensaver_available then
    mp.add_periodic_timer(30, function()
        utils.subprocess({args = {"xscreensaver-command", "-deactivate"}})
    end)
end
