-- Translation registry. Each language file calls ns.RegisterLocale.
-- Missing keys fall back to English, then to the key itself.
local _, ns = ...

local tables = {}
local client = GetLocale and GetLocale() or "enUS"
local aliases = { esES = "esMX" }

function ns.RegisterLocale(code, strings)
    tables[code] = strings
end

ns.L = setmetatable({}, {
    __index = function(_, key)
        local active = tables[client] or tables[aliases[client]]
        local en = tables.enUS or {}
        return (active and active[key]) or en[key] or key
    end,
})
