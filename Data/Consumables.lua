-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Data\Consumables.lua
-- Verified WoW: Forever (16001) factual consumable metadata, stacking slots & crafting reagents
-- Every level requirement, stat effect, stacking rule, and reagent list verified against WoW: Forever (16001)

local _, VK = ...

-- Profession skillLineIDs: 171=Alchemy, 185=Cooking, 129=First Aid, 164=Blacksmithing, 333=Enchanting, 202=Engineering
VK.ITEMS = {
    -- ========================================================================
    -- FLASKS (WoW: Forever Hyjal Natural Flasks + Classic reduced-cost flasks)
    -- Only 1 active Flask at a time; stacks with Elixirs in WoW: Forever
    -- ========================================================================
    [274273] = { cat = "flask", stack = "Flask", minLvl = 55, goal = 2, note = "+30 Stam, +2% Hit • 2h (Hyjal)",                 prof = 171, mats = { {248822,1}, {248821,12}, {13464,9}, {18256,1} } },
    [274274] = { cat = "flask", stack = "Flask", minLvl = 55, goal = 2, note = "+30 Stam, +2% Crit • 2h (Hyjal)",                prof = 171, mats = { {248822,1}, {248821,18}, {13465,6}, {18256,1} } },
    [274275] = { cat = "flask", stack = "Flask", minLvl = 55, goal = 2, note = "+30 Stam, -2% Dodge/Parry • 2h (Hyjal)",         prof = 171, mats = { {248822,1}, {248823,12}, {13463,9}, {18256,1} } },
    [274276] = { cat = "flask", stack = "Flask", minLvl = 55, goal = 2, note = "+30 Stam, +2% Haste • 2h (Hyjal)",               prof = 171, mats = { {248822,1}, {248823,18}, {13467,6}, {18256,1} } },
    [13510]  = { cat = "flask", stack = "Flask", minLvl = 50, goal = 2, note = "+1200 Max Health • 2h",                          prof = 171, mats = { {8846,20}, {13423,6}, {13468,1}, {8925,1} } },
    [13511]  = { cat = "flask", stack = "Flask", minLvl = 50, goal = 2, note = "+2000 Max Mana • 2h",                            prof = 171, mats = { {13463,20}, {13467,6}, {13468,1}, {8925,1} } },
    [13512]  = { cat = "flask", stack = "Flask", minLvl = 50, goal = 2, note = "+150 Spell Power • 2h",                          prof = 171, mats = { {13463,20}, {13465,6}, {13468,1}, {8925,1} } },
    [13513]  = { cat = "flask", stack = "Flask", minLvl = 50, goal = 2, note = "+25 All Resist • 2h",                            prof = 171, mats = { {13467,20}, {13465,6}, {13468,1}, {8925,1} } },

    -- ========================================================================
    -- ELIXIRS (Complete 1-60 WoW: Forever curves; 1 per unique stat/effect)
    -- ========================================================================
    -- Strength
    [2454]   = { cat = "elixir", stack = "Str Elixir",     minLvl = 1,  maxLvl = 19, goal = 5, note = "+4 Strength • 1h",                       prof = 171, mats = { {2449,1}, {765,1}, {3371,1} } },
    [3391]   = { cat = "elixir", stack = "Str Elixir",     minLvl = 20, maxLvl = 44, goal = 5, note = "+8 Strength • 1h",                       prof = 171, mats = { {2449,1}, {3356,1}, {3372,1} } },
    [250349] = { cat = "elixir", stack = "Str Elixir",     minLvl = 45, maxLvl = 47, goal = 5, note = "+10 Strength • 1h",                      prof = 171, mats = { {3355,3}, {3821,1}, {3372,1} } },
    [9206]   = { cat = "elixir", stack = "Str Elixir",     minLvl = 48, maxLvl = 54, goal = 5, note = "+25 Strength • 1h",                      prof = 171, mats = { {8838,1}, {8846,1}, {8925,1} } },
    [12451]  = { cat = "elixir", stack = "Str Elixir",     minLvl = 55, goal = 5, note = "+30 Strength • 30m (Winterspring)",                 prof = nil, mats = {} },
    [250351] = { cat = "elixir", stack = "2% Crit Elixir", minLvl = 55, goal = 5, note = "+25 Strength, +2% Crit • 1h",                     prof = 171, mats = { {8846,2}, {8839,1}, {8925,1} } },
    -- Agility
    [2457]   = { cat = "elixir", stack = "Agi Elixir",     minLvl = 2,  maxLvl = 17, goal = 5, note = "+4 Agility • 1h",                        prof = 171, mats = { {2452,1}, {765,1}, {3371,1} } },
    [3390]   = { cat = "elixir", stack = "Agi Elixir",     minLvl = 18, maxLvl = 26, goal = 5, note = "+8 Agility • 1h",                        prof = 171, mats = { {3355,1}, {2452,1}, {3372,1} } },
    [8949]   = { cat = "elixir", stack = "Agi Elixir",     minLvl = 27, maxLvl = 37, goal = 5, note = "+15 Agility • 1h",                       prof = 171, mats = { {3820,1}, {3821,1}, {3372,1} } },
    [9187]   = { cat = "elixir", stack = "Agi Elixir",     minLvl = 38, maxLvl = 45, goal = 5, note = "+25 Agility • 1h",                       prof = 171, mats = { {8838,1}, {3821,1}, {8925,1} } },
    [13452]  = { cat = "elixir", stack = "2% Crit Elixir", minLvl = 46, goal = 5, note = "+25 Agility, +2% Crit • 1h",                      prof = 171, mats = { {13465,2}, {13466,2}, {8925,1} } },
    -- Hybrid / Attack Power
    [250350] = { cat = "elixir", stack = "Str/Agi Elixir", minLvl = 55, goal = 5, note = "+18 Strength, +18 Agility • 1h",                  prof = 171, mats = { {8846,2}, {8845,1}, {8925,1} } },
    [250328] = { cat = "elixir", stack = "Agi Elixir",     minLvl = 55, goal = 5, note = "+25 Intellect, +25 Agility • 1h",                 prof = 171, mats = { {13463,3}, {8846,1}, {8925,1} } },
    [246948] = { cat = "elixir", stack = "AP Elixir",      minLvl = 45, goal = 5, note = "+35 Attack Power • 30m",                          prof = 171, mats = { {3819,4}, {8846,1}, {3372,1} } },
    [12820]  = { cat = "elixir", stack = "AP Elixir",      minLvl = 45, goal = 5, note = "+35 Attack Power • 20m (Farmable)",               prof = nil, mats = {} },
    [12460]  = { cat = "elixir", stack = "AP Elixir",      minLvl = 55, goal = 5, note = "+40 Attack Power • 10m (Winterspring)",           prof = nil, mats = {} },
    -- Armor / Health (flat HP stacks with Priest Power Word: Fortitude!)
    [5997]   = { cat = "elixir", stack = "Armor Elixir",   minLvl = 1,  maxLvl = 15, goal = 5, note = "+50 Armor • 1h",                         prof = 171, mats = { {765,1}, {2447,1}, {3371,1} } },
    [3389]   = { cat = "elixir", stack = "Armor Elixir",   minLvl = 16, maxLvl = 28, goal = 5, note = "+150 Armor • 1h",                        prof = 171, mats = { {3355,1}, {3820,1}, {3372,1} } },
    [8951]   = { cat = "elixir", stack = "Armor Elixir",   minLvl = 29, maxLvl = 42, goal = 5, note = "+250 Armor • 1h",                        prof = 171, mats = { {3355,1}, {3821,1}, {3372,1} } },
    [13445]  = { cat = "elixir", stack = "Armor Elixir",   minLvl = 43, maxLvl = 54, goal = 5, note = "+450 Armor • 1h",                        prof = 171, mats = { {13423,2}, {8838,1}, {8925,1} } },
    [250329] = { cat = "elixir", stack = "Armor + HP",     minLvl = 55, goal = 5, note = "+500 Armor, +400 Health • 1h",                    prof = 171, mats = { {13464,2}, {8838,2}, {8925,1} } },
    [2458]   = { cat = "elixir", stack = "Health Elixir",  minLvl = 2,  maxLvl = 24, goal = 5, note = "+27 Health • 1h (No PW:F)",                prof = 171, mats = { {2449,2}, {2447,1}, {3371,1} } },
    [3825]   = { cat = "elixir", stack = "Health Elixir",  minLvl = 25, maxLvl = 44, goal = 5, note = "+120 Health • 1h (No PW:F)",               prof = 171, mats = { {3355,1}, {3821,1}, {3372,1} } },
    [250334] = { cat = "elixir", stack = "Health Elixir",  minLvl = 45, maxLvl = 54, goal = 5, note = "+200 Health • 1h (No PW:F)",               prof = 171, mats = { {3821,4}, {3372,1} } },
    [250335] = { cat = "elixir", stack = "Health Elixir",  minLvl = 55, goal = 5, note = "+400 Health • 1h (No PW:F)",                        prof = 171, mats = { {8838,3}, {8925,1} } },
    [9088]   = { cat = "elixir", stack = "Enemy Debuff",   minLvl = 38, goal = 5, note = "+8 Phys Dmg Taken Debuff • 30m",                    prof = 171, mats = { {8836,1}, {8839,1}, {8925,1} } },
    [20004]  = { cat = "elixir", stack = "HP5 Elixir",     minLvl = 53, goal = 5, note = "+20 Health Regen (HP5) • 1h",                       prof = 171, mats = { {8846,1}, {13466,2}, {8925,1} } },
    -- Spell & School Power (school SP stacks with general Spell Power)
    [247754] = { cat = "elixir", stack = "Spell Power",    minLvl = 1,  maxLvl = 24, goal = 5, note = "+5 Spell Power • 1h",                    prof = 171, mats = { {2447,1}, {3371,1} } },
    [250342] = { cat = "elixir", stack = "Spell Power",    minLvl = 25, maxLvl = 36, goal = 5, note = "+15 Spell Power • 1h",                   prof = 171, mats = { {3356,4}, {3372,1} } },
    [9155]   = { cat = "elixir", stack = "Spell Power",    minLvl = 37, maxLvl = 46, goal = 5, note = "+20 Spell Power • 1h",                   prof = 171, mats = { {8839,1}, {3821,1}, {8925,1} } },
    [13454]  = { cat = "elixir", stack = "Spell Power",    minLvl = 47, goal = 5, note = "+35 Spell Power • 1h",                            prof = 171, mats = { {13463,2}, {13465,1}, {8925,1} } },
    [9264]   = { cat = "elixir", stack = "School SP",      minLvl = 40, goal = 5, note = "+40 Shadow Spell Power • 1h",                     prof = 171, mats = { {8845,2}, {8925,1} } },
    [6373]   = { cat = "elixir", stack = "School SP",      minLvl = 18, goal = 5, note = "+10 Fire Spell Power • 1h",                       prof = 171, mats = { {6371,2}, {3356,1}, {3372,1} } },
    [17708]  = { cat = "elixir", stack = "School SP",      minLvl = 28, goal = 5, note = "+15 Frost Spell Power • 1h",                      prof = 171, mats = { {3819,2}, {3358,1}, {3372,1} } },
    [250343] = { cat = "elixir", stack = "School SP",      minLvl = 55, goal = 5, note = "+40 Nature Spell Power • 1h",                     prof = 171, mats = { {13464,3}, {8838,1}, {8925,1} } },
    [21546]  = { cat = "elixir", stack = "School SP",      minLvl = 40, goal = 5, note = "+40 Holy Spell Power • 1h",                       prof = 171, mats = { {6371,3}, {4625,3}, {8925,1} } },
    -- Intellect & Spirit
    [3383]   = { cat = "elixir", stack = "Int Elixir",     minLvl = 10, maxLvl = 24, goal = 5, note = "+3 Intellect • 1h",                      prof = 171, mats = { {785,1}, {2450,2}, {3371,1} } },
    [250353] = { cat = "elixir", stack = "Int Elixir",     minLvl = 25, maxLvl = 36, goal = 5, note = "+6 Intellect • 1h",                      prof = 171, mats = { {3356,3}, {3372,1} } },
    [9179]   = { cat = "elixir", stack = "Int Elixir",     minLvl = 37, maxLvl = 54, goal = 5, note = "+25 Intellect • 1h",                     prof = 171, mats = { {8839,1}, {3358,1}, {8925,1} } },
    [250337] = { cat = "elixir", stack = "2% Crit Elixir", minLvl = 55, goal = 5, note = "+25 Int, +2% Crit • 1h (Int vs AI)",              prof = 171, mats = { {13463,3}, {13465,2}, {8925,1} } },
    [250338] = { cat = "elixir", stack = "2% Crit Elixir", minLvl = 55, goal = 5, note = "+25 Spi, +2% Crit • 1h (Sages, Spi vs DS)",       prof = 171, mats = { {13463,3}, {13464,2}, {8925,1} } },
    [250348] = { cat = "elixir", stack = "2% Crit Elixir", minLvl = 55, goal = 5, note = "+25 Spi, +2% Crit • 1h (Whale, Spi vs DS)",       prof = 171, mats = { {13463,2}, {8846,1}, {8925,1} } },
    -- Healer & MP5
    [250330] = { cat = "elixir", stack = "Healing Elixir", minLvl = 5,  maxLvl = 24, goal = 5, note = "+10 Healing Power • 1h",                 prof = 171, mats = { {785,2}, {2453,1}, {3371,1} } },
    [250331] = { cat = "elixir", stack = "Healing Elixir", minLvl = 25, maxLvl = 44, goal = 5, note = "+20 Healing Power • 1h",                 prof = 171, mats = { {3356,2}, {3357,2}, {3372,1} } },
    [250332] = { cat = "elixir", stack = "Healing Elixir", minLvl = 45, maxLvl = 54, goal = 5, note = "+30 Healing Power • 1h",                 prof = 171, mats = { {3819,2}, {4625,2}, {3372,1} } },
    [250333] = { cat = "elixir", stack = "Healing Elixir", minLvl = 55, goal = 5, note = "+40 Healing Power • 1h",                          prof = 171, mats = { {8836,2}, {8831,1}, {8925,1} } },
    [250339] = { cat = "elixir", stack = "MP5 Elixir",     minLvl = 5,  maxLvl = 24, goal = 5, note = "+3 Mana Regen (MP5) • 1h",               prof = 171, mats = { {785,2}, {3371,1} } },
    [250340] = { cat = "elixir", stack = "MP5 Elixir",     minLvl = 25, maxLvl = 39, goal = 5, note = "+6 Mana Regen (MP5) • 1h",               prof = 171, mats = { {3356,3}, {3371,1} } },
    [20007]  = { cat = "elixir", stack = "MP5 Elixir",     minLvl = 40, maxLvl = 54, goal = 5, note = "+12 Mana Regen (MP5) • 1h",              prof = 171, mats = { {13463,1}, {13466,2}, {8925,1} } },
    [250341] = { cat = "elixir", stack = "MP5 Elixir",     minLvl = 55, goal = 5, note = "+20 Mana Regen (MP5) • 1h",                       prof = 171, mats = { {8839,2}, {8836,1}, {8925,1} } },

    -- ========================================================================
    -- POTIONS (Healing, Mana, Rage, Stoneshield, Forever Burst Potions)
    -- ========================================================================
    [118]    = { cat = "potion", stack = "Potion CD", minLvl = 1,  maxLvl = 2,  goal = 10, note = "70-90 Health • 2m CD (First Aid)",       prof = 129, mats = { {3371,1}, {2678,1}, {2447,1} } },
    [858]    = { cat = "potion", stack = "Potion CD", minLvl = 3,  maxLvl = 11, goal = 10, note = "140-180 Health • 2m CD (First Aid)",     prof = 129, mats = { {3371,1}, {2678,2}, {2450,1} } },
    [929]    = { cat = "potion", stack = "Potion CD", minLvl = 12, maxLvl = 20, goal = 10, note = "280-360 Health • 2m CD (First Aid)",     prof = 129, mats = { {3372,1}, {2692,1}, {2453,1} } },
    [1710]   = { cat = "potion", stack = "Potion CD", minLvl = 21, maxLvl = 34, goal = 10, note = "455-585 Health • 2m CD (First Aid)",     prof = 129, mats = { {3372,1}, {2692,3}, {3357,1} } },
    [3928]   = { cat = "potion", stack = "Potion CD", minLvl = 35, maxLvl = 44, goal = 10, note = "700-900 Health • 2m CD (First Aid)",     prof = 129, mats = { {8925,1}, {3713,1}, {8838,1} } },
    [13446]  = { cat = "potion", stack = "Potion CD", minLvl = 45, goal = 10, note = "1050-1750 Health • 2m CD (First Aid)",                 prof = 129, mats = { {8925,1}, {3713,3}, {13464,1} } },

    [2455]   = { cat = "potion", stack = "Potion CD", minLvl = 5,  maxLvl = 13, goal = 10, note = "140-180 Mana • 2m CD",                   prof = 171, mats = { {785,1}, {2447,1}, {3371,1} } },
    [3385]   = { cat = "potion", stack = "Potion CD", minLvl = 14, maxLvl = 21, goal = 10, note = "280-360 Mana • 2m CD",                   prof = 171, mats = { {785,1}, {3820,1}, {3371,1} } },
    [3827]   = { cat = "potion", stack = "Potion CD", minLvl = 22, maxLvl = 30, goal = 10, note = "455-585 Mana • 2m CD",                   prof = 171, mats = { {3820,1}, {3356,1}, {3372,1} } },
    [6149]   = { cat = "potion", stack = "Potion CD", minLvl = 31, maxLvl = 40, goal = 10, note = "700-900 Mana • 2m CD",                   prof = 171, mats = { {3358,1}, {3821,1}, {3372,1} } },
    [13443]  = { cat = "potion", stack = "Potion CD", minLvl = 41, maxLvl = 48, goal = 10, note = "900-1500 Mana • 2m CD",                  prof = 171, mats = { {8838,1}, {8839,1}, {8925,1} } },
    [13444]  = { cat = "potion", stack = "Potion CD", minLvl = 49, goal = 10, note = "1350-2250 Mana • 2m CD",                               prof = 171, mats = { {13463,2}, {13467,1}, {8925,1} } },

    [5631]   = { cat = "potion", stack = "Potion CD", minLvl = 4,  maxLvl = 24, goal = 10, note = "20-40 Rage • Warrior",                   prof = 171, mats = { {5635,1}, {2450,1}, {3371,1} } },
    [5633]   = { cat = "potion", stack = "Potion CD", minLvl = 25, maxLvl = 45, goal = 10, note = "30-60 Rage • Warrior",                   prof = 171, mats = { {5637,1}, {3356,1}, {3372,1} } },
    [13442]  = { cat = "potion", stack = "Potion CD", minLvl = 46, goal = 10, note = "45-75 Rage, +60 Str • 20s",                            prof = 171, mats = { {8846,2}, {8925,1} } },
    [4623]   = { cat = "potion", stack = "Potion CD", minLvl = 33, maxLvl = 45, goal = 5,  note = "+1000 Armor • Tank",                     prof = 171, mats = { {3858,1}, {3821,1}, {3372,1} } },
    [13455]  = { cat = "potion", stack = "Potion CD", minLvl = 46, goal = 5,  note = "+2000 Armor • 2m (Tank)",                              prof = 171, mats = { {13423,3}, {10620,1}, {8925,1} } },
    [5634]   = { cat = "potion", stack = "Potion CD", minLvl = 20, goal = 5,  note = "Stun & Movement Immune • 30s",                         prof = 171, mats = { {6370,2}, {3820,1}, {3372,1} } },
    [3387]   = { cat = "potion", stack = "Potion CD", minLvl = 45, goal = 5,  note = "Physical Damage Immune • 6s",                          prof = 171, mats = { {8839,2}, {8845,1}, {8925,1} } },

    -- Forever Burst Potions: Spellblasting / Frenzy / Mender's (exact 5/15/25/35/45/55)
    [250932] = { cat = "potion", stack = "Potion CD", minLvl = 5,  maxLvl = 14, goal = 5, note = "+7 Spell Power • 30s",                   prof = 171, mats = { {765,1}, {2447,1}, {3371,1} } },
    [250933] = { cat = "potion", stack = "Potion CD", minLvl = 15, maxLvl = 24, goal = 5, note = "+11 Spell Power • 30s",                  prof = 171, mats = { {785,1}, {765,2}, {3371,1} } },
    [250934] = { cat = "potion", stack = "Potion CD", minLvl = 25, maxLvl = 34, goal = 5, note = "+16 Spell Power • 30s",                  prof = 171, mats = { {3355,1}, {3369,1}, {3371,1} } },
    [250935] = { cat = "potion", stack = "Potion CD", minLvl = 35, maxLvl = 44, goal = 5, note = "+23 Spell Power • 30s",                  prof = 171, mats = { {3356,2}, {3818,1}, {3372,1} } },
    [250936] = { cat = "potion", stack = "Potion CD", minLvl = 45, maxLvl = 54, goal = 5, note = "+33 Spell Power • 30s",                  prof = 171, mats = { {3819,2}, {3358,2}, {3372,1} } },
    [250937] = { cat = "potion", stack = "Potion CD", minLvl = 55, goal = 10, note = "+47 Spell Power • 30s",                                prof = 171, mats = { {13463,2}, {13465,1}, {8925,1} } },

    [250938] = { cat = "potion", stack = "Potion CD", minLvl = 5,  maxLvl = 14, goal = 5, note = "+12 Attack Power • 30s",                 prof = 171, mats = { {2449,1}, {765,1}, {3371,1} } },
    [250939] = { cat = "potion", stack = "Potion CD", minLvl = 15, maxLvl = 24, goal = 5, note = "+18 Attack Power • 30s",                 prof = 171, mats = { {2450,1}, {2449,2}, {3371,1} } },
    [250940] = { cat = "potion", stack = "Potion CD", minLvl = 25, maxLvl = 34, goal = 5, note = "+28 Attack Power • 30s",                 prof = 171, mats = { {3818,2}, {2450,2}, {3372,1} } },
    [250941] = { cat = "potion", stack = "Potion CD", minLvl = 35, maxLvl = 44, goal = 5, note = "+40 Attack Power • 30s",                 prof = 171, mats = { {4625,3}, {3818,2}, {3372,1} } },
    [250942] = { cat = "potion", stack = "Potion CD", minLvl = 45, maxLvl = 54, goal = 5, note = "+56 Attack Power • 30s",                 prof = 171, mats = { {8839,3}, {4625,2}, {8925,1} } },
    [250943] = { cat = "potion", stack = "Potion CD", minLvl = 55, goal = 10, note = "+80 Attack Power • 30s",                               prof = 171, mats = { {13466,2}, {8839,2}, {8925,1} } },

    [250944] = { cat = "potion", stack = "Potion CD", minLvl = 5,  maxLvl = 14, goal = 5, note = "+13 Healing Power • 30s",                prof = 171, mats = { {785,2}, {2453,1}, {3371,1} } },
    [250945] = { cat = "potion", stack = "Potion CD", minLvl = 15, maxLvl = 24, goal = 5, note = "+20 Healing Power • 30s",                prof = 171, mats = { {3356,2}, {3357,2}, {3372,1} } },
    [250946] = { cat = "potion", stack = "Potion CD", minLvl = 25, maxLvl = 34, goal = 5, note = "+31 Healing Power • 30s",                prof = 171, mats = { {3819,2}, {4625,2}, {3372,1} } },
    [250947] = { cat = "potion", stack = "Potion CD", minLvl = 35, maxLvl = 44, goal = 5, note = "+44 Healing Power • 30s",                prof = 171, mats = { {8836,2}, {8831,1}, {8925,1} } },
    [250948] = { cat = "potion", stack = "Potion CD", minLvl = 45, maxLvl = 54, goal = 5, note = "+62 Healing Power • 30s",                prof = 171, mats = { {8838,2}, {8836,1}, {8925,1} } },
    [250949] = { cat = "potion", stack = "Potion CD", minLvl = 55, goal = 10, note = "+88 Healing Power • 30s",                              prof = 171, mats = { {13463,2}, {8838,1}, {8925,1} } },

    -- ========================================================================
    -- FOOD, DRINKS & ALCOHOL (Complete 1-60 WoW: Forever curves)
    -- ========================================================================
    -- Strength
    [2681]   = { cat = "food", stack = "Well Fed",   minLvl = 1,  maxLvl = 4,  goal = 10, note = "Well Fed • +1 Strength & +5% XP",        prof = 185, mats = { {769,1} } },
    [2687]   = { cat = "food", stack = "Well Fed",   minLvl = 5,  maxLvl = 14, goal = 10, note = "Well Fed • +3 Strength & +5% XP",        prof = 185, mats = { {2677,1}, {2678,1} } },
    [2685]   = { cat = "food", stack = "Well Fed",   minLvl = 15, maxLvl = 24, goal = 10, note = "Well Fed • +5 Strength & +5% XP",        prof = 185, mats = { {2677,2}, {2692,1} } },
    [250074] = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +10 Strength & +5% XP",       prof = 185, mats = { {3730,2}, {2692,3} } },
    [250065] = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +15 Strength & +5% XP",       prof = 185, mats = { {5471,2}, {2692,3} } },
    [20452]  = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Strength & +5% XP",       prof = 185, mats = { {20424,1}, {3713,1} } },
    [250071] = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Strength & +5% XP",       prof = 185, mats = { {5471,3}, {3713,4} } },
    [250070] = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Strength & +5% XP",       prof = 185, mats = { {3730,3}, {3713,3} } },
    [238637] = { cat = "food", stack = "Well Fed",   minLvl = 55, goal = 10, note = "Well Fed • +10 Stam, +25 Strength",                  prof = nil, mats = {} },
    -- Agility
    [2680]   = { cat = "food", stack = "Well Fed",   minLvl = 1,  maxLvl = 4,  goal = 10, note = "Well Fed • +1 Agility & +5% XP",         prof = 185, mats = { {2672,1}, {2678,1} } },
    [3662]   = { cat = "food", stack = "Well Fed",   minLvl = 5,  maxLvl = 14, goal = 10, note = "Well Fed • +3 Agility & +5% XP",         prof = 185, mats = { {2924,1}, {2678,1} } },
    [1017]   = { cat = "food", stack = "Well Fed",   minLvl = 15, maxLvl = 24, goal = 10, note = "Well Fed • +5 Agility & +5% XP",         prof = 185, mats = { {1015,2}, {2678,1} } },
    [3728]   = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +10 Agility & +5% XP",        prof = 185, mats = { {3731,2}, {3713,1} } },
    [18045]  = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +15 Agility & +5% XP",        prof = 185, mats = { {12208,1}, {3713,1} } },
    [13928]  = { cat = "food", stack = "Well Fed",   minLvl = 35, goal = 10, note = "Well Fed • +1% Crit & +5% XP",                       prof = 185, mats = { {13755,1}, {3713,1} } },
    [250072] = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Agility & +5% XP",        prof = 185, mats = { {12202,3}, {3713,2} } },
    [250069] = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Agility & +5% XP",        prof = 185, mats = { {12203,3}, {3713,3} } },
    [13932]  = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +40 Attack Power & +5% XP",   prof = 185, mats = { {13760,1} } },
    [13934]  = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +40 Attack Power & +5% XP",               prof = 185, mats = { {13893,1}, {2692,1}, {3713,1} } },
    [238638] = { cat = "food", stack = "Well Fed",   minLvl = 55, goal = 10, note = "Well Fed • +10 Stam, +25 Agility",                   prof = nil, mats = {} },
    -- Stamina / Tank + Alcohol
    [6888]   = { cat = "food", stack = "Well Fed",   minLvl = 1,  maxLvl = 4,  goal = 10, note = "Well Fed • +1 Stamina & +5% XP",         prof = 185, mats = { {6889,1}, {2678,1} } },
    [250080] = { cat = "food", stack = "Well Fed",   minLvl = 5,  maxLvl = 14, goal = 10, note = "Well Fed • +3 Stamina & +5% XP",         prof = 185, mats = { {6889,1}, {2678,4} } },
    [3665]   = { cat = "food", stack = "Well Fed",   minLvl = 15, maxLvl = 24, goal = 10, note = "Well Fed • +5 Stamina & +5% XP",         prof = 185, mats = { {3685,1}, {2692,1} } },
    [12215]  = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +10 Stamina & +5% XP",        prof = 185, mats = { {12204,2}, {3713,1}, {159,1} } },
    [12218]  = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +15 Stamina & +5% XP",        prof = 185, mats = { {12207,1}, {3713,2} } },
    [250068] = { cat = "food", stack = "Well Fed",   minLvl = 45, maxLvl = 54, goal = 10, note = "Well Fed • +20 Stamina & +5% XP",        prof = 185, mats = { {3712,3}, {3713,3} } },
    [21023]  = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +25 Stamina",                             prof = 185, mats = { {2692,1}, {9061,1}, {8150,1}, {21024,1} } },
    [21151]  = { cat = "food", stack = "Alcohol",    minLvl = 1,  goal = 10, note = "Alcohol • +15 Stamina (Stacks w/ Food)",             prof = nil, mats = {} },
    [21114]  = { cat = "food", stack = "Alcohol",    minLvl = 1,  goal = 10, note = "Alcohol • +10 Stamina (Stacks w/ Food)",             prof = nil, mats = {} },
    [20709]  = { cat = "food", stack = "Alcohol",    minLvl = 1,  goal = 10, note = "Alcohol • +5 Stamina (Stacks w/ Food)",              prof = nil, mats = {} },
    [18269]  = { cat = "food", stack = "Alcohol",    minLvl = 45, goal = 10, note = "Alcohol • +10 Stamina (DM North)",                   prof = nil, mats = {} },
    [18284]  = { cat = "food", stack = "Alcohol",    minLvl = 45, goal = 10, note = "Alcohol • +25 Spirit, -5 Int (DM North)",            prof = nil, mats = {} },
    [12217]  = { cat = "food", stack = "Food Proc",  minLvl = 25, goal = 10, note = "Fire Breath Proc • 10m (Stacks w/ Food)",            prof = 185, mats = { {12037,1}, {4402,1}, {2692,1} } },
    -- Spell Power
    [21072]  = { cat = "food", stack = "Well Fed",   minLvl = 10, maxLvl = 24, goal = 10, note = "Well Fed • +4 Spell Power & +5% XP",     prof = 185, mats = { {21071,1}, {2678,1} } },
    [274971] = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +14 Spell Power & +5% XP",    prof = 185, mats = { {730,2}, {12206,1}, {2692,1} } },
    [13931]  = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +22 Spell Power & +5% XP",    prof = 185, mats = { {13759,1}, {159,1} } },
    [13935]  = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +28 Spell Power & +5% XP",                prof = 185, mats = { {13889,1}, {3713,1} } },
    [13933]  = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +28 Spell Power & +5% XP",                prof = 185, mats = { {13888,1}, {159,1} } },
    [18254]  = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +15 Intellect & +5% XP",      prof = 185, mats = { {18255,1}, {3713,1} } },
    [250067] = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +20 Intellect & +5% XP",                  prof = 185, mats = { {12223,3}, {3713,2} } },
    [250066] = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +20 Intellect & +5% XP",                  prof = 185, mats = { {3404,3}, {3713,3} } },
    [238639] = { cat = "food", stack = "Well Fed",   minLvl = 55, goal = 10, note = "Well Fed • +10 Stam, +25 SP, +55 Heal",              prof = nil, mats = {} },
    -- Healer Teas (+Healing Power; Well Fed slot)
    [249865] = { cat = "food", stack = "Well Fed",   minLvl = 1,  maxLvl = 4,  goal = 10, note = "Well Fed • +Healing Power & +5% XP",     prof = 185, mats = { {159,1}, {2447,2} } },
    [249866] = { cat = "food", stack = "Well Fed",   minLvl = 5,  maxLvl = 14, goal = 10, note = "Well Fed • +7 Healing Power & +5% XP",   prof = 185, mats = { {1179,1}, {785,2} } },
    [249867] = { cat = "food", stack = "Well Fed",   minLvl = 15, maxLvl = 24, goal = 10, note = "Well Fed • +11 Healing Power & +5% XP",  prof = 185, mats = { {1205,1}, {3357,2} } },
    [249868] = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +22 Healing Power & +5% XP",  prof = 185, mats = { {1708,1}, {3818,2} } },
    [249869] = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +33 Healing Power & +5% XP",  prof = 185, mats = { {1645,1}, {8838,2} } },
    [249870] = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +44 Healing Power & +5% XP",              prof = 185, mats = { {8766,1}, {13465,2} } },
    -- Caster Spirit Smoothies (Well Fed slot — does NOT stack with Food/Tea)
    [249872] = { cat = "food", stack = "Well Fed",   minLvl = 5,  maxLvl = 14, goal = 10, note = "Well Fed • +3 Spirit & +5% XP",          prof = 185, mats = { {1179,1}, {2678,2}, {3174,1} } },
    [249873] = { cat = "food", stack = "Well Fed",   minLvl = 15, maxLvl = 24, goal = 10, note = "Well Fed • +5 Spirit & +5% XP",          prof = 185, mats = { {1205,1}, {2692,2}, {1468,1} } },
    [249874] = { cat = "food", stack = "Well Fed",   minLvl = 25, maxLvl = 34, goal = 10, note = "Well Fed • +10 Spirit & +5% XP",         prof = 185, mats = { {1708,1}, {2692,3}, {5637,1} } },
    [249875] = { cat = "food", stack = "Well Fed",   minLvl = 35, maxLvl = 44, goal = 10, note = "Well Fed • +15 Spirit & +5% XP",         prof = 185, mats = { {1645,1}, {3713,3}, {4402,1} } },
    [249876] = { cat = "food", stack = "Well Fed",   minLvl = 45, goal = 10, note = "Well Fed • +20 Spirit & +5% XP",                     prof = 185, mats = { {8766,1}, {3713,4}, {8146,1} } },

    -- ========================================================================
    -- WEAPON OILS, STONES & ROGUE POISONS
    -- ========================================================================
    [20744]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 5,  maxLvl = 29, goal = 2, note = "Weapon Oil • +8 Spell Power (30m)",      prof = 333, mats = { {10940,1}, {17034,1}, {3371,1} } },
    [20746]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 30, maxLvl = 39, goal = 2, note = "Weapon Oil • +16 Spell Power (30m)",     prof = 333, mats = { {11137,1}, {17035,2}, {3372,1} } },
    [20750]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 40, maxLvl = 44, goal = 2, note = "Weapon Oil • +24 Spell Power (30m)",     prof = 333, mats = { {16204,3}, {4625,2}, {8925,1} } },
    [20749]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 45, goal = 2, note = "Weapon Oil • +36 SP & +1% Crit (30m)",               prof = 333, mats = { {14344,2}, {4625,3}, {18256,1} } },
    [20745]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 20, maxLvl = 39, goal = 2, note = "Weapon Oil • Mana Regen (30m)",          prof = 333, mats = { {11083,1}, {17034,2}, {3372,1} } },
    [20747]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 40, maxLvl = 44, goal = 2, note = "Weapon Oil • Mana Regen (30m)",          prof = 333, mats = { {11176,1}, {8831,1}, {8925,1} } },
    [20748]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 45, goal = 2, note = "Weapon Oil • Mana Regen & Healing (30m)",            prof = 333, mats = { {14344,2}, {8831,3}, {18256,1} } },
    [3824]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 24, goal = 5, note = "Weapon Oil • Shadow Bolt Proc (30m)",                prof = 171, mats = { {3818,4}, {3369,4}, {3372,1} } },
    [3829]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 30, goal = 5, note = "Weapon Oil • Frostbolt Proc (30m)",                  prof = 171, mats = { {3358,4}, {3819,2}, {3372,1} } },

    -- Mage Imbue Scrolls (stack with Wizard Oil!)
    [277494] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 25, maxLvl = 45, goal = 5, note = "Mage Imbue • Stacks w/ Wizard Oil",     prof = nil, mats = {} },
    [277502] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 46, goal = 5, note = "Mage Imbue • +1% Crit (Stacks w/ Oil)",              prof = nil, mats = {} },
    [277497] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 25, maxLvl = 45, goal = 5, note = "Mage Imbue • Fire SP (Stacks w/ Oil)",  prof = nil, mats = {} },
    [277500] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 46, goal = 5, note = "Mage Imbue • +20 Fire SP (Stacks w/ Oil)",           prof = nil, mats = {} },
    [277496] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 25, maxLvl = 45, goal = 5, note = "Mage Imbue • Frost SP (Stacks w/ Oil)", prof = nil, mats = {} },
    [277501] = { cat = "weapon", stack = "Weapon Imbue", minLvl = 46, goal = 5, note = "Mage Imbue • +20 Frost SP (Stacks w/ Oil)",          prof = nil, mats = {} },

    [2862]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 1,  maxLvl = 4,  goal = 5, note = "Bladed Weapon • +2 Damage (30m)",        prof = 164, mats = { {2835,1} } },
    [2863]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 5,  maxLvl = 14, goal = 5, note = "Bladed Weapon • +3 Damage (30m)",        prof = 164, mats = { {2836,1} } },
    [2871]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 15, maxLvl = 24, goal = 5, note = "Bladed Weapon • +4 Damage (30m)",        prof = 164, mats = { {2838,1} } },
    [7964]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 25, maxLvl = 34, goal = 5, note = "Bladed Weapon • +6 Damage (30m)",        prof = 164, mats = { {7912,1} } },
    [12404]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 35, maxLvl = 49, goal = 5, note = "Bladed Weapon • +8 Damage (30m)",        prof = 164, mats = { {12365,1} } },
    [18262]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 50, goal = 5, note = "Bladed Weapon • +2% Crit (30m)",                     prof = 164, mats = { {7067,2}, {12365,3} } },

    [3239]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 1,  maxLvl = 4,  goal = 5, note = "Blunt Weapon • +2 Damage (30m)",         prof = 164, mats = { {2835,1} } },
    [3240]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 5,  maxLvl = 14, goal = 5, note = "Blunt Weapon • +3 Damage (30m)",         prof = 164, mats = { {2836,1} } },
    [3241]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 15, maxLvl = 24, goal = 5, note = "Blunt Weapon • +4 Damage (30m)",         prof = 164, mats = { {2838,1} } },
    [7965]   = { cat = "weapon", stack = "Weapon Buff", minLvl = 25, maxLvl = 34, goal = 5, note = "Blunt Weapon • +6 Damage (30m)",         prof = 164, mats = { {7912,1} } },
    [12643]  = { cat = "weapon", stack = "Weapon Buff", minLvl = 35, goal = 5, note = "Blunt Weapon • +8 Damage (30m)",                     prof = 164, mats = { {12365,1} } },

    -- Rogue Poisons (class skill, tracked in bags & AH; stacks with oil/stone)
    [6947]   = { cat = "weapon", stack = "Poison", minLvl = 20, maxLvl = 27, goal = 10, note = "Rogue Poison • Instant Damage",         prof = nil, mats = {} },
    [6949]   = { cat = "weapon", stack = "Poison", minLvl = 28, maxLvl = 35, goal = 10, note = "Rogue Poison • Instant Damage",         prof = nil, mats = {} },
    [6950]   = { cat = "weapon", stack = "Poison", minLvl = 36, maxLvl = 43, goal = 10, note = "Rogue Poison • Instant Damage",         prof = nil, mats = {} },
    [8926]   = { cat = "weapon", stack = "Poison", minLvl = 44, maxLvl = 51, goal = 10, note = "Rogue Poison • Instant Damage",         prof = nil, mats = {} },
    [8927]   = { cat = "weapon", stack = "Poison", minLvl = 52, maxLvl = 59, goal = 10, note = "Rogue Poison • Instant Damage",         prof = nil, mats = {} },
    [8928]   = { cat = "weapon", stack = "Poison", minLvl = 60, goal = 10, note = "Rogue Poison • Instant Damage",                      prof = nil, mats = {} },
    [2892]   = { cat = "weapon", stack = "Poison", minLvl = 30, maxLvl = 37, goal = 10, note = "Rogue Poison • Deadly DoT",             prof = nil, mats = {} },
    [2893]   = { cat = "weapon", stack = "Poison", minLvl = 38, maxLvl = 45, goal = 10, note = "Rogue Poison • Deadly DoT",             prof = nil, mats = {} },
    [8984]   = { cat = "weapon", stack = "Poison", minLvl = 46, maxLvl = 53, goal = 10, note = "Rogue Poison • Deadly DoT",             prof = nil, mats = {} },
    [8985]   = { cat = "weapon", stack = "Poison", minLvl = 54, maxLvl = 59, goal = 10, note = "Rogue Poison • Deadly DoT",             prof = nil, mats = {} },
    [20844]  = { cat = "weapon", stack = "Poison", minLvl = 60, goal = 10, note = "Rogue Poison • Deadly DoT",                          prof = nil, mats = {} },

    -- ========================================================================
    -- UTILITY (Bandages, Runes, Energy Tea, Engineering Bombs)
    -- ========================================================================
    [1251]   = { cat = "utility", stack = "Utility", minLvl = 1,  maxLvl = 11, goal = 20, note = "Channeled Heal • First Aid",           prof = 129, mats = { {2589,1} } },
    [2581]   = { cat = "utility", stack = "Utility", minLvl = 12, maxLvl = 21, goal = 20, note = "Channeled Heal • First Aid",           prof = 129, mats = { {2589,2} } },
    [3531]   = { cat = "utility", stack = "Utility", minLvl = 22, maxLvl = 31, goal = 20, note = "Channeled Heal • First Aid",           prof = 129, mats = { {2592,2} } },
    [6451]   = { cat = "utility", stack = "Utility", minLvl = 32, maxLvl = 41, goal = 20, note = "Channeled Heal • First Aid",           prof = 129, mats = { {4306,2} } },
    [8545]   = { cat = "utility", stack = "Utility", minLvl = 42, maxLvl = 51, goal = 20, note = "Channeled Heal • First Aid",           prof = 129, mats = { {4338,2} } },
    [14530]  = { cat = "utility", stack = "Utility", minLvl = 52, goal = 20, note = "Channeled Heal • First Aid",                          prof = 129, mats = { {14047,2} } },
    [7676]   = { cat = "utility", stack = "Utility", minLvl = 5,  goal = 10, note = "+100 Energy • Rogue (5m CD)",                        prof = 185, mats = { {2452,1}, {159,1} } },
    [20520]  = { cat = "utility", stack = "Rune CD", minLvl = 40, goal = 5,  note = "900-1500 Mana • Off-Potion CD",                      prof = nil, mats = {} },
    [12662]  = { cat = "utility", stack = "Rune CD", minLvl = 40, goal = 5,  note = "900-1500 Mana • Off-Potion CD (BoP)",                prof = nil, mats = {} },
    [10646]  = { cat = "utility", stack = "Utility", minLvl = 40, goal = 5,  note = "AoE Fire Burst • Engineering 205",                   prof = 202, reqProf = 202, reqRank = 205, mats = { {4338,1}, {10505,3}, {10560,1} } },
    [260817] = { cat = "utility", stack = "Utility", minLvl = 50, goal = 5,  note = "Shadow AoE Bomb • Engineering 250",                  prof = 202, reqProf = 202, reqRank = 250, mats = { {15994,2}, {11371,1}, {15992,3}, {14047,3}, {260815,1} } },
    [275069] = { cat = "utility", stack = "Familiar Scroll", minLvl = 5,  maxLvl = 15, goal = 5, note = "Mage Scroll • +2 Intellect",           prof = nil, mats = {} },
    [277483] = { cat = "utility", stack = "Familiar Scroll", minLvl = 16, maxLvl = 24, goal = 5, note = "Mage Scroll • +6 Intellect",           prof = nil, mats = {} },
    [277493] = { cat = "utility", stack = "Familiar Scroll", minLvl = 25, goal = 5, note = "Mage Scroll • +12 Intellect",                       prof = nil, mats = {} },

    -- ========================================================================
    -- RESISTANCE (Boss Protection Potions)
    -- ========================================================================
    [13457]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Fire Damage • 2m CD",                    prof = 171, mats = { {7068,1}, {13463,1}, {8925,1} } },
    [13458]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Nature Damage • 2m CD",                  prof = 171, mats = { {7067,1}, {13463,1}, {8925,1} } },
    [13459]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Shadow Damage • 2m CD",                  prof = 171, mats = { {3824,1}, {13463,1}, {8925,1} } },
    [13456]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Frost Damage • 2m CD",                   prof = 171, mats = { {7070,1}, {13463,1}, {8925,1} } },
    [13461]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Arcane Damage • 2m CD",                  prof = 171, mats = { {11176,1}, {13463,1}, {8925,1} } },
    [13460]  = { cat = "resist", stack = "Potion CD", minLvl = 48, goal = 5, note = "Absorbs 1950 Holy Damage • 2m CD",                    prof = 171, mats = { {7069,1}, {13463,1}, {8925,1} } },
}
