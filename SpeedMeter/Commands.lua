-- Slash commands: /speedmeter and /spm.
local _, ns = ...

local L = ns.L

local simple = {
    lock = function() ns.Set("locked", true); ns.Print(L.LOCKED) end,
    unlock = function() ns.Set("locked", false); ns.Print(L.UNLOCKED) end,
    reset = function() ns.Display.ResetPosition(); ns.Print(L.RESET) end,
    show = function() ns.Set("shown", true) end,
    hide = function() ns.Set("shown", false) end,
    small = function() ns.Set("fontSize", 12) end,
    medium = function() ns.Set("fontSize", 16) end,
    large = function() ns.Set("fontSize", 20) end,
    left = function() ns.Set("align", "LEFT") end,
    center = function() ns.Set("align", "CENTER") end,
    right = function() ns.Set("align", "RIGHT") end,
    bg = function() ns.Set("background", true) end,
    bgoff = function() ns.Set("background", false) end,
    mode = function() ns.Set("showMode", not ns.db.showMode) end,
    yards = function() ns.Set("showYards", not ns.db.showYards) end,
    tooltip = function() ns.Set("showTooltip", not ns.db.showTooltip) end,
    fade = function() ns.Set("fadeStationary", not ns.db.fadeStationary) end,
    safeldb = function() ns.Set("ldbSafeCombat", true); ns.Print(L.LDB_SAFE) end,
    liveldb = function() ns.Set("ldbSafeCombat", false); ns.Print(L.LDB_LIVE) end,
    config = function() ns.Options.Open() end,
}

local function setRate(arg)
    local v = tonumber(arg)
    if not v or v < ns.MIN_RATE or v > ns.MAX_RATE then
        ns.Print(L.RATE_BAD)
        return
    end
    ns.Set("rate", v)
    ns.Print(L.RATE_SET, v)
end

SLASH_SPEEDMETER1 = "/speedmeter"
SLASH_SPEEDMETER2 = "/spm"
SlashCmdList.SPEEDMETER = function(msg)
    local cmd, arg = (msg or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if cmd == "rate" then
        setRate(arg)
    elseif simple[cmd] then
        simple[cmd]()
    else
        ns.Print(L.HELP)
    end
end
