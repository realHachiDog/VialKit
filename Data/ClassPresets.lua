-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Data\ClassPresets.lua
-- Verified against all 25 Wowhead WoW: Forever (Patch 1.60.1, Phase 1) class/spec guides
-- Conflict-free slot design: index 1 is always the recommended BiS pick; indices 2..N are non-stacking alternatives

local _, VK = ...

-- Role mapping for every class + spec index (1..3) — 19 distinct WoW: Forever (1.60.1) profiles
local SPEC_ROLE = {
    WARRIOR = { "melee_str",      "melee_str",      "tank_phys"      },
    PALADIN = { "healer_int",     "tank_paladin",   "hybrid_ret"     },
    HUNTER  = { "hunter_ranged",  "hunter_ranged",  "hunter_surv"    },
    ROGUE   = { "melee_rogue",    "melee_rogue",    "melee_rogue"    },
    PRIEST  = { "healer_spirit",  "healer_spirit",  "caster_shadow"  },
    SHAMAN  = { "caster_ele",     "hybrid_enh",     "healer_spirit"  },
    MAGE    = { "caster_arcane",  "caster_fire",    "caster_frost"   },
    WARLOCK = { "warlock_aff",    "warlock_hybrid", "warlock_hybrid" },
    DRUID   = { "caster_balance", "melee_feral",    "healer_spirit"  },
}

