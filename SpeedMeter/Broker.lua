-- Optional LibDataBroker feed (Titan Panel, ChocolateBar, ElvUI...).
-- No library is bundled: it is used only if another addon loaded it.
local _, ns = ...

local Broker = {}
ns.Broker = Broker

local dataObject

function Broker.Init()
    local ldb = LibStub and LibStub("LibDataBroker-1.1", true)
    if not ldb then return end
    dataObject = ldb:NewDataObject("SpeedMeter", {
        type = "data source",
        label = "Speed",
        text = "0%",
        icon = "Interface\\Icons\\Ability_Rogue_Sprint",
        OnClick = function()
            if ns.Options then ns.Options.Open() end
        end,
        OnTooltipShow = function(tip)
            ns.Tooltip.Fill(tip, false)
        end,
    })
end

-- plain: finished text when the reading is readable.
-- speed/mode: a secret reading (combat on clients with secret values).
function Broker.Update(plain, speed, mode)
    if not dataObject then return end
    if plain then
        dataObject.text = plain
    elseif ns.db.ldbSafeCombat then
        dataObject.text = "---%"
    else
        -- Tainted text: some panel addons choke on it, hence the opt-in.
        local pct = ns.Format.SecretPercent(speed)
        local ok, s = pcall(string.format, "%s%%%s", pct, ns.Format.Suffix(mode))
        dataObject.text = ok and s or "---%"
    end
end
