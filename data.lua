local _, ns = ...

-- The Dungeon Set 2 quest chain as WoW: Forever has it (Wowhead's Forever guide, December 2026).
-- Quest IDs are listed as { Alliance, Horde } where the factions have their own version; a step
-- counts as done when any of its IDs is completed, so the faction never has to be looked up.

-- Per class: the quests that have a version for each class, the Dungeon Set 1 pieces handed in
-- and the Dungeon Set 2 pieces received. Quest IDs are the ones Wowhead's Forever pages list for
-- each class, matched by the set pieces each quest rewards. Paladin has only an Alliance version
-- and Shaman only a Horde version. The Forever-only versions numbered 84000 and up, with other
-- rewards, are not tracked.

-- The pieces are given in this order: belt, wrist, gloves, boots, shoulders, head, chest, legs.
local SLOTS = { "belt", "wrist", "gloves", "boots", "shoulders", "head", "chest", "legs" }

local function Pieces(list)
    local pieces = {}
    for index, slot in ipairs(SLOTS) do
        pieces[slot] = list[index]
    end
    return pieces
end

local function Class(proposition, compensation, partingWords, bestForLast, d1, d2)
    return {
        quests = {
            proposition = proposition,
            compensation = compensation,
            partingWords = partingWords,
            bestForLast = bestForLast,
        },
        d1 = Pieces(d1),
        d2 = Pieces(d2),
    }
end

ns.CLASSES = {
    HUNTER = Class({ 8906, 8914 }, { 8931, 8938 }, { 8952, 9017 }, { 9000, 9008 }, {
        { 16680, "Beaststalker's Belt" }, { 16681, "Beaststalker's Bindings" },
        { 16676, "Beaststalker's Gloves" }, { 16675, "Beaststalker's Boots" },
        { 16679, "Beaststalker's Mantle" }, { 16677, "Beaststalker's Cap" },
        { 16674, "Beaststalker's Tunic" }, { 16678, "Beaststalker's Pants" },
    }, {
        { 22010, "Beastmaster's Belt" }, { 22011, "Beastmaster's Bindings" },
        { 22015, "Beastmaster's Gloves" }, { 22061, "Beastmaster's Boots" },
        { 22016, "Beastmaster's Mantle" }, { 22013, "Beastmaster's Cap" },
        { 22060, "Beastmaster's Tunic" }, { 22017, "Beastmaster's Pants" },
    }),
    WARRIOR = Class({ 8912, 8920 }, { 8937, 8944 }, { 8959, 9022 }, { 9006, 9013 }, {
        { 16736, "Belt of Valor" }, { 16735, "Bracers of Valor" },
        { 16737, "Gauntlets of Valor" }, { 16734, "Boots of Valor" },
        { 16733, "Spaulders of Valor" }, { 16731, "Helm of Valor" },
        { 16730, "Breastplate of Valor" }, { 16732, "Legplates of Valor" },
    }, {
        { 21994, "Belt of Heroism" }, { 21996, "Bracers of Heroism" },
        { 21998, "Gauntlets of Heroism" }, { 21995, "Boots of Heroism" },
        { 22001, "Spaulders of Heroism" }, { 21999, "Helm of Heroism" },
        { 21997, "Breastplate of Heroism" }, { 22000, "Legplates of Heroism" },
    }),
    PALADIN = Class({ 8908 }, { 8933 }, { 8954 }, { 9002 }, {
        { 16723, "Lightforge Belt" }, { 16722, "Lightforge Bracers" },
        { 16724, "Lightforge Gauntlets" }, { 16725, "Lightforge Boots" },
        { 16729, "Lightforge Spaulders" }, { 16727, "Lightforge Helm" },
        { 16726, "Lightforge Breastplate" }, { 16728, "Lightforge Legplates" },
    }, {
        { 22086, "Soulforge Belt" }, { 22088, "Soulforge Bracers" },
        { 22090, "Soulforge Gauntlets" }, { 22087, "Soulforge Boots" },
        { 22093, "Soulforge Spaulders" }, { 22091, "Soulforge Helm" },
        { 22089, "Soulforge Breastplate" }, { 22092, "Soulforge Legplates" },
    }),
    ROGUE = Class({ 8910, 8917 }, { 8935, 8941 }, { 8956, 9020 }, { 9004, 9010 }, {
        { 16713, "Shadowcraft Belt" }, { 16710, "Shadowcraft Bracers" },
        { 16712, "Shadowcraft Gloves" }, { 16711, "Shadowcraft Boots" },
        { 16708, "Shadowcraft Spaulders" }, { 16707, "Shadowcraft Cap" },
        { 16721, "Shadowcraft Tunic" }, { 16709, "Shadowcraft Pants" },
    }, {
        { 22002, "Darkmantle Belt" }, { 22004, "Darkmantle Bracers" },
        { 22006, "Darkmantle Gloves" }, { 22003, "Darkmantle Boots" },
        { 22008, "Darkmantle Spaulders" }, { 22005, "Darkmantle Cap" },
        { 22009, "Darkmantle Tunic" }, { 22007, "Darkmantle Pants" },
    }),
    PRIEST = Class({ 8909, 8916 }, { 8934, 8940 }, { 8955, 9019 }, { 9003, 9009 }, {
        { 16696, "Devout Belt" }, { 16697, "Devout Bracers" },
        { 16692, "Devout Gloves" }, { 16691, "Devout Sandals" },
        { 16695, "Devout Mantle" }, { 16693, "Devout Crown" },
        { 16690, "Devout Robe" }, { 16694, "Devout Skirt" },
    }, {
        { 22078, "Virtuous Belt" }, { 22079, "Virtuous Bracers" },
        { 22081, "Virtuous Gloves" }, { 22084, "Virtuous Sandals" },
        { 22082, "Virtuous Mantle" }, { 22080, "Virtuous Crown" },
        { 22083, "Virtuous Robe" }, { 22085, "Virtuous Skirt" },
    }),
    SHAMAN = Class({ 8918 }, { 8942 }, { 8957 }, { 9011 }, {
        { 16673, "Cord of Elements" }, { 16671, "Bindings of Elements" },
        { 16672, "Gauntlets of Elements" }, { 16670, "Boots of Elements" },
        { 16669, "Pauldrons of Elements" }, { 16667, "Coif of Elements" },
        { 16666, "Vest of Elements" }, { 16668, "Kilt of Elements" },
    }, {
        { 22098, "Cord of The Five Thunders" }, { 22095, "Bindings of The Five Thunders" },
        { 22099, "Gauntlets of The Five Thunders" }, { 22096, "Boots of The Five Thunders" },
        { 22101, "Pauldrons of The Five Thunders" }, { 22097, "Coif of The Five Thunders" },
        { 22102, "Vest of The Five Thunders" }, { 22100, "Kilt of The Five Thunders" },
    }),
    MAGE = Class({ 8907, 8915 }, { 8932, 8939 }, { 8953, 9018 }, { 9001, 9014 }, {
        { 16685, "Magister's Belt" }, { 16683, "Magister's Bindings" },
        { 16684, "Magister's Gloves" }, { 16682, "Magister's Boots" },
        { 16689, "Magister's Mantle" }, { 16686, "Magister's Crown" },
        { 16688, "Magister's Robes" }, { 16687, "Magister's Leggings" },
    }, {
        { 22062, "Sorcerer's Belt" }, { 22063, "Sorcerer's Bindings" },
        { 22066, "Sorcerer's Gloves" }, { 22064, "Sorcerer's Boots" },
        { 22068, "Sorcerer's Mantle" }, { 22065, "Sorcerer's Crown" },
        { 22069, "Sorcerer's Robes" }, { 22067, "Sorcerer's Leggings" },
    }),
    WARLOCK = Class({ 8911, 8919 }, { 8936, 8943 }, { 8958, 9021 }, { 9005, 9012 }, {
        { 16702, "Dreadmist Belt" }, { 16703, "Dreadmist Bracers" },
        { 16705, "Dreadmist Wraps" }, { 16704, "Dreadmist Sandals" },
        { 16701, "Dreadmist Mantle" }, { 16698, "Dreadmist Mask" },
        { 16700, "Dreadmist Robe" }, { 16699, "Dreadmist Leggings" },
    }, {
        { 22070, "Deathmist Belt" }, { 22071, "Deathmist Bracers" },
        { 22077, "Deathmist Wraps" }, { 22076, "Deathmist Sandals" },
        { 22073, "Deathmist Mantle" }, { 22074, "Deathmist Mask" },
        { 22075, "Deathmist Robe" }, { 22072, "Deathmist Leggings" },
    }),
    DRUID = Class({ 8905, 8913 }, { 8926, 8927 }, { 8951, 9016 }, { 8999, 9007 }, {
        { 16716, "Wildheart Belt" }, { 16714, "Wildheart Bracers" },
        { 16717, "Wildheart Gloves" }, { 16715, "Wildheart Boots" },
        { 16718, "Wildheart Spaulders" }, { 16720, "Wildheart Cowl" },
        { 16706, "Wildheart Vest" }, { 16719, "Wildheart Kilt" },
    }, {
        { 22106, "Feralheart Belt" }, { 22108, "Feralheart Bracers" },
        { 22110, "Feralheart Gloves" }, { 22107, "Feralheart Boots" },
        { 22112, "Feralheart Spaulders" }, { 22109, "Feralheart Cowl" },
        { 22113, "Feralheart Vest" }, { 22111, "Feralheart Kilt" },
    }),
}

-- Bodley's four same-named quests (components and amulet pieces) come in four versions, one per
-- group of classes: the item and the boss go together (Starbreeze Village Relic with Isalien,
-- Druidical Remains with Mor Grayhoof, Soul Ashes of the Banished with Kormok, Brilliant Sword of
-- Zealotry with Jarien and Sothos), so a variant's number is the same in all four steps. group is
-- the class's number where it is known; it is also learnt in the game (from the quest log or the
-- item in the bags), and what the game shows replaces the number here.
for _, classFile in ipairs({ "HUNTER", "ROGUE", "PRIEST", "MAGE" }) do
    ns.CLASSES[classFile].group = 4