-- Dynamic level-tiered pools (complete Lv 1-60 WoW: Forever Phase 1 curves)
local LEVEL_POOLS = {
    hp_pot           = { 118, 858, 929, 1710, 3928, 13446 },
    mana_pot         = { 2455, 3385, 3827, 6149, 13443, 13444 },
    pot_rage         = { 5631, 5633, 13442 },
    pot_stoneshield  = { 4623, 13455 },
    bandage          = { 1251, 2581, 3531, 6451, 8545, 14530 },
    tea_heal         = { 249865, 249866, 249867, 249868, 249869, 249870 },
    drink_spirit     = { 249872, 249873, 249874, 249875, 249876 },
    food_str         = { 2681, 2687, 2685, 250074, 250065, 250071 },
    food_agi         = { 2680, 3662, 1017, 3728, 18045, 250072 },
    food_cast        = { 21072, 274971, 13931, 13935 },
    food_int         = { 18254, 250067 },
    food_tank        = { 6888, 250080, 3665, 12215, 12218, 250068 },
    elix_str         = { 2454, 3391, 250349, 9206, 12451 },
    elix_agi         = { 2457, 3390, 8949, 9187, 13452 },
    elix_armor       = { 5997, 3389, 8951, 13445, 250329 },
    elix_hp          = { 2458, 3825, 250334, 250335 },
    elix_cast        = { 247754, 250342, 9155, 13454 },
    elix_int         = { 3383, 250353, 9179, 250337 },
    elix_heal        = { 250330, 250331, 250332, 250333 },
    elix_mp5         = { 250339, 250340, 20007, 250341 },
    pot_spell        = { 250932, 250933, 250934, 250935, 250936, 250937 },
    pot_frenzy       = { 250938, 250939, 250940, 250941, 250942, 250943 },
    pot_mend         = { 250944, 250945, 250946, 250947, 250948, 250949 },
    sharp            = { 2862, 2863, 2871, 7964, 12404, 18262 },
    weight           = { 3239, 3240, 3241, 7965, 12643 },
    oil_mana         = { 20745, 20747 },
    oil_wiz          = { 20744, 20746, 20750 },
    poison_instant   = { 6947, 6949, 6950, 8926, 8927, 8928 },
    poison_deadly    = { 2892, 2893, 8984, 8985, 20844 },
    mage_fam         = { 275069, 277483, 277493 },
    mage_imbue_arc   = { 277494, 277502 },
    mage_imbue_fire  = { 277497, 277500 },
    mage_imbue_frost = { 277496, 277501 },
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

-- Packs non-nil IDs densely into a sequential array (avoids Lua 5.1 `#` holes)
local function BuildPair(a, b, c)
    local t = {}
    if a then t[#t + 1] = a end
    if b then t[#t + 1] = b end
    if c then t[#t + 1] = c end
    return t
end

-- Role endgame presets (budget / prebis / raid) verified against Wowhead 1.60.1 Phase 1 guides
-- Entries are either a single itemId or { primaryBiS, alt1, alt2, ... } for non-stacking options
local ROLE_PRESETS = {
    melee_str = {
        budget = { 9206, 9187, 250335, 13446, { 250071, 20452, 250070 }, { 12404, 12643 }, 14530 },
        prebis = { { 13452, 250351 }, { 9206, 12451 }, { 246948, 12820 }, { 250329, 250335 }, 250943, 13446, { 20452, 250071, 250070 }, { 21151, 21114 }, { 12404, 12643 }, 14530 },
        raid   = { { 274274, 274275, 13510 }, { 13452, 250351 }, { 12451, 9206 }, { 12460, 12820, 246948 }, { 250329, 250335 }, 250943, 13446, { 20452, 250071, 250070 }, { 21151, 18269, 21114 }, 12217, { 18262, 12404, 12643 }, 10646, 14530 },
    },
    tank_phys = {
        budget = { 13445, 250334, 13446, 250068, { 21151, 21114, 20709 }, { 12404, 12643 }, 14530 },
        prebis = { { 250329, 250335 }, 13452, { 9206, 12451 }, 13455, 13446, { 250068, 21023 }, { 21151, 18269, 21114 }, 3387, { 12404, 12643 }, 14530 },
        raid   = { { 13510, 274275, 13513 }, { 250329, 250335 }, 13452, { 12451, 9206 }, { 12460, 12820, 246948 }, 9088, 20004, 13455, 13446, { 250068, 21023, 250071 }, { 21151, 18269, 21114 }, 12217, { 18262, 12404, 12643 }, 3387, 5634, 14530 },
    },
    tank_paladin = {
        budget = { 13445, 250334, 9155, 20007, 13443, 13446, 250068, { 21151, 21114, 20709 }, 14530 },
        prebis = { { 250329, 250335 }, 13454, 21546, 13452, 20007, 13455, 13444, 13446, { 250068, 13935 }, { 21151, 18269, 21114 }, { 3829, 3824, 20750 }, 14530 },
        raid   = { { 13510, 13512, 274275 }, { 250329, 250335 }, 13454, 21546, 13452, { 12451, 9206 }, 250341, 9088, 13455, 250937, 13444, { 20520, 12662 }, { 250068, 13935, 13933 }, { 21151, 18269, 21114 }, 12217, { 3829, 3824, 20750 }, 14530 },
    },
    hybrid_ret = {
        budget = { 9155, 9206, 9187, 250335, 13443, 13931, { 3824, 20750 }, 14530 },
        prebis = { 13454, 21546, 13452, { 9206, 12451 }, { 246948, 12820 }, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, { 21151, 21114 }, 12217, { 3824, 20750 }, 14530 },
        raid   = { { 13512, 274274 }, 21546, 13454, 13452, { 12451, 9206 }, { 12460, 12820, 246948 }, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, { 21151, 18269, 21114 }, 12217, { 3824, 20750 }, 14530 },
    },
    hybrid_enh = {
        budget = { 9155, 9206, 9187, 20007, 250335, 13443, { 18254, 250067 }, { 12404, 12643 }, 14530 },
        prebis = { 13452, { 9206, 12451 }, 13454, 250343, 6373, { 246948, 12820 }, 20007, { 250329, 250335 }, 13444, { 250067, 250066, 13935 }, { 21151, 21114 }, 12217, { 12404, 12643 }, 14530 },
        raid   = { { 13512, 274275 }, 13452, { 12451, 9206 }, 13454, 250343, 6373, 9264, { 12460, 12820, 246948 }, 250341, { 250329, 250335 }, 13444, { 20520, 12662 }, { 250067, 250066, 13935 }, { 21151, 18269, 21114 }, 12217, { 18262, 12404, 12643 }, 14530 },
    },
    melee_rogue = {
        budget = { 9187, 9206, 250335, 13446, { 250072, 250069 }, 12404, 8928, { 20844, 8985 }, 7676, 14530 },
        prebis = { 13452, { 9206, 12451 }, { 246948, 12820 }, { 250329, 250335 }, 250943, 13446, { 250072, 250069, 13934 }, { 21151, 21114 }, 12404, 8928, { 20844, 8985 }, 7676, 14530 },
        raid   = { { 274275, 274274, 13510 }, 13452, { 12451, 9206 }, { 12460, 12820, 246948 }, { 250329, 250335 }, 250943, 13446, { 250072, 250069, 13934, 13932 }, { 21151, 18269, 21114 }, 12217, { 18262, 12404, 12643 }, 8928, { 20844, 8985 }, 7676, 10646, 14530 },
    },
    melee_feral = {
        budget = { 9187, 9206, 250335, 13446, { 250072, 250069 }, { 12643, 12404 }, 7676, 14530 },
        prebis = { 13452, { 9206, 12451 }, { 246948, 12820 }, 20007, { 250329, 250335 }, 13442, 13444, 7676, { 250072, 250069, 250071 }, { 18284, 21151 }, { 12643, 12404, 3829 }, 14530 },
        raid   = { { 13510, 274275, 274274 }, 13452, { 12451, 9206 }, { 12460, 12820, 246948 }, 250341, { 250329, 250335 }, 9088, 13442, 13444, { 20520, 12662 }, 7676, { 250072, 250069, 250071, 250068 }, { 18284, 21151, 18269 }, 12217, { 12643, 12404, 3829 }, 14530 },
    },
    hunter_ranged = {
        budget = { 9187, 20007, 250335, 13443, 13446, { 250072, 250069 }, 20747, 14530 },
        prebis = { 13452, { 246948, 12820 }, 20007, 250335, 250943, 13444, { 250072, 250069 }, { 21151, 21114 }, 20747, 14530 },
        raid   = { { 274274, 13511 }, 13452, { 12460, 12820, 246948 }, 250341, 250335, 250943, 13444, { 20520, 12662 }, { 250072, 250069 }, { 21151, 18269, 21114 }, 20747, 10646, 14530 },
    },
    hunter_surv = {
        budget = { 9187, 9206, 20007, 250335, 13443, 13446, { 250072, 250069 }, 12404, 14530 },
        prebis = { 13452, { 9206, 12451 }, { 246948, 12820 }, 20007, 250335, 250943, 13444, { 250072, 250069 }, { 21151, 21114 }, { 12404, 20747 }, 14530 },
        raid   = { { 274274, 274275, 13511 }, 13452, { 9206, 12451 }, { 12460, 12820, 246948 }, 250341, 250335, 250943, 13444, { 20520, 12662 }, { 250072, 250069 }, { 21151, 18269, 21114 }, 12217, { 18262, 12404, 20747 }, 10646, 14530 },
    },
    warlock_aff = {
        budget = { 9155, 9264, 250335, 13443, { 13931, 13935 }, 20750, 14530 },
        prebis = { 13454, 9264, { 250337, 250348, 250338, 13452, 250351 }, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, { 21151, 21114 }, 20750, 14530 },
        raid   = { { 13512, 13510, 13513 }, 13454, 9264, { 250337, 250348, 250338, 13452, 250351 }, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, { 21151, 18269, 21114 }, 20750, 10646, 14530 },
    },
    warlock_hybrid = {
        budget = { 9155, 9264, 6373, 250335, 13443, { 13931, 13935 }, 20750, 14530 },
        prebis = { 13454, 9264, 6373, { 250337, 250348, 250338, 13452, 250351 }, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, { 21151, 21114 }, 20750, 14530 },
        raid   = { { 13512, 13510, 13513 }, 13454, 9264, 6373, { 250337, 250348, 250338, 13452, 250351 }, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, { 21151, 18269, 21114 }, 20750, 10646, 14530 },
    },
    caster_arcane = {
        budget = { 9155, 20007, 250335, 13443, { 13931, 13935 }, 20750, 277502, 277493, 14530 },
        prebis = { 13454, 6373, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, 20750, 277502, 277493, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 6373, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, 20750, 277502, 277493, 10646, 14530 },
    },
    caster_fire = {
        budget = { 9155, 6373, 20007, 250335, 13443, { 13931, 13935 }, 20750, 277500, 277493, 14530 },
        prebis = { 13454, 6373, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, 20750, 277500, 277493, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 6373, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, 20750, 277500, 277493, 10646, 14530 },
    },
    caster_frost = {
        budget = { 9155, 17708, 20007, 250335, 13443, { 13931, 13935 }, 20750, 277501, 277493, 14530 },
        prebis = { 13454, 17708, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, 20750, 277501, 277493, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 17708, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, 20750, 277501, 277493, 10646, 14530 },
    },
    caster_shadow = {
        budget = { 9155, 9264, 20007, 250335, 13443, { 13931, 13935 }, 20750, 14530 },
        prebis = { 13454, 9264, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, { 21151, 21114 }, 20750, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 9264, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, { 21151, 21114 }, 20750, 10646, 14530 },
    },
    caster_ele = {
        budget = { 9155, 6373, 20007, 250335, 13443, { 13931, 13935 }, 20750, 14530 },
        prebis = { 13454, 250343, 6373, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933 }, { 21151, 21114 }, 20750, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 250343, 6373, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933 }, { 21151, 21114 }, 20750, 10646, 14530 },
    },
    caster_balance = {
        budget = { 9155, 20007, 250335, 13443, { 13931, 13935 }, 20750, 14530 },
        prebis = { 13454, 250343, { 250337, 250348, 250338, 13452, 250351 }, 20007, { 250329, 250335 }, 250937, 13444, { 13935, 13933, 250066 }, { 21151, 21114 }, 20750, 14530 },
        raid   = { { 13512, 274273, 274276 }, 13454, 250343, { 250337, 250348, 250338, 13452, 250351 }, 250341, { 250329, 250335 }, 250937, 13444, { 20520, 12662 }, { 13935, 13933, 250066 }, { 21151, 21114 }, 20750, 10646, 14530 },
    },
    healer_spirit = {
        budget = { 250332, 20007, 250335, 13443, { 249870, 249876 }, 20747, 14530 },
        prebis = { 250333, 250341, { 250348, 250338, 250337 }, { 250329, 250335 }, 13444, { 249870, 249876 }, { 18284, 21151 }, { 20747, 20750 }, 14530 },
        raid   = { { 13511, 274274, 274276 }, 250333, 250341, { 250348, 250338, 250337 }, { 250329, 250335 }, 20004, 13444, { 20520, 12662 }, { 249870, 249876 }, { 18284, 21151, 18269 }, { 20747, 20750 }, 14530 },
    },
    healer_int = {
        budget = { 250332, 20007, 250335, 13443, { 249870, 250067 }, 20747, 14530 },
        prebis = { 250333, 250341, { 250337, 250348, 250338 }, { 250329, 250335 }, 13444, { 249870, 250067 }, { 21151, 21114 }, { 20747, 20750 }, 14530 },
        raid   = { { 13511, 274274, 274276 }, 250333, 250341, { 250337, 250348, 250338 }, { 250329, 250335 }, 13444, { 20520, 12662 }, { 249870, 250067 }, { 21151, 18269, 21114 }, { 20747, 20750 }, 14530 },
    },
}

-- Resistance kit (Forever Phase 1 — includes Greater Holy Protection Potion)
local RESIST_KIT = { 13513, 13457, 13458, 13459, 13456, 13461, 13460, 5634, 3387, 13446 }

local function CanUseItem(id)
    local meta = VK.ITEMS[id]
    if not meta then return false end
    if meta.reqProf then
        local viewingOwnChar = (not VK.overrideClass) or (VK.overrideClass == VK.GetPlayerClassFile())
        if viewingOwnChar then
            local rank = (VK.professions and VK.professions[meta.reqProf]) or 0
            if rank < (meta.reqRank or 1) then
                return false
            end
        end
    end
    return true
end

local function AddSlot(out, seen, entry)
    if entry == nil then return end
    local alts = {}
    local localSeen = {}
    if type(entry) == "table" then
        for i = 1, #entry do
            local id = entry[i]
            if id and CanUseItem(id) and not localSeen[id] then
                localSeen[id] = true
                alts[#alts + 1] = id
            end
        end
    elseif CanUseItem(entry) then
        alts[1] = entry
    end
    if #alts == 0 then return end
    local key = VK.MakeSlotKey(alts)
    if seen[key] or seen[alts[1]] then return end
    seen[key] = true
    seen[alts[1]] = true
    local firstMeta = VK.ITEMS[alts[1]]
    out[#out + 1] = {
        key   = key,
        alts  = alts,
        stack = (firstMeta and firstMeta.stack) or "",
    }
end

function VK:GetKitSlotsForProfile(classFile, specIdx, level, mode)
    local out, seen = {}, {}
    local roles = SPEC_ROLE[classFile] or SPEC_ROLE.WARRIOR
    local role = roles[specIdx] or roles[1]

    if mode == "resist" then
        for i = 1, #RESIST_KIT do AddSlot(out, seen, RESIST_KIT[i]) end
        return out
    end

    if mode == "leveling" then
        local lv = math.max(1, math.min(60, tonumber(level) or 60))
        AddSlot(out, seen, PickForLevel(LEVEL_POOLS.hp_pot, lv))
        AddSlot(out, seen, PickForLevel(LEVEL_POOLS.bandage, lv))

        if classFile ~= "WARRIOR" and classFile ~= "ROGUE" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.mana_pot, lv))
        end

        -- Universal Health Elixir for solo leveling (does NOT stack with Priest PW:F)
        local isTank55 = (role == "tank_phys" or role == "tank_paladin") and lv >= 55
        if not isTank55 then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_hp, lv))
        end

        if role == "melee_str" then
            if lv >= 55 then
                AddSlot(out, seen, { 13452, 250351 })
                AddSlot(out, seen, { 12451, 9206 })
                AddSlot(out, seen, { 12460, 12820, 246948 })
            else
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_str, lv))
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_str, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.sharp, lv), PickForLevel(LEVEL_POOLS.weight, lv)))
            if classFile == "WARRIOR" then
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_rage, lv))
            end
        elseif role == "tank_phys" then
            if lv >= 55 then
                AddSlot(out, seen, { 250329, 250335 })
                AddSlot(out, seen, { 12451, 9206 })
            else
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_armor, lv))
            end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_stoneshield, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_tank, lv))
            if lv >= 25 then AddSlot(out, seen, 12217) end
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.sharp, lv), PickForLevel(LEVEL_POOLS.weight, lv)))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_rage, lv))
        elseif role == "tank_paladin" then
            if lv >= 55 then
                AddSlot(out, seen, { 250329, 250335 })
            else
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_armor, lv))
            end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_cast, lv))
            if lv >= 40 then AddSlot(out, seen, 21546) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_stoneshield, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_tank, lv))
            if lv >= 25 then AddSlot(out, seen, 12217) end
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.oil_wiz, lv), lv >= 30 and 3829 or nil, lv >= 24 and 3824 or nil))
        elseif role == "hybrid_ret" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_cast, lv))
            if lv >= 40 then AddSlot(out, seen, 21546) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_str, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_spell, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.food_cast, lv), PickForLevel(LEVEL_POOLS.food_str, lv)))
            if lv >= 25 then AddSlot(out, seen, 12217) end
            AddSlot(out, seen, BuildPair(lv >= 24 and 3824 or nil, PickForLevel(LEVEL_POOLS.oil_wiz, lv), PickForLevel(LEVEL_POOLS.sharp, lv)))
        elseif role == "hybrid_enh" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_cast, lv))
            if lv >= 55 then AddSlot(out, seen, 250343) elseif lv >= 18 then AddSlot(out, seen, 6373) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_str, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.food_int, lv), PickForLevel(LEVEL_POOLS.food_cast, lv), PickForLevel(LEVEL_POOLS.food_str, lv)))
            if lv >= 25 then AddSlot(out, seen, 12217) end
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.sharp, lv), PickForLevel(LEVEL_POOLS.weight, lv)))
        elseif role == "melee_rogue" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            if lv >= 55 then AddSlot(out, seen, { 12451, 9206 }) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_agi, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.sharp, lv), PickForLevel(LEVEL_POOLS.weight, lv)))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.poison_instant, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.poison_deadly, lv))
            AddSlot(out, seen, 7676)
        elseif role == "melee_feral" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            if lv >= 55 then AddSlot(out, seen, { 12451, 9206 }) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_rage, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_agi, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.weight, lv), PickForLevel(LEVEL_POOLS.sharp, lv)))
        elseif role == "hunter_ranged" or role == "hunter_surv" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_agi, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_frenzy, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.food_agi, lv))
            if role == "hunter_surv" then
                AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.sharp, lv), PickForLevel(LEVEL_POOLS.oil_mana, lv)))
            else
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.oil_mana, lv))
            end
        elseif role == "healer_spirit" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_heal, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            if lv >= 55 then AddSlot(out, seen, { 250348, 250338, 250337 }) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_mend, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.tea_heal, lv), PickForLevel(LEVEL_POOLS.drink_spirit, lv)))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.oil_mana, lv))
        elseif role == "healer_int" then
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_heal, lv))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            if lv >= 55 then AddSlot(out, seen, { 250337, 250348, 250338 }) end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_mend, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.tea_heal, lv), PickForLevel(LEVEL_POOLS.food_int, lv)))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.oil_mana, lv))
        else
            -- Caster DPS (Warlock, Mage, Shadow Priest, Elemental Shaman, Balance Druid)
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_cast, lv))
            if (role == "warlock_aff" or role == "warlock_hybrid" or role == "caster_shadow") and lv >= 40 then
                AddSlot(out, seen, 9264)
            end
            if (role == "warlock_hybrid" or role == "caster_fire" or role == "caster_arcane" or role == "caster_ele") and lv >= 18 then
                AddSlot(out, seen, 6373)
            end
            if role == "caster_frost" and lv >= 28 then
                AddSlot(out, seen, 17708)
            end
            if (role == "caster_ele" or role == "caster_balance") and lv >= 55 then
                AddSlot(out, seen, 250343)
            end
            if lv >= 55 then
                AddSlot(out, seen, { 250337, 250348, 250338, 13452, 250351 })
            else
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_int, lv))
            end
            if classFile ~= "WARLOCK" then
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.elix_mp5, lv))
            end
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.pot_spell, lv))
            AddSlot(out, seen, BuildPair(PickForLevel(LEVEL_POOLS.food_cast, lv), PickForLevel(LEVEL_POOLS.food_int, lv)))
            AddSlot(out, seen, PickForLevel(LEVEL_POOLS.oil_wiz, lv))
            if classFile == "MAGE" then
                if role == "caster_arcane" then
                    AddSlot(out, seen, PickForLevel(LEVEL_POOLS.mage_imbue_arc, lv))
                elseif role == "caster_fire" then
                    AddSlot(out, seen, PickForLevel(LEVEL_POOLS.mage_imbue_fire, lv))
                else
                    AddSlot(out, seen, PickForLevel(LEVEL_POOLS.mage_imbue_frost, lv))
                end
                AddSlot(out, seen, PickForLevel(LEVEL_POOLS.mage_fam, lv))
            end
        end

        -- Stackable Alcohol slot for ALL roles (stacks with Well Fed food, elixirs & raid buffs!)
        if (role == "healer_spirit" or role == "melee_feral") and lv >= 45 then
            AddSlot(out, seen, { 18284, 21151, 21114 })
        else
            AddSlot(out, seen, { 21151, 21114, 20709 })
        end
        return out
    end

    -- Budget / Pre-BiS / Raid BiS
    local roleSet = ROLE_PRESETS[role] or ROLE_PRESETS.melee_str
    local list = roleSet[mode] or roleSet.raid
    for i = 1, #list do AddSlot(out, seen, list[i]) end

    -- Warrior Mighty Rage Potion signature for Pre-BiS & Raid BiS
    if classFile == "WARRIOR" and mode ~= "budget" then
        AddSlot(out, seen, 13442)
    end
    return out
end

-- Backwards-compatible flat list of currently active item IDs (used by AuctionBridge badge)
function VK:GetKitForProfile(classFile, specIdx, level, mode)
    local slots = self:GetKitSlotsForProfile(classFile, specIdx, level, mode)
    local out = {}
    for i = 1, #slots do
        local activeId = self:GetActiveSlotItem(slots[i])
        if activeId then
            out[#out + 1] = activeId
        end
    end
    return out
end
