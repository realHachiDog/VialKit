-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Data\ClassPresets.lua
-- Factual WoW: Forever (16001) Leveling (1-60), Budget, Pre-BiS, Raid BiS & Resistance kits for all 9 classes x 27 specs

local _, VK = ...

-- Role mapping for every class + spec index (1..3)
local SPEC_ROLE = {
    WARRIOR = { "melee_str",     "melee_str",     "tank"          },
    PALADIN = { "healer",        "tank",          "melee_str"     },
    HUNTER  = { "ranged_phys",   "ranged_phys",   "ranged_phys"   },
    ROGUE   = { "melee_agi",     "melee_agi",     "melee_agi"     },
    PRIEST  = { "healer",        "healer",        "caster_shadow" },
    SHAMAN  = { "caster_nature", "melee_str",     "healer"        },
    MAGE    = { "caster_arcane", "caster_fire",   "caster_frost"  },
    WARLOCK = { "caster_shadow", "caster_shadow", "caster_fire"   },
    DRUID   = { "caster_nature", "melee_agi",     "healer"        },
}

-- Dynamic level-tiered pools (complete Lv 1-60 WoW: Forever curves)
local LEVEL_POOLS = {
    hp_pot          = { 118, 858, 929, 1710, 3928, 13446 },
    mana_pot        = { 2455, 3385, 3827, 6149, 13443, 13444 },
    pot_rage        = { 5631, 5633, 13442 },
    pot_stoneshield = { 4623, 13455 },
    bandage         = { 1251, 2581, 3531, 6451, 8545, 14530 },
    tea_heal        = { 249865, 249866, 249867, 249868, 249869, 249870 },
    drink_spirit    = { 249872, 249873, 249874, 249875, 249876 },
    food_str        = { 2681, 2687, 2685, 250074, 250065, 250071, 238637 },
    food_agi        = { 2680, 3662, 1017, 3728, 18045, 250072, 238638 },
    food_cast       = { 21072, 274971, 13931, 13935 },
    food_tank       = { 6888, 250080, 3665, 12215, 12218, 250068, 21023 },
    elix_str        = { 2454, 3391, 250349, 9206, 250351 },
    elix_agi        = { 2457, 3390, 8949, 9187, 13452 },
    elix_armor      = { 5997, 3389, 8951, 13445, 250329 },
    elix_hp         = { 2458, 3825, 250334, 250335 },
    elix_cast       = { 247754, 250342, 9155, 13454 },
    elix_int        = { 3383, 250353, 9179, 250337 },
    elix_heal       = { 250330, 250331, 250332, 250333 },
    elix_mp5        = { 250339, 250340, 20007, 250341 },
    pot_spell       = { 250932, 250933, 250934, 250935, 250936, 250937 },
    pot_frenzy      = { 250938, 250939, 250940, 250941, 250942, 250943 },
    pot_mend        = { 250944, 250945, 250946, 250947, 250948, 250949 },
    sharp           = { 2862, 2863, 2871, 7964, 12404, 18262 },
    weight          = { 3239, 3240, 3241, 7965, 12643 },
    oil_mana        = { 20745, 20747, 20748 },
    oil_wiz         = { 20744, 20746, 20750, 20749 },
    poison_instant  = { 6947, 6949, 6950, 8926, 8927, 8928 },
    poison_deadly   = { 2892, 2893, 8984, 8985, 20844 },
}

local function PickForLevel(pool, level)
    local best = nil
    for i = 1, #pool do
        local id = pool[i]
        local meta = VK.ITEMS[id]
        if meta and level >= (meta.minLvl or 1) then
            best = id
        end
    end
    return best
end

