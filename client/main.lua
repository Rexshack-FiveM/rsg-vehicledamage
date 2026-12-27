-- Crash damage for the vehicle this player drives. The driver's game controls the vehicle, so what is changed here is passed on to the others.
local S, T, P = Config.Stall, Config.Tyres, Config.Pull
local WINDOW, SETTLE, REST = 150, 250, 600 -- ms: how far back the speed is compared, how long an impact may last, pause between two
local PULL = 'rsg_steerpull'

local skip, models = {}, {}
for _, class in ipairs(Config.NoClasses) do skip[class] = true end
for name, share in pairs(Config.Models) do models[joaat(name)] = share end

local stalled -- { veh, till }

local function clamp(n, low, high) return math.max(low, math.min(high, n)) end
local function between(range) return range[1] + math.random() * (range[2] - range[1]) end

-- The value at x on a list of { x, y } points.
local function curve(points, x)
    if x <= points[1][1] then return points[1][2] end
    for i = 2, #points do
        local a, b = points[i - 1], points[i]
        if x <= b[1] then return a[2] + (b[2] - a[2]) * (x - a[1]) / (b[1] - a[1]) end
    end
    return points[#points][2]
end

local function notify(key, kind)
    if Config.Notify then exports['rsg-core']:Notify({ description = L(key), type = kind, icon = 'car' }) end
end

local function isBike(veh) return GetVehicleClass(veh) == 8 end

-- True when the engine is behind the middle of the car.
local function rearEngine(veh)
    local bone = GetEntityBoneIndexByName(veh, 'engine')
    return bone ~= -1 and GetOffsetFromEntityGivenWorldCoords(veh, GetWorldPositionOfEntityBone(veh, bone)).y < -0.3
end

local function toughness(veh)
    local share = models[GetEntityModel(veh)] or Config.Classes[GetVehicleClass(veh)] or 1.0
    local armour = GetVehicleMod(veh, 16) + 1 -- -1: none fitted
    return share * math.max(0.0, 1.0 - Config.ArmourPerLevel * armour)
end

---------------------------------------------------------------- the engine stops and starts again
local function stall(veh, seconds)
    if not GetIsVehicleEngineRunning(veh) then return false end
    if stalled then
        if stalled.veh == veh then stalled.till = math.max(stalled.till, GetGameTimer() + math.floor(seconds * 1000)) end
        return false
    end
    local now = { veh = veh, till = GetGameTimer() + math.floor(seconds * 1000) }
    stalled = now
    CreateThread(function()
        local ped = PlayerPedId()
        while GetGameTimer() < now.till and DoesEntityExist(veh) and GetPedInVehicleSeat(veh, -1) == ped do
            SetVehicleEngineOn(veh, false, true, true) -- every frame, as job scripts start the engine when the driver accelerates
            Wait(0)
        end
        stalled = nil
        if not DoesEntityExist(veh) then return end
        if GetPedInVehicleSeat(veh, -1) ~= ped then return SetVehicleEngineOn(veh, false, true, false) end
        local fuel = tonumber(Entity(veh).state.fuel)
        if (fuel and fuel <= 0) or GetVehicleEngineHealth(veh) <= 0 or GetEntitySubmergedLevel(veh) > 0.5 or IsEntityDead(ped) then return end
        SetVehicleEngineOn(veh, true, false, false)
    end)
    return true
end

---------------------------------------------------------------- an impact
local function burstTyre(veh, right, front, lost)
    if not T.Enabled or lost < T.From or not GetVehicleTyresCanBurst(veh) then return false end -- bulletproof tyres stay whole
    if math.random() * 100 >= T.MaxChance * clamp((lost - T.From) / (T.Full - T.From), 0.0, 1.0) then return false end
    local wheels = isBike(veh) and { 0, 4 } or { 0, 1, 4, 5 }
    local flat = 0
    for _, w in ipairs(wheels) do if IsVehicleTyreBurst(veh, w, false) then flat = flat + 1 end end
    local wheel = (front and 0 or 4) + (right and not isBike(veh) and 1 or 0)
    if flat >= T.MaxBurst or IsVehicleTyreBurst(veh, wheel, false) then return false end
    SetVehicleTyreBurst(veh, wheel, false, 1000.0)
    return true
end

local function bendSteering(veh, right, lost)
    if not P.Enabled or lost < P.From or isBike(veh) then return false end
    local state = Entity(veh).state
    local pull = (tonumber(state[PULL]) or 0.0) + between(P.PerHit) * (right and -1 or 1) -- the game counts left as positive
    state:set(PULL, clamp(pull, -P.Max, P.Max), true)
    return true
end

-- hit: where the impact came from, seen from the car (x right, y forward). lost: km/h. before: engine health before it.
local function impact(veh, hit, lost, before)
    local size = math.sqrt(hit.x * hit.x + hit.y * hit.y)
    local x, y = 0.0, 0.0
    if size > 0.01 then x, y = hit.x / size, hit.y / size end
    local front, right = y >= 0.0, x > 0.0
    if math.abs(x) < 0.15 then right = math.random() < 0.5 end -- straight on
    local zone = math.abs(x) > 0.7 and 'side' or (front ~= rearEngine(veh) and 'engine' or 'other')
    local loss = curve(Config.Impact, lost) * Config.Zones[zone] * toughness(veh) * Config.Strength

    local health = GetVehicleEngineHealth(veh) -- what the game itself took is in here

    if Config.Dents > 0 and size > 0.01 then
        -- Dents only: engine, body and tank keep what the game made of them, because pay and prices of several jobs depend on it.
        local body, tank = GetVehicleBodyHealth(veh), GetVehiclePetrolTankHealth(veh)
        local low, high = GetModelDimensions(GetEntityModel(veh))
        local hard = clamp(lost / 100.0, 0.2, 1.0) * Config.Dents
        SetVehicleDamage(veh, x * (x > 0 and high.x or -low.x), y * (y > 0 and high.y or -low.y), 0.1, 400.0 * hard, 900.0 * hard, true)
        Wait(0)
        if not DoesEntityExist(veh) or not NetworkHasControlOfEntity(veh) then return end
        SetVehicleBodyHealth(veh, body)
        SetVehiclePetrolTankHealth(veh, tank)
    end

    -- An engine that was already below the floor (shot, burning) is left to the game.
    local floor = Config.Floor + 0.0
    if before >= floor then health = math.max(floor, math.min(health, before - loss)) end
    SetVehicleEngineHealth(veh, health)

    local tyre = burstTyre(veh, right, front, lost)
    local bent = loss > 2.0 and bendSteering(veh, right, lost) -- an engine at full health means repaired, see below
    local off = S.Enabled and lost >= S.From and stall(veh, between(S.Seconds))
    local weak = Config.Power[#Config.Power][1]
    if health < S.Below and before >= S.Below then notify('engine_critical', 'error')
    elseif off then notify('engine_stalled', 'warn')
    elseif health < weak and before >= weak then notify('engine_weak', 'warn') end
    if tyre then notify('tyre_burst', 'warn') elseif bent then notify('steering_bent', 'warn') end
end

---------------------------------------------------------------- at the wheel
local function drive(veh, ped)
    local past, open, restUntil, touched, nextCut = {}, nil, 0, -10000, nil
    local floor = Config.Floor + 0.0
    local state, checked, pull = Entity(veh).state, 0, 0.0
    SetVehicleEngineCanDegrade(veh, false) -- a damaged engine stays as it is instead of getting worse until it burns
    while DoesEntityExist(veh) and GetVehiclePedIsIn(ped, false) == veh and GetPedInVehicleSeat(veh, -1) == ped and not IsEntityDead(ped) do
        local now, v, pos = GetGameTimer(), GetEntityVelocity(veh), GetEntityCoords(veh)
        local health = GetVehicleEngineHealth(veh)
        local last = past[#past]
        if last and #(pos - last.pos) > 10.0 + #last.v * (now - last.at) / 500 then past, open = {}, nil end -- moved by a script

        local able = NetworkHasControlOfEntity(veh) and GetEntityCanBeDamaged(veh) and not IsEntityOnFire(veh)
        if HasEntityCollidedWithAnything(veh) then touched = now end

        if not able then past, open = {}, nil
        elseif open then
            local d = open.v - v
            local lost = math.sqrt(d.x * d.x + d.y * d.y + d.z * d.z * 0.25) * 3.6 -- a hard landing counts half
            if lost > open.lost then open.lost, open.hit = lost, d end
            if now - open.at >= SETTLE then
                local fwd, side, hit = open.fwd, open.side, open.hit
                local where = { x = hit.x * side.x + hit.y * side.y + hit.z * side.z, y = hit.x * fwd.x + hit.y * fwd.y + hit.z * fwd.z }
                local was, km = open.health, open.lost
                open, past, restUntil = nil, {}, now + REST
                impact(veh, where, km, was)
                health = DoesEntityExist(veh) and GetVehicleEngineHealth(veh) or health
            end
        else
            while past[1] and now - past[1].at > WINDOW do table.remove(past, 1) end
            local first = past[1]
            if first and now >= restUntil and now - touched <= WINDOW then
                local d = first.v - v
                local lost = math.sqrt(d.x * d.x + d.y * d.y + d.z * d.z * 0.25) * 3.6
                if lost >= Config.Impact[1][1] then
                    open = { v = first.v, fwd = first.fwd, side = first.side, health = first.health, at = now, lost = lost, hit = d }
                end
            end
            -- A light knock must not finish off an engine that is nearly gone either.
            if first and first.health >= floor and health < floor and now - touched <= WINDOW then
                health = floor
                SetVehicleEngineHealth(veh, floor)
            end
            local fwd, side = GetEntityForwardVector(veh), GetOffsetFromEntityInWorldCoords(veh, 1.0, 0.0, 0.0) - pos
            past[#past + 1] = { at = now, v = v, pos = pos, health = health, fwd = fwd, side = side }
        end

        if not DoesEntityExist(veh) then break end
        if now >= checked then
            checked = now + 500
            pull = tonumber(state[PULL]) or 0.0
            if pull ~= 0.0 and health >= 999.0 and GetVehicleBodyHealth(veh) >= 999.0 then -- repaired, by whichever resource
                pull = 0.0
                state:set(PULL, nil, true)
            end
        end
        local power = curve(Config.Power, health)
        if power < 1.0 then SetVehicleCheatPowerIncrease(veh, power) end -- counts for one frame
        if pull ~= 0.0 and P.Enabled and #v > 5.0 and math.abs(GetControlNormal(0, 59)) < 0.05 and IsVehicleOnAllWheels(veh) then SetVehicleSteerBias(veh, pull) end
        if S.Enabled and health < S.Below and health > 0.0 then
            nextCut = nextCut or now + math.floor(between(S.Every) * 1000)
            if now >= nextCut then
                nextCut = nil
                stall(veh, between(S.ShortSeconds))
            end
        else nextCut = nil end
        Wait(0)
    end
end

CreateThread(function()
    if Config.Strength <= 0 then return end
    while true do
        Wait(300)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and not skip[GetVehicleClass(veh)] and GetPedInVehicleSeat(veh, -1) == ped and not IsEntityDead(ped) then
            local ok, err = pcall(drive, veh, ped)
            if not ok then
                print(('^1[rsg-vehicledamage] %s^0'):format(err))
                Wait(5000)
            end
        end
    end
end)

-- 0 to 1: the engine power a vehicle has left.
exports('GetPower', function(veh)
    if not veh or veh == 0 or not DoesEntityExist(veh) then return nil end
    return Config.Strength > 0 and curve(Config.Power, GetVehicleEngineHealth(veh)) or 1.0
end)
