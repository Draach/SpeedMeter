-- Adapter over the game's movement APIs. Nothing else calls them.
local _, ns = ...

local Speed = {}
ns.Speed = Speed

local issecret = issecretvalue or function() return false end
Speed.IsSecret = issecret

-- Returns forward speed while gliding (skyriding), or nil.
local function glidingSpeed()
    if not (C_PlayerInfo and C_PlayerInfo.GetGlidingInfo) then return nil end
    local ok, isGliding, _, forwardSpeed = pcall(C_PlayerInfo.GetGlidingInfo)
    if not ok or issecret(isGliding) or not isGliding then return nil end
    return forwardSpeed
end

local function unitSpeed(unit)
    local ok, current = pcall(GetUnitSpeed, unit)
    if ok then return current end
    return 0
end

local function inVehicle()
    return UnitInVehicle and UnitInVehicle("player") and UnitExists("vehicle")
end

-- Reading: speed (yards per second, may be a secret value in combat),
-- secret (true when no math can be done on it) and mode (locale key).
function Speed.Read()
    local speed, mode

    local glide = glidingSpeed()
    if glide then
        speed, mode = glide, "MODE_GLIDE"
    elseif inVehicle() then
        speed, mode = unitSpeed("vehicle"), "MODE_VEHICLE"
    else
        speed = unitSpeed("player")
        if UnitOnTaxi and UnitOnTaxi("player") then
            mode = "MODE_TAXI"
        elseif IsSwimming and IsSwimming() then
            mode = "MODE_SWIM"
        elseif IsFlying and IsFlying() then
            mode = "MODE_FLY"
        else
            mode = "MODE_GROUND"
        end
    end

    return speed or 0, issecret(speed), mode
end

-- The player's potential speeds, moving or not: run, flight, swim
-- (yards per second; each may be secret in combat).
function Speed.Potentials()
    local ok, _, run, flight, swim = pcall(GetUnitSpeed, "player")
    if not ok then return 0, 0, 0 end
    return run or 0, flight or 0, swim or 0
end

-- true / false when known, nil when the client hides it (secret values).
function Speed.IsMoving(speed, secret)
    if not secret then return speed > 0 end
    if not IsPlayerMoving then return nil end
    local ok, moving = pcall(IsPlayerMoving)
    if not ok or issecret(moving) then return nil end
    return moving and true or false
end
