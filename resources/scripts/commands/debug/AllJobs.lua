required_rank = GM_RANK_DEBUG
command_sender = "[alljobs] "

-- Unlocks every class and job at the given level (default 100), gives the missing soul crystals, and a
-- level 1 weapon for each class/job that was still locked. Safe to run again: nothing is given twice.
-- !alljobs [level]

-- classjob id -> weapon item ids (the ClassJob sheet's starting weapons, or a level 1 weapon for jobs without one)
WEAPONS = {
    [1]  = { 1601 },  -- Gladiator: Weathered Shortsword
    [2]  = { 1680 },  -- Pugilist: Weathered Hora
    [3]  = { 1749 },  -- Marauder: Weathered War Axe
    [4]  = { 1819 },  -- Lancer: Weathered Spear
    [5]  = { 1889 },  -- Archer: Weathered Shortbow
    [6]  = { 1995 },  -- Conjurer: Weathered Cane
    [7]  = { 2055 },  -- Thaumaturge: Weathered Scepter
    [8]  = { 2314 },  -- Carpenter: Weathered Saw
    [9]  = { 2340 },  -- Blacksmith: Weathered Cross-pein Hammer
    [10] = { 2366 },  -- Armorer: Weathered Doming Hammer
    [11] = { 2391 },  -- Goldsmith: Weathered Chaser Hammer
    [12] = { 2416 },  -- Leatherworker: Weathered Head Knife
    [13] = { 2442 },  -- Weaver: Rusty Needle
    [14] = { 2467 },  -- Alchemist: Weathered Alembic
    [15] = { 2493 },  -- Culinarian: Weathered Skillet
    [16] = { 2519 },  -- Miner: Weathered Pickaxe
    [17] = { 2545 },  -- Botanist: Weathered Hatchet
    [18] = { 2571 },  -- Fisher: Weathered Fishing Rod
    [26] = { 2142 },  -- Arcanist: Weathered Grimoire
    [29] = { 7952 },  -- Rogue: Weathered Daggers
    [31] = { 17172 }, -- Machinist: Tarnished Makai Hand Mortar
    [32] = { 17171 }, -- Dark Knight: Tarnished Hell Light
    [33] = { 17177 }, -- Astrologian: Tarnished Mado Sphere
    [34] = { 19060 }, -- Samurai: Tenguto
    [35] = { 16038 }, -- Red Mage: Chicken Knife
    [36] = { 22746 }, -- Blue Mage: Rainmaker
    [37] = { 25180 }, -- Gunbreaker: Revolver
    [38] = { 27346 }, -- Dancer: Nue Chakrams
    [39] = { 35754 }, -- Reaper: Death Scythe
    [40] = { 35773 }, -- Sage: Hellhound Pendulums
    [41] = { 43638 }, -- Viper: Hellhound Twinfangs
    [42] = { 41678 }, -- Pictomancer: Chocobo Brush
    [43] = { 47470 }, -- Beastmaster: Beast Herder's Hand Axe
}

function onCommand(player, args, name)
    local level = 100
    if #args >= 1 then
        level = tonumber(args[1])
        if level == nil or level < 1 or level > 100 then
            printf(player, "Usage: !alljobs [level 1-100]")
            return
        end
    end

    player:unlock_all_classjobs(math.floor(level), WEAPONS)
end