end
-- Warrior and shaman are thought to be the same as paladin, not checked in the game.
for _, classFile in ipairs({ "PALADIN", "WARRIOR", "SHAMAN" }) do
    ns.CLASSES[classFile].group = 3
end
-- Warlock and druid from Wowhead's Forever page for quest 8963.
for _, classFile in ipairs({ "WARLOCK", "DRUID" }) do
    ns.CLASSES[classFile].group = 1
end
for classFile, class in pairs(ns.CLASSES) do
    class.file = classFile
end

-- Steps: name, and either ids (shared quests), classQuest (a key in the class's quests) or
-- variants (one of four, see above; each variant has its own ids and item or boss). items: { itemID, count, name }, a count of nil only shows how many you have;
-- { faction = { Alliance = {...}, Horde = {...} } } differs per faction; { d1 = "slot" } is the
-- class's Dungeon Set 1 piece. gold is the gold the step costs.
local COMPONENT_VARIANTS = {
    { items = { { 22227, 1, "Starbreeze Village Relic" } }, note = "Frostwhisper Gorge, Winterspring" },
    { items = { { 22226, 1, "Druidical Remains" } }, note = "Hive'Regal, Silithus" },
    { items = { { 22229, 1, "Soul Ashes of the Banished" } }, note = "Purgation Isle, Hillsbrad Foothills" },
    { items = { { 22228, 1, "Brilliant Sword of Zealotry" } }, note = "Tyr's Hand, Eastern Plaguelands" },
}
local AMULET_NOTES = {
    "Isalien, Dire Maul East (Alzzin the Wildshaper's room)",
    "Mor Grayhoof, Lower Blackrock Spire (War Master Voone's room)",
    "Kormok, Scholomance (Ras Frostwhisper's room)",
    "Jarien and Sothos, Stratholme Live (Balnazzar's room)",
}

local function Variants(idList, template)
    local variants = {}
    for index, id in ipairs(idList) do
        local source = template[index]
        variants[index] = {
            ids = { id },
            items = type(source) == "table" and source.items or nil,
            note = type(source) == "table" and source.note or source,
        }
    end
    return variants
end

-- The headings the folded parts were saved by in 0.3.0 and earlier, to carry the choice over.
ns.ENGLISH_PART_HEADINGS = {
    Part1Wrists = "Part 1: Wrists",
    Part2BeltAndGloves = "Part 2: Belt and gloves",
    Part3LegsShouldersAnd = "Part 3: Legs, shoulders and boots",
    Part4HeadAndChest = "Part 4: Head and chest",
}

ns.PARTS = {
    {
        name = "Part1Wrists",
        rewards = { "wrist" },
        steps = {
            {
                name = "An Earnest Proposition",
                classQuest = "proposition",
                items = {
                    { faction = {
                        Alliance = { 21928, 15, "Winterspring Blood Sample" },
                        Horde = { 22381, 15, "Silithus Venom Sample" },
                    } },
                    { d1 = "wrist" },
                },
                gold = 20,
            },
        },
    },
    {
        name = "Part2BeltAndGloves",
        rewards = { "belt", "gloves" },
        steps = {
            { name = "A Supernatural Device", ids = { 8922, 8923 } },
            {
                name = "The Ectoplasmic Distiller",
                ids = { 8921 },
                items = {
                    { 16006, 1, "Delicate Arcanite Converter" },
                    { 16203, 4, "Greater Eternal Essence" },
                    { 13423, 10, "Stonescale Oil" },
                    { 22338, 25, "Volcanic Ash" },
                },
                gold = 40,
            },
            {
                name = "Hunting for Ectoplasm",
                ids = { 8924 },
                items = {
                    { 21937, 12, "Scorched Ectoplasm" },
                    { 21936, 12, "Frozen Ectoplasm" },
                    { 21935, 12, "Stable Ectoplasm" },
                    { 9061, nil, "Goblin Rocket Fuel" },
                },
            },
            { name = "A Portable Power Source", ids = { 8925 }, items = { { 21938, 1, "Magma Core" } } },
            { name = "A Shifty Merchant", ids = { 8928 }, items = { { 21939, 1, "Fel Elemental Rod" } } },
            { name = "Return to Deliana", ids = { 8977, 8978 } },
            { name = "Just Compensation", classQuest = "compensation", items = { { d1 = "belt" }, { d1 = "gloves" } } },
        },
    },
    {
        name = "Part3LegsShouldersAnd",
        rewards = { "legs", "shoulders", "boots" },
        steps = {
            { name = "In Search of Anthion", ids = { 8929, 8930 } },
            { name = "Dead Man's Plea", ids = { 8945 } },
            { name = "Proof of Life", ids = { 8946 } },
            {
                name = "Anthion's Strange Request",
                ids = { 8947 },
                items = {
                    { 11371, 3, "Dark Iron Bar" },
                    { 12810, 20, "Enchanted Leather" },
                    { 14342, 3, "Mooncloth" },
                    { 15407, 4, "Cured Rugged Hide" },
                },
            },
            { name = "Anthion's Old Friend", ids = { 8948 } },
            { name = "Falrin's Vendetta", ids = { 8949 }, items = { { 21982, 25, "Ogre Warbeads" } } },
            {
                name = "The Instigator's Enchantment",
                ids = { 8950 },
                items = {
                    { 22224, 1, "Jeering Spectre's Essence" },
                    { 14344, 8, "Large Brilliant Shard" },
                    { 20520, 4, "Dark Rune" },
                },
            },
            { name = "The Challenge", ids = { 9015 }, items = { { 22047, 1, "Top Piece of Lord Valthalak's Amulet" } } },
            {
                name = "Anthion's Parting Words",
                classQuest = "partingWords",
                items = { { d1 = "boots" }, { d1 = "shoulders" }, { d1 = "legs" } },
            },
        },
    },
    {
        name = "Part4HeadAndChest",
        rewards = { "head", "chest" },
        steps = {
            { name = "Bodley's Unfortunate Fate", ids = { 8960, 9032 } },
            {
                name = "Three Kings of Flame",
                ids = { 8961 },
                items = {
                    { 21987, 1, "Incendicite of Incendius" },
                    { 21988, 1, "Ember of Emberseer" },
                    { 22014, 1, "Hallowed Brazier" },
                },
                note = "Also Ash of Asharell, from Executor Asharell in Burning Steppes",
            },
            { name = "Components of Importance", variants = Variants({ 8963, 8962, 8965, 8964 }, COMPONENT_VARIANTS) },
            { name = "The Left Piece of Lord Valthalak's Amulet", variants = Variants({ 8967, 8966, 8969, 8968 }, AMULET_NOTES) },
            { name = "I See Alcaz Island In Your Future...", ids = { 8970 }, items = { { 22094, 20, "Bloodkelp" } } },
            { name = "More Components of Importance", variants = Variants({ 8985, 8986, 8988, 8987 }, COMPONENT_VARIANTS) },
            { name = "The Right Piece of Lord Valthalak's Amulet", variants = Variants({ 8990, 8989, 8992, 8991 }, AMULET_NOTES) },
            {
                name = "Final Preparations",
                ids = { 8994 },
                items = {
                    { 13512, 1, "Flask of Supreme Power" },
                    { 22138, 40, "Blackrock Bracer" },
                },
            },
            { name = "Mea Culpa, Lord Valthalak", ids = { 8995 } },
            { name = "Return to Bodley", ids = { 8996 } },
            { name = "Back to the Beginning", ids = { 8997, 8998 } },
            {
                name = "Saving the Best for Last",
                classQuest = "bestForLast",
                items = { { d1 = "head" }, { d1 = "chest" } },
            },
        },
    },
}

-- The dungeon sets new in Forever, with where each piece drops. Taken from a player guide's
-- summary, not checked in the game: at login the addon compares each item's name in the game with
-- the name here and says in the chat when they differ.
-- pieces: { itemID, name, slot, where it drops }
ns.DUNGEON_SETS = {
    {
        key = "rotmender", name = "Rotmender's Raiment", place = "Ruins of Lordaeron", levels = "17-19",
        pieces = {
            { 286978, "Rotmender's Garb", "Chest", "Trash, 1-3%" },
            { 286979, "Rotmender's Gloves", "Hands", "Trash, 1-4%" },
            { 286980, "Rotmender's Sash", "Waist", "Trash, 1-2%" },
            { 271207, "Rotmender's Leggings", "Legs", "The Abandoned, 33%" },
            { 271214, "Rotmender's Treads", "Feet", "Rath'mael, 33%" },
        },
    },
    {
        key = "violet", name = "Violet Sorcerer's Vestments", place = "City of Dalaran", levels = "27-30",
        pieces = {
            { 273051, "Violet Sorcerer's Mantle", "Shoulder", "Shade of the Archmage, 30%" },
            { 273044, "Violet Sorcerer's Robes", "Chest", "Arcanic Enigma, 33%" },
            { 286989, "Violet Sorcerer's Wraps", "Hands", "Trash, up to 1%" },
            { 286988, "Violet Sorcerer's Leggings", "Legs", "Trash, up to 1%" },
            { 286987, "Violet Sorcerer's Sandals", "Feet", "No drop known yet" },
        },
    },
    {
        key = "kroldok", name = "Krol'dok Battlegear", place = "Krol'dok Stronghold", levels = "40-41",
        pieces = {
            { 275006, "Krol'dok Warplate Helmet", "Head", "Nar'gurk, 32%" },
            { 287014, "Krol'dok Warplate Pauldrons", "Shoulder", "Shadowhide trash, 1-4%" },
            { 275005, "Krol'dok Warplate Chest", "Chest", "Nar'gurk, 27%" },
            { 287012, "Krol'dok Warplate Gauntlets", "Hands", "Trash, 1-4%" },
            { 287013, "Krol'dok Warplate Legplates", "Legs", "Trash, 1-3%" },
        },
    },
    {
        key = "defias", name = "Defias Enforcer's Garb", place = "Alcaz Prison", levels = "48-50",
        pieces = {
            { 287019, "Defias Enforcer's Mask", "Head", "Alcaz Jailers, up to 12%" },
            { 276741, "Defias Enforcer's Shoulderpads", "Shoulder", "The Questioner, 31%" },
            { 287020, "Defias Enforcer's Chest", "Chest", "Trash, 1-4%" },
            { 276746, "Defias Enforcer's Legguards", "Legs", "Blazeroar, 36%" },
            { 287021, "Defias Enforcer's Prowlers", "Feet", "Trash, 1-4%" },
        },
    },
    {
        key = "partners", name = "Partners in Crime", place = "The Deadmines and unknown", levels = "17 and 60",
        pieces = {
            { 284715, "First Mate Band", "Ring", "Mr. Smite (The Deadmines), 23%" },
            { 284716, "Band of the Better Half", "Ring", "No source known yet" },
        },
    },
}
