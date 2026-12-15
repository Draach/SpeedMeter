-- Saved settings and a tiny change-notification hub.
local ADDON, ns = ...

ns.BASE_SPEED = BASE_MOVEMENT_SPEED or 7
ns.MIN_RATE, ns.MAX_RATE = 0.05, 1.0

ns.defaults = {
    point = { "CENTER", "CENTER", 0, -150 },
    shown = true,
    locked = false,
    fontSize = 16,
    color = { 1, 0.82, 0 },
    background = false,
    align = "CENTER",
    rate = 0.1,
    showMode = false,
    showYards = false,
    ldbSafeCombat = true,
    showTooltip = true,
    fadeStationary = true,
    fadeAlpha = 0.4,
}

local listeners = {}

function ns.OnChange(fn)
    listeners[#listeners + 1] = fn
end

function ns.Set(key, value)
    ns.db[key] = value
    for i = 1, #listeners do
        listeners[i](key, value)
    end
end

function ns.Print(msg, ...)
    if select("#", ...) > 0 then msg = msg:format(...) end
    DEFAULT_CHAT_FRAME:AddMessage("|cffffd100SpeedMeter|r: " .. msg)
end

local function fillDefaults(db, defaults)
    for k, v in pairs(defaults) do
        if db[k] == nil then
            if type(v) == "table" then
                db[k] = {}
                fillDefaults(db[k], v)
            else
                db[k] = v
            end
        end
    end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= ADDON then return end
    self:UnregisterEvent("ADDON_LOADED")
    SpeedMeterDB = SpeedMeterDB or {}
    fillDefaults(SpeedMeterDB, ns.defaults)
    ns.db = SpeedMeterDB
    if ns.Display then ns.Display.Init() end
    if ns.Broker then ns.Broker.Init() end
    if ns.Options then ns.Options.Init() end
end)
