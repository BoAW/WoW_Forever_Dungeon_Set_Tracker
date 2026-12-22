# Dungeon Set Tracker

A World of Warcraft addon that tracks the Dungeon Set 2 (Tier 0.5) quest chain and the new dungeon sets.

The window shows the quest chain for your class in its four parts: which quests are done, which are in your quest log, and the items each quest needs, with how many you have. For the new dungeon sets it shows each piece, where it drops, and whether you have it.

## Features

- **The quest chain** - the quest chain for a class's Dungeon Set 2 in four parts, with the pieces each part gives.
- **Items** - click a quest to fold out the items it needs, with how many you have in your bags and bank and how many the quest needs. A finished quest has a tick by each item. The gold a quest costs is shown too.
- **Parts** - click a part's heading to fold the whole part in or out.
- **Item tooltips** - an item a quest in the chain needs says so in its tooltip, with the name of the quest, until the character you are playing has done that quest.
- **Where to get an item** - under each item still needed: who drops it, what it is found in, what it is disenchanted from, who sells it, which profession makes it, and whether it can be bought in the auction house.
- **The new dungeon sets** - each piece of a set with where it drops, and whether you have it in your bags or bank or wear it.
- **Your characters** - each character you have played with the addon on, and how far it has come. Another character's list is from the last time you played it.
- **Lists with ticks** - a list for each class, and lists with a name you give them, for example for a friend, where you tick the quests or pieces yourself. Reset removes every tick in a list, so you can start again.
- **Quick clicks** - Alt-click a quest to track it, Ctrl-click to open it in the quest log, and Shift-click an item or a quest to put its name in the auction house search field or the chat.
- **Minimap button** - the helmet button on the edge of the minimap opens and closes the window. Drag it to move it.
- **Text size** - the Aa button in the title bar chooses the size of the text in the window. The window grows with the text.
- **Options page** - the Dungeon Set Tracker page in the game's options: the profile in use, the minimap button, the text size, and which characters and sets are shown.
- **Profiles** - all characters use the shared profile, or a character can have its own.
- **Help** - a Help page under Dungeon Set Tracker on the options page explains the window. The ? button in the window opens it.
- **Languages** - English, German, French, Korean, Brazilian Portuguese, Russian and Chinese (simplified and traditional).

## Installation

1. Download the latest release zip.
2. Unpack it into the game's `Interface\AddOns` folder, so the addon ends up in `Interface\AddOns\dungeon_set_tracker`.
3. Start the game, or type `/reload` if it is already running.

## How to use

1. Type `/dst` or click the helmet button on the minimap to open the window.
2. Choose a character or a list in the Showing field, and the quest chain or a dungeon set in the Set field.
3. Open your bank once, so the items in it are counted too.

## Commands

| Command | What it does |
| --- | --- |
| `/dst` | Opens and closes the window. |
| `/dst options` | Opens the options page. |

## Files

| File | What it does |
| --- | --- |
| `dungeon_set_tracker.toc` | The addon's name, version and the files it loads. |
| `locales/` | The texts in each language. `enUS.lua` holds the English texts in groups, such as `L.Options.ShowMinimapButton`; the file for the game's language replaces the ones it translates, and a text without a translation is shown in English. |
| `data.lua` | The quest chain for each class, and the new dungeon sets with where each piece drops. |
| `sources.lua` | Where to get each item: who drops it, what it is found in, what it is disenchanted from, who sells it and which profession makes it. |
| `dungeon_set_tracker.lua` | The window, the quest and item counts, your characters, the lists with ticks, the profiles and the `/dst` command. |
| `options.lua` | The options page and its Help page. |
| `minimap_button.lua` | The helmet button on the edge of the minimap. |

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
