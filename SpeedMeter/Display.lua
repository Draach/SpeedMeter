-- The on-screen speed frame and the update timer.
local _, ns = ...

local Display = {}
ns.Display = Display

local FADE_SECONDS = 0.4

local frame, text, bg, ticker
local moving = true   -- last known state; unknown counts as moving
local hovered = false
local targetAlpha

local function savePosition()
    local point, _, relPoint, x, y = frame:GetPoint(1)
    ns.db.point = { point, relPoint, math.floor(x + 0.5), math.floor(y + 0.5) }
end

local function applyPosition()
    local p = ns.db.point
    frame:ClearAllPoints()
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
end

-- Unlocked: the frame takes clicks (to drag it). Locked: clicks pass
-- through, but hovering still shows the tooltip where the client allows it.
local function applyMouse()
    local db = ns.db
    if not db.locked then
        frame:EnableMouse(true)
        return
    end
    if db.showTooltip and frame.SetMouseClickEnabled and frame.SetMouseMotionEnabled then
        frame:EnableMouse(true)
        frame:SetMouseClickEnabled(false)
        frame:SetMouseMotionEnabled(true)
    else
        frame:EnableMouse(false)
    end
end

local function applyAlpha()
    local alpha = 1
    if ns.db.fadeStationary and not moving and not hovered then
        alpha = ns.db.fadeAlpha
    end
    if alpha == targetAlpha then return end
    targetAlpha = alpha
    if UIFrameFadeIn and frame:IsShown() then
        local from = frame:GetAlpha()
        if alpha > from then
            UIFrameFadeIn(frame, FADE_SECONDS * (alpha - from), from, alpha)
        else
            UIFrameFadeOut(frame, FADE_SECONDS * (from - alpha), from, alpha)
        end
    else
        frame:SetAlpha(alpha)
    end
end

local function applyStyle()
    local db = ns.db
    local fontPath = GameFontNormal:GetFont()
    text:SetFont(fontPath, db.fontSize, "OUTLINE")
    text:SetTextColor(db.color[1], db.color[2], db.color[3])
    text:ClearAllPoints()
    text:SetPoint(db.align, frame, db.align, db.align == "LEFT" and 4 or db.align == "RIGHT" and -4 or 0, 0)
    text:SetJustifyH(db.align)
    frame:SetSize(db.fontSize * 8, db.fontSize + 8)
    bg:SetShown(db.background)
    applyMouse()
    frame:SetShown(db.shown)
    targetAlpha = nil
    applyAlpha()
end

local function update()
    local speed, secret, mode = ns.Speed.Read()
    if secret then
        if frame:IsShown() and not ns.Format.WriteSecret(text, speed, mode) then
            text:SetText("---%" .. ns.Format.Suffix(mode))
        end
        ns.Broker.Update(nil, speed, mode)
    else
        local s = ns.Format.Plain(speed, mode)
        if frame:IsShown() then text:SetText(s) end
        ns.Broker.Update(s)
    end

    local state = ns.Speed.IsMoving(speed, secret)
    moving = state ~= false
    applyAlpha()
end

local function restartTicker()
    if ticker then ticker:Cancel() end
    ticker = C_Timer.NewTicker(ns.db.rate, update)
end

function Display.ResetPosition()
    ns.db.point = { unpack(ns.defaults.point) }
    applyPosition()
end

-- The tooltip brings the frame back to full opacity while hovered.
function Display.SetHovered(isHovered)
    hovered = isHovered
    applyAlpha()
end

function Display.Init()
    frame = CreateFrame("Frame", "SpeedMeterFrame", UIParent)
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        if not ns.db.locked then self:StartMoving() end
    end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        savePosition()
    end)
    ns.Tooltip.Attach(frame)

    bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.6)

    text = frame:CreateFontString(nil, "OVERLAY")

    applyPosition()
    applyStyle()
    restartTicker()
    update()

    ns.OnChange(function(key)
        if key == "rate" then
            restartTicker()
        elseif key == "point" then
            applyPosition()
        else
            applyStyle()
            update()
        end
    end)
end
