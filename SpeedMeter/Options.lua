-- Settings panel in the game's AddOns options.
local _, ns = ...

local Options = {}
ns.Options = Options

local L = ns.L
local panel, category
local refreshers = {}

local function onRefresh(fn)
    refreshers[#refreshers + 1] = fn
end

local function checkbox(parent, label, key, y)
    local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", 16, y)
    local fs = cb:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    fs:SetPoint("LEFT", cb, "RIGHT", 4, 0)
    fs:SetText(label)
    cb:SetScript("OnClick", function(self)
        ns.Set(key, self:GetChecked() and true or false)
    end)
    onRefresh(function() cb:SetChecked(ns.db[key]) end)
    return cb
end

local function slider(parent, label, key, minV, maxV, step, fmt, y)
    local title = parent:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    title:SetPoint("TOPLEFT", 20, y)

    local s = CreateFrame("Slider", nil, parent)
    s:SetPoint("TOPLEFT", 20, y - 18)
    s:SetSize(220, 16)
    s:SetOrientation("HORIZONTAL")
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    s:SetObeyStepOnDrag(true)
    s:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local track = s:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT", 0, 0)
    track:SetPoint("RIGHT", 0, 0)
    track:SetHeight(6)
    track:SetColorTexture(0.25, 0.25, 0.25, 1)

    local function setTitle(v)
        title:SetText(("%s: " .. fmt):format(label, v))
    end
    s:SetScript("OnValueChanged", function(_, v, userInput)
        v = math.floor(v / step + 0.5) * step
        setTitle(v)
        if userInput then ns.Set(key, v) end
    end)
    onRefresh(function()
        s:SetValue(ns.db[key])
        setTitle(ns.db[key])
    end)
end

local function button(parent, label, width, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetText(label)
    b:SetScript("OnClick", onClick)
    return b
end

local function openColorPicker()
    local c = ns.db.color
    local previous = { c[1], c[2], c[3] }
    local function apply()
        local r, g, b = ColorPickerFrame:GetColorRGB()
        ns.Set("color", { r, g, b })
    end
    local function cancel()
        ns.Set("color", previous)
    end
    if ColorPickerFrame.SetupColorPickerAndShow then
        ColorPickerFrame:SetupColorPickerAndShow({
            r = c[1], g = c[2], b = c[3],
            swatchFunc = apply,
            cancelFunc = cancel,
        })
    else
        ColorPickerFrame.func = apply
        ColorPickerFrame.cancelFunc = cancel
        ColorPickerFrame.hasOpacity = false
        ColorPickerFrame:SetColorRGB(c[1], c[2], c[3])
        ColorPickerFrame:Hide()
        ColorPickerFrame:Show()
    end
end

local function build()
    panel = CreateFrame("Frame")
    panel.name = L.OPT_TITLE

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L.OPT_TITLE)
    local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    sub:SetText(L.OPT_SUBTITLE)

    checkbox(panel, L.OPT_SHOWN, "shown", -60)
    checkbox(panel, L.OPT_LOCKED, "locked", -88)
    checkbox(panel, L.OPT_BG, "background", -116)
    checkbox(panel, L.OPT_MODE, "showMode", -144)
    checkbox(panel, L.OPT_YARDS, "showYards", -172)
    checkbox(panel, L.OPT_LDB, "ldbSafeCombat", -200)
    checkbox(panel, L.OPT_TOOLTIP, "showTooltip", -228)
    checkbox(panel, L.OPT_FADE, "fadeStationary", -256)

    slider(panel, L.OPT_FONT, "fontSize", 8, 40, 1, "%d", -296)
    slider(panel, L.OPT_RATE, "rate", ns.MIN_RATE, ns.MAX_RATE, 0.05, "%.2f", -346)
    slider(panel, L.OPT_FADE_ALPHA, "fadeAlpha", 0.1, 1, 0.05, "%.2f", -396)

    local alignTitle = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    alignTitle:SetPoint("TOPLEFT", 20, -446)
    alignTitle:SetText(L.OPT_ALIGN)
    local prev
    for _, a in ipairs({ { "LEFT", L.OPT_LEFT }, { "CENTER", L.OPT_CENTER }, { "RIGHT", L.OPT_RIGHT } }) do
        local b = button(panel, a[2], 90, function() ns.Set("align", a[1]) end)
        if prev then
            b:SetPoint("LEFT", prev, "RIGHT", 6, 0)
        else
            b:SetPoint("TOPLEFT", 20, -464)
        end
        prev = b
    end

    local colorBtn = button(panel, L.OPT_COLOR, 140, openColorPicker)
    colorBtn:SetPoint("TOPLEFT", 20, -502)
    local swatch = panel:CreateTexture(nil, "ARTWORK")
    swatch:SetSize(18, 18)
    swatch:SetPoint("LEFT", colorBtn, "RIGHT", 8, 0)
    onRefresh(function()
        local c = ns.db.color
        swatch:SetColorTexture(c[1], c[2], c[3])
    end)

    local resetBtn = button(panel, L.OPT_RESET, 160, function() ns.Display.ResetPosition() end)
    resetBtn:SetPoint("LEFT", swatch, "RIGHT", 16, 0)

    panel:SetScript("OnShow", Options.Refresh)
    ns.OnChange(function()
        if panel:IsShown() then Options.Refresh() end
    end)

    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(panel, L.OPT_TITLE)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end

function Options.Refresh()
    for i = 1, #refreshers do refreshers[i]() end
end

function Options.Init()
    local ok, err = pcall(build)
    if not ok then ns.Print("options panel unavailable: %s", tostring(err)) end
end

function Options.Open()
    if InCombatLockdown() then return end
    if category and Settings.OpenToCategory then
        Settings.OpenToCategory(category:GetID())
    elseif panel and InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
