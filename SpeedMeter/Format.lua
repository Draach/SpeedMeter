-- Turns a speed reading into text. Handles secret values, on which the
-- client forbids arithmetic: AbbreviateNumbers does the division for us.
local _, ns = ...

local Format = {}
ns.Format = Format

local floor = math.floor

function Format.Suffix(mode)
    if not ns.db.showMode then return "" end
    return " " .. ns.L[mode]
end

-- Plain (non-secret) speed: full text with optional yards per second.
function Format.Plain(speed, mode)
    -- Floored, like the combat path, so both show the same number.
    local pct = floor(speed / ns.BASE_SPEED * 100 + 1e-4)
    local text = ("%d%%"):format(pct)
    if ns.db.showYards then
        text = text .. (" (%.1f %s)"):format(speed, ns.L.YARDS)
    end
    return text .. Format.Suffix(mode)
end

-- Breakpoint table that makes AbbreviateNumbers return speed / 7 * 100.
local percentOptions

-- Returns the percent as a (secret) string, or nil if the client refuses.
function Format.SecretPercent(speed)
    if not AbbreviateNumbers then return nil end
    percentOptions = percentOptions or {
        breakpointData = {
            {
                breakpoint = 0,
                abbreviation = "",
                -- The client floors value / divisor; shrinking the divisor
                -- a hair keeps 14 / 0.07 from landing on 199.999.
                significandDivisor = ns.BASE_SPEED / 100 * (1 - 1e-6),
                fractionDivisor = 1,
            },
        },
    }
    local ok, text = pcall(AbbreviateNumbers, speed, percentOptions)
    if ok then return text end
    return nil
end

-- Writes a secret reading into a font string. Returns false on failure.
function Format.WriteSecret(fontString, speed, mode)
    -- No comparison on pctText: comparing a secret string raises an error.
    -- A nil result simply makes SetFormattedText fail inside the pcall.
    local pctText = Format.SecretPercent(speed)
    return (pcall(fontString.SetFormattedText, fontString, "%s%%%s", pctText, Format.Suffix(mode)))
end
