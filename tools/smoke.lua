-- Runs the addon against a fake WoW API. Driven by smoke.js, which sets
-- TOC (file list), SOURCES (file -> source), LOCALE and SEED.
FAILURES = 0
local function check(cond, msg)
    if not cond then
        FAILURES = FAILURES + 1
        print(("FAIL [%s/%s]: %s"):format(LOCALE, SEED, msg))
    end
end

---------------------------------------------------------------- fake widgets
local frames = {}
local function widget(kind)
    local w = { kind = kind, alpha = 1, shown = true, scripts = {}, lines = {}, mouse = false }
    local methods = {
        SetScript = function(self, ev, fn) self.scripts[ev] = fn end,
        GetScript = function(self, ev) return self.scripts[ev] end,
        SetAlpha = function(self, a) self.alpha = a end,
        GetAlpha = function(self) return self.alpha end,
        Show = function(self) self.shown = true end,
        Hide = function(self) self.shown = false end,
        SetShown = function(self, s) self.shown = s and true or false end,
        IsShown = function(self) return self.shown end,
        SetText = function(self, t) self.text = t end,
        SetFormattedText = function(self, f, ...) self.text = f:format(...) end,
        GetPoint = function() return "CENTER", nil, "CENTER", 10.4, -20.6 end,
        GetFont = function() return "font.ttf" end,
        GetChecked = function(self) return self.checked end,
        SetChecked = function(self, c) self.checked = c end,
        EnableMouse = function(self, e) self.mouse = e; self.click = e; self.motion = e end,
        SetMouseClickEnabled = function(self, e) self.click = e end,
        SetMouseMotionEnabled = function(self, e) self.motion = e end,
        CreateTexture = function() return widget("Texture") end,
        CreateFontString = function(self)
            local fs = widget("FontString")
            rawset(self, "fontString", fs)
            return fs
        end,
        AddLine = function(self, t) self.lines[#self.lines + 1] = t end,
        AddDoubleLine = function(self, a, b) self.lines[#self.lines + 1] = a .. " = " .. b end,
        SetOwner = function(self) self.lines = {} end,
        GetID = function() return 1 end,
    }
    return setmetatable(w, { __index = function(_, k) return methods[k] or function() end end })
end

CreateFrame = function(kind, name)
    local f = widget(kind)
    frames[#frames + 1] = f
    if name then _G[name] = f end
    return f
end
UIParent, GameFontNormal, GameTooltip, ColorPickerFrame = widget(), widget(), widget(), widget()

----------------------------------------------------------------- fake game
local ticker
C_Timer = { NewTicker = function(_, fn) ticker = fn; return widget() end }
local SPEED, RUN, FLIGHT, SWIM = 7, 7, 14, 4.7
local SECRET, MOVING = false, true
GetUnitSpeed = function() return SPEED, RUN, FLIGHT, SWIM end
issecretvalue = function(v) return SECRET and type(v) == "number" end
IsPlayerMoving = function() return MOVING end
AbbreviateNumbers = function(v, o) return tostring(math.floor(v / o.breakpointData[1].significandDivisor)) end
IsSwimming = function() return false end
IsFlying = function() return false end
GetLocale = function() return LOCALE end
InCombatLockdown = function() return false end
Settings = {
    RegisterCanvasLayoutCategory = function() return widget() end,
    RegisterAddOnCategory = function() end,
    OpenToCategory = function() end,
}
SlashCmdList = {}
local printed = {}
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) printed[#printed + 1] = m end }
unpack = unpack or table.unpack

if SEED == "v1" then
    -- Saved data written by an older version: no tooltip or fade keys yet.
    SpeedMeterDB = { point = { "TOP", "TOP", 0, -80 }, shown = true, locked = true, fontSize = 20,
        color = { 1, 1, 1 }, background = false, align = "LEFT", rate = 0.2,
        showMode = true, showYards = false, ldbSafeCombat = true }
end

------------------------------------------------------------------ load
local ns = {}
for _, file in ipairs(TOC) do
    local chunk, err = load(SOURCES[file], "@" .. file)
    if not chunk then error(err) end
    chunk("SpeedMeter", ns)
end
local loader = frames[1]
loader.scripts.OnEvent(loader, "ADDON_LOADED", "SpeedMeter")
local frame = SpeedMeterFrame
local db = SpeedMeterDB
local function tick() ticker() end

------------------------------------------------------------------ flows
check(db.showTooltip == true and db.fadeStationary == true and db.fadeAlpha == 0.4, "new defaults filled in")
if SEED == "v1" then
    check(db.fontSize == 20 and db.align == "LEFT" and db.point[1] == "TOP", "old settings kept")
end

-- Speed text
ns.Set("showMode", false)
SPEED = 7; tick()
check(frame.alpha == 1, "full opacity while moving")
check(frame.fontString.text == "100%", "frame text, got " .. tostring(frame.fontString.text))
ns.Set("showMode", true)
check(frame.fontString.text == "100% " .. ns.L.MODE_GROUND, "mode label")
ns.Set("showMode", false)
SPEED = 14; tick()
check(ns.Format.Plain(14, "MODE_GROUND") == "200%", "plain percent")

-- Fade while standing still, back on move and on hover
SPEED = 0; tick()
check(frame.alpha == 0.4, "dims while still, got " .. tostring(frame.alpha))
frame.scripts.OnEnter(frame)
check(frame.alpha == 1, "full opacity while hovered")
frame.scripts.OnLeave(frame)
check(frame.alpha == 0.4, "dims again after hover")
SPEED = 7; tick()
check(frame.alpha == 1, "full opacity when moving again")
SPEED = 0; ns.Set("fadeAlpha", 0.7); tick()
check(frame.alpha == 0.7, "opacity setting applies")
ns.Set("fadeStationary", false)
check(frame.alpha == 1, "no dimming when the option is off")
ns.Set("fadeStationary", true)

-- Tooltip content
SPEED = 7
frame.scripts.OnEnter(frame)
local tip = table.concat(GameTooltip.lines, "\n")
check(tip:find(ns.L.TIP_RUN .. " = 100%", 1, true), "tooltip run speed")
check(tip:find(ns.L.TIP_FLY .. " = 200%", 1, true), "tooltip flight speed")
check(tip:find(ns.L.TIP_SWIM .. " = 67%", 1, true), "tooltip swim speed")
frame.scripts.OnLeave(frame)
ns.Set("showTooltip", false)
GameTooltip.lines = {}
frame.scripts.OnEnter(frame)
check(#GameTooltip.lines == 0, "no tooltip when the option is off")
frame.scripts.OnLeave(frame)
ns.Set("showTooltip", true)

-- Locked: clicks pass through, hovering still works
ns.Set("locked", true)
check(frame.click == false and frame.motion == true, "locked frame: hover yes, clicks no")
ns.Set("showTooltip", false)
check(frame.mouse == false, "locked frame without tooltip ignores the mouse")
ns.Set("showTooltip", true)
ns.Set("locked", false)
check(frame.click == true, "unlocked frame takes clicks")

-- Combat on a client with secret values
SECRET = true
SPEED = 14; MOVING = true; tick()
check(frame.fontString.text == "200%", "secret speed shown, got " .. tostring(frame.fontString.text))
check(frame.alpha == 1, "secret + moving: full opacity")
MOVING = false; tick()
check(frame.alpha == 0.7, "secret + still: dims via IsPlayerMoving")
frame.scripts.OnEnter(frame)
tip = table.concat(GameTooltip.lines, "\n")
check(tip:find(ns.L.TIP_FLY .. " = 200", 1, true), "tooltip with secret values")
frame.scripts.OnLeave(frame)
SECRET, MOVING = false, true

-- Commands
SlashCmdList.SPEEDMETER("rate 5")
check(db.rate ~= 5, "bad rate refused")
SlashCmdList.SPEEDMETER("rate 0.25")
check(db.rate == 0.25, "rate set")
SlashCmdList.SPEEDMETER("fade")
check(db.fadeStationary == false, "fade command toggles")
SlashCmdList.SPEEDMETER("tooltip")
check(db.showTooltip == false, "tooltip command toggles")

-- Translations
local expected = { enUS = "Swim", esMX = "Nadando", esES = "Nadando", ptBR = "Nadando", deDE = "Swim" }
check(ns.L.MODE_SWIM == expected[LOCALE], "locale text, got " .. ns.L.MODE_SWIM)
check(ns.L.MODE_GROUND ~= "MODE_GROUND", "no raw keys")
