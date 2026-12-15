-- Tooltip with the current speed and the potential run, swim and flight
-- speeds. Shared by the on-screen frame and the data broker feed.
local _, ns = ...

local Tooltip = {}
ns.Tooltip = Tooltip

local L = ns.L

-- Adds one "label ... 123%" line. Secret values go through AbbreviateNumbers;
-- if the client refuses, the value shows as ---%.
local function addSpeedLine(tip, label, speed)
    if not ns.Speed.IsSecret(speed) then
        local pct = math.floor(speed / ns.BASE_SPEED * 100 + 1e-4)
        tip:AddDoubleLine(label, ("%d%%  |cff999999(%.1f %s)|r"):format(pct, speed, L.YARDS), 1, 0.82, 0, 1, 1, 1)
        return
    end
    local pctText = ns.Format.SecretPercent(speed)
    local ok = pcall(tip.AddDoubleLine, tip, label, pctText, 1, 0.82, 0, 1, 1, 1)
    if not ok then tip:AddDoubleLine(label, "---%", 1, 0.82, 0, 1, 1, 1) end
end

function Tooltip.Fill(tip, fromFrame)
    tip:AddLine("SpeedMeter")
    local speed, _, mode = ns.Speed.Read()
    addSpeedLine(tip, L.TIP_CURRENT .. " (" .. L[mode] .. ")", speed)

    local run, flight, swim = ns.Speed.Potentials()
    tip:AddLine(" ")
    addSpeedLine(tip, L.TIP_RUN, run)
    addSpeedLine(tip, L.TIP_SWIM, swim)
    addSpeedLine(tip, L.TIP_FLY, flight)

    tip:AddLine(" ")
    if fromFrame and not ns.db.locked then
        tip:AddLine(L.TIP_DRAG, 0.6, 0.6, 0.6, true)
    end
    tip:AddLine(L.TIP_CONFIG, 0.6, 0.6, 0.6, true)
end

-- Hooks the tooltip onto a frame; it is skipped when the option is off.
function Tooltip.Attach(frame)
    frame:SetScript("OnEnter", function(self)
        if not ns.db.showTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        Tooltip.Fill(GameTooltip, true)
        GameTooltip:Show()
        if ns.Display then ns.Display.SetHovered(true) end
    end)
    frame:SetScript("OnLeave", function()
        GameTooltip:Hide()
        if ns.Display then ns.Display.SetHovered(false) end
    end)
end
