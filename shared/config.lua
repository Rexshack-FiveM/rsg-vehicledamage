Config = {}

Config.Strength = 1.0 -- all engine damage by crashes: 0.5 is half, 2.0 is double, 0 is the normal game

-- Engine health (of 1000) a frontal crash costs, by the speed lost in the impact in km/h. Values in between are worked out.
-- When the game itself takes more, its own value counts; the two are never added up.
Config.Impact = {
    { 20, 0 }, { 40, 80 }, { 60, 200 }, { 90, 420 }, { 130, 700 },
}
Config.Zones = { engine = 1.0, side = 0.6, other = 0.35 } -- share of that for the end with the engine, a side, and the other end

-- Share by vehicle class. Classes that are not listed take 1.0.
Config.Classes = {
    [9] = 0.8, [10] = 0.5, [11] = 0.6, [12] = 0.8, -- off-road, industrial, utility, vans
    [17] = 0.6, [18] = 0.6, [19] = 0.3, [20] = 0.5, -- service, emergency, military, commercial
}
Config.NoClasses = { 13, 14, 15, 16, 21 } -- left alone: bicycles, boats, helicopters, planes, trains
Config.Models = { stockade = 0.3 }        -- share for single models, instead of the class
Config.ArmourPerLevel = 0.08              -- less damage for each armour level fitted at rsg-customs (5 levels: 40%)

-- A crash never takes the engine below this, so no crash sets a car on fire or leaves the driver stranded.
-- Keep it above 0: most jobs end the shift when the engine reaches 0. Bullets, fire and explosions work as before.
Config.Floor = 150

-- Engine power by engine health. Values in between are worked out.
Config.Power = { { 150, 0.4 }, { 400, 0.75 }, { 700, 1.0 } }

Config.Stall = {
    Enabled = true,
    From = 40,              -- km/h lost in an impact that stops the engine
    Seconds = { 2, 5 },     -- how long; it starts again by itself
    Below = 300,            -- engine health below which it also cuts out now and then
    Every = { 30, 75 },     -- seconds between two of those
    ShortSeconds = { 1, 3 },
}

Config.Tyres = {
    Enabled = true,
    From = 45, Full = 110,  -- km/h lost: no chance at From, MaxChance at Full
    MaxChance = 60,         -- percent, for the tyre nearest to the impact
    MaxBurst = 2,           -- crashes burst no more once this many are flat
}

-- Bent steering: the car drifts to one side while the driver does not steer.
Config.Pull = {
    Enabled = true,
    From = 35,              -- km/h lost in an impact
    PerHit = { 0.006, 0.014 },
    Max = 0.03,             -- 1.0 is the steering wheel fully turned
}

Config.Dents = 1.0          -- extra visible dents at the place of the impact (0 for none)

Config.Notify = true        -- tell the driver what broke