-- Role endgame presets (budget / prebis / raid) verified for WoW: Forever (16001)
local ROLE_PRESETS = {
    melee_str = {
        budget = { 9206, 9187, 13446, 250071, 12404, 14530 },
        prebis = { 250351, 13452, 250350, 250943, 13446, 20452, 12404, 14530 },
        raid   = { 13510, 274274, 250351, 13452, 246948, 250943, 13446, 238637, 18262, 10646, 14530 },
    },
    melee_agi = {
        budget = { 9187, 250334, 13446, 250072, 12404, 14530 },
        prebis = { 13452, 250350, 250943, 13446, 13928, 12404, 14530 },
        raid   = { 13510, 274273, 13452, 250350, 246948, 250943, 13446, 238638, 18262, 10646, 14530 },
    },
    tank = {
        budget = { 13445, 250334, 13446, 250068, 21151, 12404, 14530 },
        prebis = { 250329, 13452, 13455, 13446, 21023, 21151, 3387, 14530 },
        raid   = { 13510, 274275, 250329, 250335, 13452, 13455, 13446, 21023, 21151, 18262, 3387, 5634, 14530 },
    },
    ranged_phys = {
        budget = { 9187, 13443, 13446, 250072, 14530 },
        prebis = { 13452, 250328, 250943, 13444, 13928, 14530 },
        raid   = { 13510, 274273, 13452, 250328, 250943, 13444, 13446, 238638, 10646, 14530 },
    },
    caster_shadow = {
        budget = { 9155, 9179, 13443, 13931, 249876, 20750, 14530 },
        prebis = { 13454, 9264, 250337, 250937, 13444, 13935, 249876, 20749, 14530 },
        raid   = { 13512, 13454, 9264, 250337, 250937, 13444, 20520, 13935, 249876, 20749, 10646, 14530 },
    },
    caster_fire = {
        budget = { 9155, 9179, 13443, 13931, 249876, 20750, 14530 },
        prebis = { 13454, 6373, 250337, 250937, 13444, 13935, 249876, 20749, 14530 },
        raid   = { 13512, 13454, 6373, 250337, 250937, 13444, 20520, 13935, 249876, 20749, 10646, 14530 },
    },
    caster_frost = {
        budget = { 9155, 9179, 13443, 13931, 249876, 20750, 14530 },
        prebis = { 13454, 17708, 250337, 250937, 13444, 13935, 249876, 20749, 14530 },
        raid   = { 13512, 13454, 17708, 250337, 250937, 13444, 20520, 13935, 249876, 20749, 10646, 14530 },
    },
    caster_arcane = {
        budget = { 9155, 9179, 13443, 13931, 249876, 20750, 14530 },
        prebis = { 13454, 250337, 20007, 250937, 13444, 13935, 249876, 20749, 14530 },
        raid   = { 13512, 13454, 250337, 250341, 250937, 13444, 20520, 13935, 249876, 20749, 10646, 14530 },
    },
    caster_nature = {
        budget = { 9155, 9179, 13443, 13931, 249876, 20750, 14530 },
        prebis = { 13454, 250343, 250337, 250937, 13444, 13935, 249876, 20749, 14530 },
        raid   = { 13512, 13454, 250343, 250337, 250937, 13444, 20520, 13935, 249876, 20749, 10646, 14530 },
    },
    healer = {
        budget = { 250332, 20007, 13443, 249870, 249876, 20747, 14530 },
        prebis = { 250333, 250341, 250949, 13444, 249870, 249876, 20748, 14530 },
        raid   = { 13511, 250333, 250341, 250338, 250949, 13444, 20520, 238639, 249876, 20748, 14530 },
    },
}

-- Resistance kit (Forever Phase 1)
local RESIST_KIT = { 13513, 13457, 13458, 13459, 13456, 13461, 5634, 3387, 13446 }

local function AddUnique(out, seen, id)
    if id and VK.ITEMS[id] and not seen[id] then
        seen[id] = true
        out[#out + 1] = id
    end
end

function VK:GetKitForProfile(classFile, specIdx, level, mode)
    local out, seen = {}, {}
    local roles = SPEC_ROLE[classFile] or SPEC_ROLE.WARRIOR
    local role = roles[specIdx] or roles[1]

    if mode == "resist" then
        for i = 1, #RESIST_KIT do AddUnique(out, seen, RESIST_KIT[i]) end
        return out
    end

    if mode == "leveling" then
        local lv = math.max(1, math.min(60, tonumber(level) or 60))
        AddUnique(out, seen, PickForLevel(LEVEL_POOLS.hp_pot, lv))
        AddUnique(out, seen, PickForLevel(LEVEL_POOLS.bandage, lv))

        if classFile ~= "WARRIOR" and classFile ~= "ROGUE" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.mana_pot, lv))
        end

        if role == "melee_str" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_str, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.food_str, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.sharp, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.weight, lv))
            if classFile == "WARRIOR" then
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_rage, lv))
            end
        elseif role == "melee_agi" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.food_agi, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.sharp, lv))
            if classFile == "ROGUE" then
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.poison_instant, lv))
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.poison_deadly, lv))
                AddUnique(out, seen, 7676)
            end
        elseif role == "ranged_phys" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.food_agi, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.drink_spirit, lv))
        elseif role == "tank" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_armor, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_hp, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_stoneshield, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.food_tank, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.sharp, lv))
            if classFile == "WARRIOR" or classFile == "DRUID" then
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_rage, lv))
            end
        elseif role == "healer" then
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_heal, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_mend, lv))
            if lv >= 55 then
                AddUnique(out, seen, 238639)
            else
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.tea_heal, lv))
            end
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.drink_spirit, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.oil_mana, lv))
        else
            -- Caster DPS (Warlock, Mage, Shadow Priest, Ele Shaman, Balance Druid)
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_cast, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_int, lv))
            if classFile ~= "WARLOCK" then
                AddUnique(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            end
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.pot_spell, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.food_cast, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.drink_spirit, lv))
            AddUnique(out, seen, PickForLevel(LEVEL_POOLS.oil_wiz, lv))
        end
        return out
    end

    -- Budget / Pre-BiS / Raid BiS
    local roleSet = ROLE_PRESETS[role] or ROLE_PRESETS.melee_str
    local list = roleSet[mode] or roleSet.raid
    for i = 1, #list do AddUnique(out, seen, list[i]) end

    -- Class-specific signature consumables
    if classFile == "WARRIOR" and mode ~= "budget" then
        AddUnique(out, seen, 13442)
    end
    if classFile == "WARRIOR" and mode == "raid" then
        AddUnique(out, seen, 12643)
    end
    if classFile == "ROGUE" then
        AddUnique(out, seen, 8928)
        AddUnique(out, seen, 20844)
        AddUnique(out, seen, 7676)
    end
    if classFile == "PALADIN" and (role == "tank" or role == "melee_str") and mode == "raid" then
        AddUnique(out, seen, 21546) -- Elixir of Holy Power (+40 Holy SP)
    end
    if (classFile == "WARLOCK" or classFile == "PRIEST") and role == "caster_shadow" and mode == "raid" then
        AddUnique(out, seen, 12662)
    end
    return out
end
