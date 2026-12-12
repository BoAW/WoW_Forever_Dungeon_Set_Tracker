local _, ns = ...

-- Where to get each item in data.lua, by item ID, as each item's page for WoW Forever lists it.
-- Each kind is a list of { name, zone or nil, chance in percent or nil }, best first; total is
-- how many the page lists, when more than the ones kept here.
--   droppedBy         the mobs that drop the item
--   containedIn       the containers the item is found in
--   disenchantedFrom  the items it is disenchanted from
--   soldBy            the vendors that sell it
--   createdBy         the profession that makes it, or the spell when no profession does
-- The names stay in English, as the boss names in data.lua do.
-- Whether an item can be bought in the auction house is asked of the game, not kept here.
ns.ITEM_SOURCES = {
    -- Beaststalker's Belt
    [16680] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 8.73 }, { "Rage Talon Dragon Guard", "Blackrock Spire", 7.82 }, { "Smolderthorn Headhunter", "Blackrock Spire", 4.67 }, { "Scarshield Raider", "Blackrock Spire", 2.71 }, { "Bloodaxe Raider", "Blackrock Spire", 2.09 }, total = 7 } },
    -- Beaststalker's Bindings
    [16681] = { droppedBy = { { "Rage Talon Dragonspawn", "Blackrock Spire", 6.09 }, { "Crimson Defender", "Stratholme", 5.14 }, { "Ghoul Ravener", "Stratholme", 4.5 }, { "Fleshflayer Ghoul", "Stratholme", 4.43 } } },
    -- Beaststalker's Gloves
    [16676] = { droppedBy = { { "War Master Voone", "Blackrock Spire", 14.88 } } },
    -- Beaststalker's Boots
    [16675] = { droppedBy = { { "Nerub'enkan", "Stratholme", 15.66 } } },
    -- Beaststalker's Mantle
    [16679] = { droppedBy = { { "Overlord Wyrmthalak", "Blackrock Spire", 13.54 } } },
    -- Beaststalker's Cap
    [16677] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.51 } } },
    -- Beaststalker's Tunic
    [16674] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 10.04 } } },
    -- Beaststalker's Pants
    [16678] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.02 } } },
    -- Belt of Valor
    [16736] = { droppedBy = { { "Patchwork Horror", "Stratholme", 5.9 }, { "Bile Spewer", "Stratholme", 5.77 }, { "Venom Belcher", "Stratholme", 5.53 }, { "Smolderthorn Berserker", "Blackrock Spire", 4.85 } } },
    -- Bracers of Valor
    [16735] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 9.48 }, { "Blackhand Iron Guard", "Blackrock Spire", 8.77 }, { "Smolderthorn Axe Thrower", "Blackrock Spire", 4.98 }, { "Scarshield Legionnaire", "Blackrock Spire", 2.82 }, { "Firebrand Legionnaire", "Blackrock Spire", 2.63 }, total = 7 } },
    -- Gauntlets of Valor
    [16737] = { droppedBy = { { "Ramstein the Gorger", "Stratholme", 15.82 } } },
    -- Boots of Valor
    [16734] = { droppedBy = { { "Kirtonos the Herald", "Scholomance", 22.41 } } },
    -- Spaulders of Valor
    [16733] = { droppedBy = { { "Warchief Rend Blackhand", "Blackrock Spire", 18.38 } } },
    -- Helm of Valor
    [16731] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.9 } } },
    -- Breastplate of Valor
    [16730] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 9.88 } } },
    -- Legplates of Valor
    [16732] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.37 } } },
    -- Lightforge Belt
    [16723] = { droppedBy = { { "Rockwing Gargoyle", "Stratholme", 7.72 }, { "Rockwing Screecher", "Stratholme", 6.57 }, { "Crimson Guardsman", "Stratholme", 5.08 }, { "Crimson Gallant", "Stratholme", 4.74 }, { "Crimson Elite", "Western Plaguelands", 0.95 } } },
    -- Lightforge Bracers
    [16722] = { droppedBy = { { "Risen Protector", "Scholomance", 7.15 }, { "Risen Warrior", "Scholomance", 4.9 }, { "Lord Alexei Barov", "Scholomance", 4.33 } } },
    -- Lightforge Gauntlets
    [16724] = { droppedBy = { { "Timmy the Cruel", "Stratholme", 18.28 } } },
    -- Lightforge Boots
    [16725] = { droppedBy = { { "Grand Crusader Dathrohan", "Stratholme", 17.97 }, { "Balnazzar", "Stratholme" } } },
    -- Lightforge Spaulders
    [16729] = { droppedBy = { { "The Beast", "Blackrock Spire", 18.83 } } },
    -- Lightforge Helm
    [16727] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.05 } } },
    -- Lightforge Breastplate
    [16726] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 9.72 } } },
    -- Lightforge Legplates
    [16728] = { droppedBy = { { "Baron Rivendare", "Stratholme", 8.53 } } },
    -- Shadowcraft Belt
    [16713] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 9.65 }, { "Blackhand Assassin", "Blackrock Spire", 7.66 }, { "Smolderthorn Shadow Hunter", "Blackrock Spire", 5.35 }, { "Scarshield Legionnaire", "Blackrock Spire", 2.83 }, { "Firebrand Legionnaire", "Blackrock Spire", 2.78 }, total = 7 } },
    -- Shadowcraft Bracers
    [16710] = { droppedBy = { { "Scholomance Occultist", "Scholomance", 4.33 }, { "Instructor Malicia", "Scholomance", 4.2 }, { "Plague Ghoul", "Stratholme", 4.09 }, { "Risen Construct", "Scholomance", 3.26 }, { "Dark Shade" } } },
    -- Shadowcraft Gloves
    [16712] = { droppedBy = { { "Shadow Hunter Vosh'gajin", "Blackrock Spire", 17.03 } } },
    -- Shadowcraft Boots
    [16711] = { droppedBy = { { "Rattlegore", "Scholomance", 18.49 } } },
    -- Shadowcraft Spaulders
    [16708] = { droppedBy = { { "Cannon Master Willey", "Stratholme", 15.15 } } },
    -- Shadowcraft Cap
    [16707] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 10.04 } } },
    -- Shadowcraft Tunic
    [16721] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 10.02 } } },
    -- Shadowcraft Pants
    [16709] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.87 } } },
    -- Devout Belt
    [16696] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 9.19 }, { "Blackhand Summoner", "Blackrock Spire", 7.15 }, { "Firebrand Dreadweaver", "Blackrock Spire", 3.88 }, { "Smolderthorn Shadow Priest", "Blackrock Spire", 3.77 }, { "Scarshield Spellbinder", "Blackrock Spire", 2.3 }, total = 7 } },
    -- Devout Bracers
    [16697] = { droppedBy = { { "Crimson Priest", "Stratholme", 6.37 }, { "Crimson Initiate", "Stratholme", 4.81 }, { "Crimson Conjuror", "Stratholme", 2.18 }, { "Thuzadin Necromancer", "Stratholme", 2.14 }, { "Thuzadin Shadowcaster", "Stratholme", 2.04 } } },
    -- Devout Gloves
    [16692] = { droppedBy = { { "Archivist Galford", "Stratholme", 18.5 } } },
    -- Devout Sandals
    [16691] = { droppedBy = { { "Maleki the Pallid", "Stratholme", 17.3 } } },
    -- Devout Mantle
    [16695] = { droppedBy = { { "Solakar Flamewreath", "Blackrock Spire", 18.54 } } },
    -- Devout Crown
    [16693] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.31 } } },
    -- Devout Robe
    [16690] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 10.27 } } },
    -- Devout Skirt
    [16694] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.47 } } },
    -- Cord of Elements
    [16673] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 8.53 }, { "Rage Talon Flamescale", "Blackrock Spire", 5.8 }, { "Smolderthorn Witch Doctor", "Blackrock Spire", 3.95 }, { "Firebrand Pyromancer", "Blackrock Spire", 2.87 }, { "Scarshield Warlock", "Blackrock Spire", 2.08 }, total = 7 } },
    -- Bindings of Elements
    [16671] = { droppedBy = { { "Crimson Monk", "Stratholme", 6.25 }, { "Crypt Beast", "Stratholme", 5.62 }, { "Crypt Crawler", "Stratholme", 5.32 }, { "Splintered Skeleton", "Scholomance", 4.42 } } },
    -- Gauntlets of Elements
    [16672] = { droppedBy = { { "Pyroguard Emberseer", "Blackrock Spire", 19.16 } } },
    -- Boots of Elements
    [16670] = { droppedBy = { { "Highlord Omokk", "Blackrock Spire", 16.93 } } },
    -- Pauldrons of Elements
    [16669] = { droppedBy = { { "Gyth", "Blackrock Spire", 19.8 } } },
    -- Coif of Elements
    [16667] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.09 } } },
    -- Vest of Elements
    [16666] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 9.47 } } },
    -- Kilt of Elements
    [16668] = { droppedBy = { { "Baron Rivendare", "Stratholme", 10.03 } } },
    -- Magister's Belt
    [16685] = { droppedBy = { { "Crimson Battle Mage", "Stratholme", 5.5 }, { "Crimson Sorcerer", "Stratholme", 4.35 }, { "Smolderthorn Mystic", "Blackrock Spire", 4.09 }, { "Scholomance Adept", "Scholomance", 3.92 }, { "Thuzadin Necromancer", "Stratholme", 2.15 }, total = 7 } },
    -- Magister's Bindings
    [16683] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 9.86 }, { "Rage Talon Fire Tongue", "Blackrock Spire", 6.25 }, { "Firebrand Pyromancer", "Blackrock Spire", 3.55 }, { "Scarshield Spellbinder", "Blackrock Spire", 2.47 }, { "Bloodaxe Evoker", "Blackrock Spire", 1.99 }, total = 6 } },
    -- Magister's Gloves
    [16684] = { droppedBy = { { "Doctor Theolen Krastinov", "Scholomance", 17.39 }, { "Scholomance Adept", "Scholomance", 1.1 } } },
    -- Magister's Boots
    [16682] = { droppedBy = { { "Hearthsinger Forresten", "Stratholme", 18.17 } } },
    -- Magister's Mantle
    [16689] = { droppedBy = { { "Ras Frostwhisper", "Scholomance", 17.37 } } },
    -- Magister's Crown
    [16686] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.49 } } },
    -- Magister's Robes
    [16688] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 10.3 } } },
    -- Magister's Leggings
    [16687] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.57 } } },
    -- Dreadmist Belt
    [16702] = { droppedBy = { { "Scholomance Necromancer", "Scholomance", 3.03 }, { "Crimson Conjuror", "Stratholme", 2.44 }, { "Thuzadin Shadowcaster", "Stratholme", 1.97 }, { "Thuzadin Necromancer", "Stratholme", 1.96 }, { "Crimson Sorcerer", "Stratholme", 1.08 } } },
    -- Dreadmist Bracers
    [16703] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 9.68 }, { "Blackhand Dreadweaver", "Blackrock Spire", 7.47 }, { "Firebrand Dreadweaver", "Blackrock Spire", 3.88 }, { "Summoned Blackhand Dreadweaver", "Blackrock Spire", 3.85 }, { "Smolderthorn Seer", "Blackrock Spire", 3.71 }, total = 8 } },
    -- Dreadmist Wraps
    [16705] = { droppedBy = { { "Lorekeeper Polkelt", "Scholomance", 18.98 }, { "Scholomance Necromancer", "Scholomance", 1 } } },
    -- Dreadmist Sandals
    [16704] = { droppedBy = { { "Baroness Anastari", "Stratholme", 16.09 } } },
    -- Dreadmist Mantle
    [16701] = { droppedBy = { { "Jandice Barov", "Scholomance", 17.4 } } },
    -- Dreadmist Mask
    [16698] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.97 } } },
    -- Dreadmist Robe
    [16700] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 9.74 } } },
    -- Dreadmist Leggings
    [16699] = { droppedBy = { { "Baron Rivendare", "Stratholme", 9.81 } } },
    -- Wildheart Belt
    [16716] = { droppedBy = { { "Quartermaster Zigris", "Blackrock Spire", 10.31 }, { "Scholomance Handler", "Scholomance", 5.38 }, { "The Ravenian", "Scholomance", 4.85 }, { "Spectral Teacher", "Scholomance", 3.74 }, { "Scarshield Raider", "Blackrock Spire", 2.66 }, total = 7 } },
    -- Wildheart Bracers
    [16714] = { droppedBy = { { "Crimson Inquisitor", "Stratholme", 4.27 }, { "Shrieking Banshee", "Stratholme", 3.74 }, { "Wailing Banshee", "Stratholme", 3.43 }, { "Diseased Ghoul", "Scholomance", 3.25 } } },
    -- Wildheart Gloves
    [16717] = { droppedBy = { { "The Unforgiven", "Stratholme", 18.35 } } },
    -- Wildheart Boots
    [16715] = { droppedBy = { { "Mother Smolderweb", "Blackrock Spire", 13.24 } } },
    -- Wildheart Spaulders
    [16718] = { droppedBy = { { "Gizrul the Slavener", "Blackrock Spire", 17.69 } } },
    -- Wildheart Cowl
    [16720] = { droppedBy = { { "Darkmaster Gandling", "Scholomance", 9.53 } } },
    -- Wildheart Vest
    [16706] = { droppedBy = { { "General Drakkisath", "Blackrock Spire", 10.02 } } },
    -- Wildheart Kilt
    [16719] = { droppedBy = { { "Baron Rivendare", "Stratholme", 8.99 } } },
    -- Starbreeze Village Relic
    [22227] = { droppedBy = { { "Frostmaul Preserver", "Winterspring", 2.24 }, { "Frostmaul Giant", "Winterspring", 1.81 } } },
    -- Druidical Remains
    [22226] = { droppedBy = { { "Hive'Regal Burrower", "Silithus", 15.38 }, { "Hive'Regal Spitfire", "Silithus", 12.37 }, { "Hive'Regal Slavemaker", "Silithus", 9.8 }, { "Hive'Regal Hive Lord", "Silithus", 8.76 }, { "Hive'Regal Ambusher", "Silithus", 8.33 } } },
    -- Soul Ashes of the Banished
    [22229] = { droppedBy = { { "Writhing Mage", "Hillsbrad Foothills", 9.84 }, { "Cursed Paladin", "Hillsbrad Foothills", 7.81 }, { "Cursed Justicar", "Hillsbrad Foothills", 7.5 }, { "Condemned Cleric", "Hillsbrad Foothills", 6.9 }, { "Condemned Monk", "Hillsbrad Foothills", 6.76 }, total = 6 } },
    -- Brilliant Sword of Zealotry
    [22228] = { droppedBy = { { "Scarlet Praetorian", "Eastern Plaguelands", 4.25 }, { "Scarlet Praetorian", "Scarlet Enclave" } } },
    -- Winterspring Blood Sample
    [21928] = { droppedBy = { { "Shardtooth Mauler", "Winterspring", 21.73 }, { "Frostsaber", "Winterspring", 20.55 }, { "Elder Shardtooth", "Winterspring", 17.37 }, { "Frostsaber Stalker", "Winterspring", 16.83 }, { "Frostsaber Cub", "Winterspring", 15.63 }, total = 11 } },
    -- Silithus Venom Sample
    [22381] = { droppedBy = { { "Stonelash Pincer", "Silithus", 25.49 }, { "Sand Skitterer", "Silithus", 21.5 }, { "Stonelash Flayer", "Silithus", 17.2 }, { "Rock Stalker", "Silithus", 14.05 }, { "Stonelash Scorpid", "Silithus", 12.75 } } },
    -- Delicate Arcanite Converter
    [16006] = { createdBy = { { "Engineering" } } },
    -- Greater Eternal Essence
    [16203] = { droppedBy = { { "Nathanos Blightcaller", "Eastern Plaguelands", 2.7 }, { "Gri'lek", "Zul'Gurub", 1.2 }, { "Maexxna", "Naxxramas", 0.99 }, { "Arch Druid Fandral Staghelm", "Darnassus" }, { "Vish Kozus", "Silithus" }, total = 31 }, containedIn = { { "Damaged Undermine Supply Crate", nil, 9.23 }, { "Undermine Satchel", nil, 2.71 } }, disenchantedFrom = { { "Ogre Toothpick Shooter", nil, 100 }, { "Demon's Claw", nil, 100 }, { "Skullcracking Mace", nil, 100 }, { "Brutehammer", nil, 100 }, { "Ichor Spitter", nil, 100 }, total = 400 }, createdBy = { { "Greater Eternal Essence" } } },
    -- Stonescale Oil
    [13423] = { createdBy = { { "Alchemy" } } },
    -- Volcanic Ash
    [22338] = { droppedBy = { { "Franklin the Friendly", "Burning Steppes", 1.64 }, { "Terrorspark", "Burning Steppes", 1.02 } }, containedIn = { { "Volcanic Ash", "Burning Steppes", 100 } } },
    -- Scorched Ectoplasm
    [21937] = { droppedBy = { { "Tortured Sentinel", "Silithus", 52.99 }, { "Tortured Druid", "Silithus", 52.24 } } },
    -- Frozen Ectoplasm
    [21936] = { droppedBy = { { "Suffering Highborne", "Winterspring", 57.66 }, { "Anguished Highborne", "Winterspring", 54.34 } } },
    -- Stable Ectoplasm
    [21935] = { droppedBy = { { "Death Singer", "Eastern Plaguelands", 51.37 }, { "Hate Shrieker", "Eastern Plaguelands", 46.57 }, { "Eyeless Watcher", "Eastern Plaguelands", 43.44 }, { "Torn Screamer", "Eastern Plaguelands", 31.29 }, { "Unseen Servant", "Eastern Plaguelands", 26.51 } } },
    -- Goblin Rocket Fuel
    [9061] = { droppedBy = { { "7:XT", "Badlands", 2.02 }, { "Tinkerer Gizlock", "Maraudon", 0.29 }, { "Duke Hydraxis", "Azshara" } }, containedIn = { { "Mux's Quality Goods", nil, 81.76 }, { "Heavy Crate", nil, 5.39 } }, createdBy = { { "Alchemy" } } },
    -- Magma Core
    [21938] = { droppedBy = { { "Magma Lord Bokk", "Burning Steppes", 100 } } },
    -- Fel Elemental Rod
    [21939] = { soldBy = { { "Vi'el", "Winterspring" } } },
    -- Dark Iron Bar
    [11371] = { createdBy = { { "Mining" } } },
    -- Enchanted Leather
    [12810] = { soldBy = { { "Lhara", "Mulgore" } }, createdBy = { { "Enchanting" } } },
    -- Mooncloth
    [14342] = { createdBy = { { "Tailoring" } } },
    -- Cured Rugged Hide
    [15407] = { createdBy = { { "Leatherworking" } } },
    -- Ogre Warbeads
    [21982] = { droppedBy = { { "Gordok Mage-Lord", "Dire Maul", 28.19 }, { "Urok Enforcer", "Blackrock Spire", 25 }, { "Gordok Brute", "Dire Maul", 24.01 }, { "Urok Ogre Magus", "Blackrock Spire", 20 }, { "Gordok Warlock", "Dire Maul", 19.88 }, total = 24 } },
    -- Jeering Spectre's Essence
    [22224] = { droppedBy = { { "Revanchion", "Dire Maul", 11.11 }, { "Eldreth Apparition", "Dire Maul", 3.22 }, { "Eldreth Spectre", "Dire Maul", 2.52 }, { "Eldreth Spirit", "Dire Maul", 1.7 }, { "Eldreth Phantasm", "Dire Maul", 1.52 }, total = 9 } },
    -- Large Brilliant Shard
    [14344] = { containedIn = { { "Damaged Undermine Supply Crate", nil, 10.77 }, { "Undermine Satchel", nil, 2.71 } }, disenchantedFrom = { { "Magister's Belt", nil, 100 }, { "Beaststalker's Bindings", nil, 100 }, { "Totem of Sustaining", nil, 100 }, { "Shadowcraft Bracers", nil, 100 }, { "Libram of Divinity", nil, 100 }, total = 400 } },
    -- Dark Rune
    [20520] = { droppedBy = { { "Lady Illucia Barov", "Scholomance", 51.37 }, { "The Ravenian", "Scholomance", 49.8 }, { "Instructor Malicia", "Scholomance", 48.47 }, { "Lorekeeper Polkelt", "Scholomance", 45.27 }, { "Scholomance Necromancer", "Scholomance", 33.85 }, total = 6 }, containedIn = { { "Raid Consumables", nil, 92.31 }, { "Damaged Undermine Supply Crate", nil, 9.23 } } },
    -- Top Piece of Lord Valthalak's Amulet
    [22047] = { droppedBy = { { "Theldren", "Blackrock Depths", 100 } }, createdBy = { { "Create Replacement Top Piece of Lord Valthalak's Amulet" } } },
    -- Incendicite of Incendius
    [21987] = { droppedBy = { { "Lord Incendius", "Blackrock Depths", 2.8 } } },
    -- Ember of Emberseer
    [21988] = { droppedBy = { { "Pyroguard Emberseer", "Blackrock Spire", 1.66 } } },
    -- Hallowed Brazier
    [22014] = { soldBy = { { "Quartermaster Miranda Breechlock", "Eastern Plaguelands" }, { "Argent Quartermaster Hasana", "Tirisfal Glades" }, { "Argent Quartermaster Lightspark", "Western Plaguelands" } } },
    -- Bloodkelp
    [22094] = { droppedBy = { { "Strashaz Sorceress", "Dustwallow Marsh", 30.22 }, { "Strashaz Siren", "Dustwallow Marsh", 28.92 }, { "Strashaz Warrior", "Dustwallow Marsh", 27.52 }, { "Strashaz Myrmidon", "Dustwallow Marsh", 25.05 }, { "Strashaz Serpent Guard", "Dustwallow Marsh", 25 }, total = 6 }, containedIn = { { "Basket of Bloodkelp", "Dustwallow Marsh", 100 } } },
    -- Flask of Supreme Power
    [13512] = { containedIn = { { "Raid Consumables", nil, 92.31 } }, createdBy = { { "Alchemy" } } },
    -- Blackrock Bracer
    [22138] = { droppedBy = { { "Blackhand Veteran", "Blackrock Spire", 5.14 }, { "Blackhand Summoner", "Blackrock Spire", 4.25 }, { "Blackhand Dreadweaver", "Blackrock Spire", 4.15 }, { "Blackhand Dragon Handler", "Blackrock Spire", 3.99 }, { "Blackhand Elite", "Blackrock Spire", 3.58 }, total = 35 } },
}
