local addonName, ns = ...
local L = ns.L

local WINDOW_WIDTH = 380
local WINDOW_HEIGHT = 520
local PADDING = 14
local LINE_HEIGHT = 16

local ICON_DONE = "|TInterface\\RaidFrame\\ReadyCheck-Ready:14|t"
local ICON_IN_LOG = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:14|t"
local ICON_MISSING = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:14|t"

local COLOUR_HEADER = "|cffffd100"
local COLOUR_DONE = "|cff40c040"
local COLOUR_IN_LOG = "|cffffffff"
local COLOUR_MISSING = "|cff9d9d9d"
local COLOUR_ENOUGH = "|cff40c040"
local COLOUR_SHORT = "|cffff6060"
local COLOUR_NOTE = "|cffc0c0c0"

-- The classes in the order the menu shows them.
local CLASS_ORDER = { "DRUID", "HUNTER", "MAGE", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }

local window, scrollChild, scroll, selector, setSelector, renameButton, deleteButton, resetButton, infoText
local lines = {}

local function GetClassName(classFile)
    return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classFile])
        or (classFile:sub(1, 1) .. classFile:sub(2):lower())
end

-- On Forever, UnitName gives the surname as its second value; several characters can share a
-- first name, so the full name is what tells them apart.
local function GetFullName()
    local first, surname = UnitName("player")
    if type(surname) == "string" and surname ~= "" then
        return first .. " " .. surname
    end
    return first
end

local function GetRealm()
    return (GetNormalizedRealmName and GetNormalizedRealmName()) or GetRealmName() or ""
end

local function GetCharacterKey()
    return GetFullName() .. "-" .. GetRealm()
end

-- Earlier versions saved a character under its first name alone. Its saved progress moves to
-- the full-name key the first time it logs in with this version.
local function MoveOldCharacterKey()
    local oldKey = UnitName("player") .. "-" .. GetRealm()
    local newKey = GetCharacterKey()
    local characters = DungeonSetTrackerDB.characters
    if oldKey ~= newKey and characters[oldKey] and not characters[newKey] then
        characters[newKey] = characters[oldKey]
        characters[newKey].name = GetFullName()
        characters[oldKey] = nil
        local shared = DungeonSetTrackerDB.profile
        if shared and shared.hiddenCharacters and shared.hiddenCharacters[oldKey] then
            shared.hiddenCharacters[newKey] = true
            shared.hiddenCharacters[oldKey] = nil
        end
    end
end

-- Profiles -------------------------------------------------------------------------------------
-- The options (minimap button, text size, hidden characters, hidden sets) are kept in a profile: the shared
-- one, or one for the character you are logged in as.

-- The Set field's key for the Dungeon Set 2 quest chain; the dungeon sets use their own keys.
local QUEST_CHAIN_SET = "questchain"
ns.QUEST_CHAIN_SET = QUEST_CHAIN_SET

local function FillProfile(profile)
    profile.hiddenCharacters = profile.hiddenCharacters or {}
    profile.hiddenSets = profile.hiddenSets or {}
    return profile
end

local function GetProfile()
    if DungeonSetTrackerCharDB.ownProfile and DungeonSetTrackerCharDB.profile then
        return FillProfile(DungeonSetTrackerCharDB.profile)
    end
    return FillProfile(DungeonSetTrackerDB.profile)
end

-- Whether the character you are logged in as uses its own profile; it is listed in the shared
-- data too, so the options page can say which characters use the shared profile.
local function SetOwnProfile(own)
    if own and not DungeonSetTrackerCharDB.profile then
        local shared = FillProfile(DungeonSetTrackerDB.profile)
        DungeonSetTrackerCharDB.profile = {
            hideMinimapButton = shared.hideMinimapButton,
            textSize = shared.textSize,
            hiddenCharacters = CopyTable(shared.hiddenCharacters),
            hiddenSets = CopyTable(shared.hiddenSets),
        }
    end
    DungeonSetTrackerCharDB.ownProfile = own or nil
    DungeonSetTrackerDB.ownProfileCharacters[GetCharacterKey()] = own or nil
end

local function IsCharacterShown(key)
    return not GetProfile().hiddenCharacters[key]
end

local function IsSetShown(key)
    return not GetProfile().hiddenSets[key]
end

ns.GetCharacterKey = GetCharacterKey
ns.GetFullName = GetFullName
ns.GetProfile = GetProfile
ns.SetOwnProfile = SetOwnProfile

-- Text size ----------------------------------------------------------------------------------
-- The text sizes to choose from, kept in the profile: the window's own text, or a size in
-- points as in the chat. The windows are scaled so their text gets the chosen size; their
-- buttons, rows and width follow the text.
local TEXT_POINTS = { 12, 14, 16, 18, 20 }

-- The size in points of the window's own text.
local function GetStandardSize()
    local _, size = GameFontHighlight:GetFont()
    return size and math.floor(size + 0.5) or 0
end

local function GetTextScale()
    local size = tonumber(GetProfile().textSize)
    local _, standardSize = GameFontHighlight:GetFont()
    if size and standardSize and standardSize > 0 then
        return size / standardSize
    end
    return 1
end

-- The chosen size; a size in points the same as the window's own text counts as that text.
local function GetChosenTextSize()
    local value = GetProfile().textSize or "standard"
    if tonumber(value) == GetStandardSize() then
        return "standard"
    end
    return value
end

-- The sizes the menus offer, smallest first: the window's own text is shown with its size in
-- points, as the chat does, and a size the same as it is not offered twice.
local function GetTextSizes()
    local standard = GetStandardSize()
    local sizes = { { value = "standard", label = standard .. " pt", points = standard } }
    for _, points in ipairs(TEXT_POINTS) do
        if points ~= standard then
            table.insert(sizes, { value = tostring(points), label = points .. " pt", points = points })
        end
    end
    table.sort(sizes, function(a, b) return a.points < b.points end)
    return sizes
end

-- The label of the chosen size, for the options page.
local function GetTextSizeLabel()
    local value = GetChosenTextSize()
    if value == "standard" then
        return GetStandardSize() .. " pt"
    end
    return value .. " pt"
end

-- Adds the text sizes to a menu; choosing one keeps it in the profile and calls onChosen.
local function AddTextSizeChoices(root, onChosen)
    for _, size in ipairs(GetTextSizes()) do
        root:CreateRadio(size.label, function()
            return GetChosenTextSize() == size.value
        end, function()
            GetProfile().textSize = size.value ~= "standard" and size.value or nil
            ns.ApplyTextSize()
            if onChosen then
                onChosen()
            end
        end)
    end
end

ns.GetTextSizeLabel = GetTextSizeLabel
ns.AddTextSizeChoices = AddTextSizeChoices

local function StepKey(partIndex, stepIndex)
    return partIndex .. "." .. stepIndex
end

-- Quest state of the character you are logged in as -----------------------------------------

local function IsCompleted(id)
    return C_QuestLog.IsQuestFlaggedCompleted(id) and true or false
end

local function IsInLog(id)
    if C_QuestLog.GetLogIndexForQuestID then
        return C_QuestLog.GetLogIndexForQuestID(id) ~= nil
    end
    for index = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(index)
        if info and not info.isHeader and info.questID == id then
            return true
        end
    end
    return false
end

local function AnyCompleted(ids)
    for _, id in ipairs(ids) do
        if IsCompleted(id) then
            return true
        end
    end
    return false
end

local function AnyInLog(ids)
    for _, id in ipairs(ids) do
        if IsInLog(id) then
            return true
        end
    end
    return false
end

-- The number of the class's version of Bodley's quests, or nil when not known yet. What the game
-- has shown (see LearnClassGroup) comes before the number in data.lua, which may be a guess.
local function GetClassGroup(class)
    return class and ((DungeonSetTrackerDB.bodleyGroups or {})[class.file] or class.group)
end

-- The class of the character you are logged in as gets the version it has in the quest log, or
-- whose item it has in its bags (the items only drop while the quest is taken).
local function LearnClassGroup(step, class)
    if not class then
        return
    end
    local getCount = (C_Item and C_Item.GetItemCount) or GetItemCount
    for index, variant in ipairs(step.variants) do
        local found = AnyInLog(variant.ids)
        for _, item in ipairs(variant.items or {}) do
            if (getCount(item[1]) or 0) > 0 then
                found = true
            end
        end
        if found then
            DungeonSetTrackerDB.bodleyGroups = DungeonSetTrackerDB.bodleyGroups or {}
            DungeonSetTrackerDB.bodleyGroups[class.file] = index
            return
        end
    end
end

-- The game can flag several versions of a step as completed when one is turned in, so the
-- version is taken from the class, never from the completed flags.
local function GetVariantState(step, class)
    LearnClassGroup(step, class)
    local group = GetClassGroup(class)
    if group then
        local variant = step.variants[group]
        if AnyCompleted(variant.ids) then
            return "done", variant
        elseif AnyInLog(variant.ids) then
            return "inLog", variant
        end
        return "missing", variant
    end
    for _, variant in ipairs(step.variants) do
        if AnyCompleted(variant.ids) then
            return "done"
        end
    end
    return "missing"
end

-- Returns "done", "inLog" or "missing", and for a random step the class's variant when known.
local function GetStepState(step, class)
    if step.variants then
        return GetVariantState(step, class)
    end
    local ids = step.ids or class.quests[step.classQuest]
    if AnyCompleted(ids) then
        return "done"
    elseif AnyInLog(ids) then
        return "inLog"
    end
    return "missing"
end

-- Item counts: the bags are read live; the bank only while it is open, so its counts are kept
-- per character from the last visit.

local GetItemCountFn = (C_Item and C_Item.GetItemCount) or GetItemCount
local bankOpen = false

local function ScanBank()
    local counts = {}
    local bags = { BANK_CONTAINER or -1 }
    local first = (NUM_BAG_SLOTS or 4) + 1
    for bag = first, first + (NUM_BANKBAGSLOTS or 6) - 1 do
        table.insert(bags, bag)
    end
    for _, bag in ipairs(bags) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                counts[info.itemID] = (counts[info.itemID] or 0) + (info.stackCount or 1)
            end
        end
    end
    DungeonSetTrackerCharDB.bank = counts
    DungeonSetTrackerCharDB.bankScanned = true
end

local function GetCount(itemID)
    local bags = GetItemCountFn(itemID) or 0
    local bank = DungeonSetTrackerCharDB.bank[itemID] or 0
    return bags + bank
end

-- A dungeon set piece is owned when it is in the bags or the bank, or worn.
local IsEquippedItemFn = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem

local function OwnsPiece(itemID)
    return GetCount(itemID) > 0 or (IsEquippedItemFn and IsEquippedItemFn(itemID)) or false
end

-- Item names come from the game, so they are in the game's language; the English name in
-- data.lua is shown until the game has sent the item.
local function ItemName(itemID, fallback)
    local name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID))
        or (GetItemInfo and GetItemInfo(itemID))
    return name or fallback
end
ns.ItemName = ItemName

-- Quest names come from the game too, when it has the quest; else the English name in data.lua.
-- A quest the game does not have yet is asked for, and the window is refreshed when it comes.
local getQuestTitle = C_QuestLog and C_QuestLog.GetTitleForQuestID
local requestQuest = C_QuestLog and C_QuestLog.RequestLoadQuestByID
local requestedQuests = {}

local function StepName(step, class)
    local ids = step.ids or (step.variants and step.variants[1].ids)
        or (step.classQuest and class and class.quests[step.classQuest])
    local questID = type(ids) == "table" and ids[1] or ids
    if getQuestTitle and type(questID) == "number" then
        local title = getQuestTitle(questID)
        if title and title ~= "" then
            return title
        end
        if requestQuest and not requestedQuests[questID] then
            requestedQuests[questID] = true
            requestQuest(questID)
        end
    end
    return step.name
end

-- The slot names in data.lua, shown with the game's own words for them.
local SLOT_NAMES = {
    Head = INVTYPE_HEAD, Shoulder = INVTYPE_SHOULDER, Chest = INVTYPE_CHEST, Wrist = INVTYPE_WRIST,
    Hands = INVTYPE_HAND, Waist = INVTYPE_WAIST, Legs = INVTYPE_LEGS, Feet = INVTYPE_FEET,
}

-- Where a set piece drops: the words the addon writes itself are translated; boss names stay as
-- they are in data.lua.
local function DropText(source)
    if source == "No drop known yet" then
        return L["No drop known yet"]
    end
    return (source:gsub("^Trash", L["Trash"]):gsub("up to", L["up to"]))
end

local function ResolveItem(item, class, faction)
    if item.d1 then
        local piece = class.d1[item.d1]
        return piece[1], 1, ItemName(piece[1], piece[2])
    elseif item.faction then
        local own = item.faction[faction] or item.faction.Alliance
        return own[1], own[2], ItemName(own[1], own[3])
    end
    return item[1], item[2], ItemName(item[1], item[3])
end

-- Your other characters ---------------------------------------------------------------------
-- The game shows quests and bags only for the character you are logged in as, so each
-- character's progress, item counts and gold are saved while you play it.

local function TakeSnapshot()
    MoveOldCharacterKey()
    local _, classFile = UnitClass("player")
    local class = ns.CLASSES[classFile]
    if not class then
        return
    end
    local faction = UnitFactionGroup("player")
    local steps, counts = {}, {}
    local function CountItems(items)
        for _, item in ipairs(items or {}) do
            local itemID = ResolveItem(item, class, faction)
            counts[itemID] = GetCount(itemID)
        end
    end
    for partIndex, part in ipairs(ns.PARTS) do
        for stepIndex, step in ipairs(part.steps) do
            local state, variant = GetStepState(step, class)
            if state ~= "missing" then
                local variantIndex
                for index, each in ipairs(step.variants or {}) do
                    if each == variant then
                        variantIndex = index
                    end
                end
                steps[StepKey(partIndex, stepIndex)] = { state, variantIndex }
            end
            CountItems(step.items)
            for _, each in ipairs(step.variants or {}) do
                CountItems(each.items)
            end
        end
    end
    for _, set in ipairs(ns.DUNGEON_SETS) do
        for _, piece in ipairs(set.pieces) do
            counts[piece[1]] = OwnsPiece(piece[1]) and 1 or 0
        end
    end
    DungeonSetTrackerDB.characters[GetCharacterKey()] = {
        name = GetFullName(),
        class = classFile,
        faction = faction,
        updated = time(),
        steps = steps,
        counts = counts,
        gold = floor(GetMoney() / 10000),
    }
end

-- Many events come at once (a quest turned in changes the log, the bags and the gold), so the
-- snapshot is taken once, a moment after the last of them.
local snapshotPending = false
local function ScheduleSnapshot()
    if snapshotPending then
        return
    end
    snapshotPending = true
    C_Timer.After(2, function()
        snapshotPending = false
        TakeSnapshot()
    end)
end

-- Views: what the window shows -------------------------------------------------------------
-- live: the character you are logged in as. snapshot: another of your characters, as last
-- saved. ticks: a list where you tick the quests yourself, one per class or one with a name.

local function LiveView()
    local _, classFile = UnitClass("player")
    local class = ns.CLASSES[classFile]
    return {
        kind = "live",
        classFile = classFile,
        class = class,
        faction = UnitFactionGroup("player"),
        title = GetFullName() .. " - " .. GetClassName(classFile) .. COLOUR_NOTE .. " (" .. L["this character"] .. ")|r",
        State = function(step)
            return GetStepState(step, class)
        end,
        Count = GetCount,
        Owns = OwnsPiece,
        Gold = function()
            return floor(GetMoney() / 10000)
        end,
    }
end

local function SnapshotView(character)
    return {
        kind = "snapshot",
        classFile = character.class,
        class = ns.CLASSES[character.class],
        faction = character.faction,
        character = character,
        title = character.name .. " - " .. GetClassName(character.class),
        State = function(step, key)
            local saved = character.steps[key]
            local group = GetClassGroup(ns.CLASSES[character.class])
            local variant = step.variants and step.variants[group or (saved and saved[2]) or 0]
            return saved and saved[1] or "missing", variant
        end,
        Count = function(itemID)
            return character.counts[itemID] or 0
        end,
        Owns = function(itemID)
            return (character.counts[itemID] or 0) > 0
        end,
        Gold = function()
            return character.gold or 0
        end,
    }
end

local function TicksView(classFile, ticks, title, list)
    return {
        kind = "ticks",
        classFile = classFile,
        class = ns.CLASSES[classFile],
        faction = UnitFactionGroup("player"),
        ticks = ticks,
        list = list,
        title = title,
        State = function(step, key)
            local group = GetClassGroup(ns.CLASSES[classFile])
            return ticks[key] and "done" or "missing", step.variants and group and step.variants[group]
        end,
    }
end

local function ClassTicksView(classFile)
    DungeonSetTrackerDB.classTicks[classFile] = DungeonSetTrackerDB.classTicks[classFile] or {}
    return TicksView(classFile, DungeonSetTrackerDB.classTicks[classFile],
        GetClassName(classFile) .. COLOUR_NOTE .. " (" .. L["your ticks"] .. ")|r")
end

local function ListView(list)
    return TicksView(list.class, list.ticks, list.name .. " - " .. GetClassName(list.class), list)
end

-- The saved characters that are shown in the Showing field, sorted by name; the character you
-- are logged in as is included when it is not hidden.
local function GetShownCharacterKeys()
    local keys = {}
    for key, character in pairs(DungeonSetTrackerDB.characters) do
        if ns.CLASSES[character.class] and IsCharacterShown(key) then
            table.insert(keys, key)
        end
    end
    table.sort(keys, function(a, b)
        return DungeonSetTrackerDB.characters[a].name < DungeonSetTrackerDB.characters[b].name
    end)
    return keys
end

-- What the Showing field shows: the choice in the menu, or nil for the character you are logged
-- in as. When the choice no longer exists or is hidden, the character you are logged in as;
-- when that is hidden too, the first list in the menu.
local function GetSelected()
    local ownKey = GetCharacterKey()
    local selected = DungeonSetTrackerCharDB.selected
    if selected then
        if selected.kind == "char" and selected.key ~= ownKey then
            local character = DungeonSetTrackerDB.characters[selected.key]
            if character and ns.CLASSES[character.class] and IsCharacterShown(selected.key) then
                return selected
            end
        elseif selected.kind == "class" and ns.CLASSES[selected.class] then
            return selected
        elseif selected.kind == "list" then
            local list = DungeonSetTrackerDB.lists[selected.id]
            if list and ns.CLASSES[list.class] then
                return selected
            end
        end
    end
    if IsCharacterShown(ownKey) then
        return nil
    end
    for _, key in ipairs(GetShownCharacterKeys()) do
        if key ~= ownKey then
            return { kind = "char", key = key }
        end
    end
    return { kind = "class", class = CLASS_ORDER[1] }
end

local function GetView()
    local selected = GetSelected()
    if not selected then
        return LiveView()
    elseif selected.kind == "char" then
        return SnapshotView(DungeonSetTrackerDB.characters[selected.key])
    elseif selected.kind == "class" then
        return ClassTicksView(selected.class)
    end
    return ListView(DungeonSetTrackerDB.lists[selected.id])
end

-- The key of what the Set field shows: the choice kept for this character, or the first set
-- that is not hidden when the choice is hidden. When every set is hidden, the choice anyway.
local function GetChosenSetKey()
    local chosen = DungeonSetTrackerCharDB.set or QUEST_CHAIN_SET
    if IsSetShown(chosen) then
        return chosen
    end
    if IsSetShown(QUEST_CHAIN_SET) then
        return QUEST_CHAIN_SET
    end
    for _, set in ipairs(ns.DUNGEON_SETS) do
        if IsSetShown(set.key) then
            return set.key
        end
    end
    return chosen
end

-- The dungeon set the Set field shows, or nil for the Dungeon Set 2 quest chain.
local function GetChosenSet()
    local key = GetChosenSetKey()
    for _, set in ipairs(ns.DUNGEON_SETS) do
        if set.key == key then
            return set
        end
    end
end

local function SetTickKey(itemID)
    return "set:" .. itemID
end

-- Whether a view has a dungeon set piece: owned, or ticked in a list with ticks.
local function HasPiece(view, itemID)
    if view.kind == "ticks" then
        return view.ticks[SetTickKey(itemID)] == true
    end
    return view.Owns(itemID)
end

-- How far a view has come, for the menu: with a dungeon set chosen the pieces it has, otherwise
-- the first part of the quest chain not finished and its quests done.
local function GetProgress(view)
    local set = GetChosenSet()
    if set then
        local have = 0
        for _, piece in ipairs(set.pieces) do
            if HasPiece(view, piece[1]) then
                have = have + 1
            end
        end
        return L["%d / %d pieces"]:format(have, #set.pieces)
    end
    local anyDone, firstOpen = false, nil
    for partIndex, part in ipairs(ns.PARTS) do
        local done = 0
        for stepIndex, step in ipairs(part.steps) do
            if view.State(step, StepKey(partIndex, stepIndex)) == "done" then
                done = done + 1
                anyDone = true
            end
        end
        if not firstOpen and done < #part.steps then
            firstOpen = L["Part %d"]:format(partIndex) .. " · " .. done .. " / " .. #part.steps
        end
    end
    if not anyDone then
        return L["Not started"]
    end
    return firstOpen or L["Done"]
end

-- Lines --------------------------------------------------------------------------------------

local ICON_EXPANDED = "|TInterface\\Buttons\\UI-MinusButton-Up:14|t"
local ICON_COLLAPSED = "|TInterface\\Buttons\\UI-PlusButton-Up:14|t"
local STEP_INDENT = 18
local DETAIL_INDENT = 54
local CHECKBOX_SIZE = 16

-- A line is a button, so a quest can be clicked to fold its list out or in, or to tick it.
local function GetLine(index)
    local line = lines[index]
    if not line then
        line = CreateFrame("Button", nil, scrollChild)
        line:SetHeight(LINE_HEIGHT)
        line.text = line:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        line.text:SetJustifyH("LEFT")
        line.text:SetWordWrap(false)
        line.box = line:CreateTexture(nil, "ARTWORK")
        line.box:SetTexture("Interface\\Buttons\\UI-CheckBox-Up")
        line.box:SetSize(CHECKBOX_SIZE, CHECKBOX_SIZE)
        line.box:SetPoint("LEFT")
        line.mark = line:CreateTexture(nil, "OVERLAY")
        line.mark:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
        line.mark:SetAllPoints(line.box)
        line.highlight = line:CreateTexture(nil, "HIGHLIGHT")
        line.highlight:SetAllPoints()
        line.highlight:SetColorTexture(1, 1, 1, 0.08)
        line:SetScript("OnClick", function(self)
            if self.onClick then
                self.onClick()
            end
        end)
        line:SetScript("OnEnter", function(self)
            if self.itemID then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(self.itemID)
                GameTooltip:Show()
            end
        end)
        line:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)
        lines[index] = line
    end
    line:Show()
    return line
end

-- itemID: an item; the line then shows its tooltip and can be Shift-clicked.
-- checked: true or false gives the line a checkbox, ticked or not.
-- wrap: the text goes on over more lines when it is too long, and the line grows with it;
-- otherwise the line is one line high and a long text is cut.
local function AddLine(state, text, indent, onClick, itemID, checked, wrap)
    state.count = state.count + 1
    local line = GetLine(state.count)
    indent = indent or 0
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", indent, -state.y)
    line:SetPoint("RIGHT", scrollChild, "RIGHT", 0, 0)
    line.box:SetShown(checked ~= nil)
    line.mark:SetShown(checked == true)
    local textLeft = checked ~= nil and CHECKBOX_SIZE + 2 or 0
    line.text:ClearAllPoints()
    line.text:SetPoint("TOPLEFT", textLeft, 0)
    line.text:SetWordWrap(wrap == true)
    line.text:SetText(text)
    local height = LINE_HEIGHT
    if wrap then
        line.text:SetWidth(scrollChild:GetWidth() - indent - textLeft)
        height = math.max(LINE_HEIGHT, math.ceil(line.text:GetStringHeight()) + 2)
    else
        line.text:SetWidth(0)
        line.text:SetPoint("BOTTOMRIGHT")
    end
    line:SetHeight(height)
    state.y = state.y + height
    line.onClick = onClick
    line.itemID = itemID
    line:EnableMouse(onClick ~= nil or itemID ~= nil)
end

-- Items not bound and not quest items can be sold in the auction house. bindType is nil until
-- the game has sent the item's data; GET_ITEM_INFO_RECEIVED then refreshes the window.
local GetItemInfoFn = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local TRADEABLE_BIND_TYPES = { [0] = true, [2] = true, [3] = true }

local function IsTradeable(itemID)
    local bindType = select(14, GetItemInfoFn(itemID))
    return bindType ~= nil and TRADEABLE_BIND_TYPES[bindType] == true
end

-- The auction house's search field: BrowseName in the classic auction house, the search bar in
-- the newer one.
local function GetAuctionSearchBox()
    if BrowseName and BrowseName:IsVisible() then
        return BrowseName
    end
    local searchBar = AuctionHouseFrame and AuctionHouseFrame:IsShown() and AuctionHouseFrame.SearchBar
    local box = searchBar and searchBar.SearchBox
    if box and box:IsVisible() then
        return box
    end
end

-- A text field other than the chat that has the cursor, such as the bag search or another
-- addon's search field, or nil. A chat input field knows its chat frame.
local function GetFocusedTextField()
    local focus = GetCurrentKeyBoardFocus and GetCurrentKeyBoardFocus()
    if focus and focus.Insert and not focus.chatFrame then
        return focus
    end
end

-- Shift-click on an item or a quest, as on an item in the bags: with the auction house open the
-- name goes into its search field, replacing what was there; else into another text field that
-- has the cursor, where the cursor stands; otherwise the link, or the name when there is no
-- link, goes into the chat.
local function PutName(name, link)
    local box = GetAuctionSearchBox()
    local field = not box and GetFocusedTextField()
    if box then
        box:SetText(name)
        box:SetFocus()
        box:SetCursorPosition(#name)
    elseif field then
        field:Insert(name)
    elseif ChatFrameUtil and ChatFrameUtil.InsertLink then
        ChatFrameUtil.InsertLink(link or name)
    elseif ChatEdit_InsertLink then
        ChatEdit_InsertLink(link or name)
    end
end

local function ItemClick(itemID)
    if not IsModifiedClick("CHATLINK") then
        return
    end
    local name, link = GetItemInfoFn(itemID)
    if name then
        PutName(name, link)
    end
end

-- An item line, which can be Shift-clicked.
local function AddItemLine(state, text, itemID)
    AddLine(state, text, DETAIL_INDENT, function()
        ItemClick(itemID)
    end, itemID)
end

-- The kinds of source in ns.ITEM_SOURCES, in the order they are shown, with their label.
local SOURCE_KINDS = {
    { key = "droppedBy", label = "Dropped by:" },
    { key = "containedIn", label = "Contained in:" },
    { key = "disenchantedFrom", label = "Disenchanted from:" },
    { key = "soldBy", label = "Sold by:" },
    { key = "createdBy", label = "Created by:" },
}
local SOURCE_INDENT = DETAIL_INDENT + 16
-- Each source on a line of its own below the kind's label.
local SOURCE_ENTRY_INDENT = SOURCE_INDENT + 12

-- One source: its name, its zone when another source in the list has the same name,
-- then the chance when the data has it.
local function FormatSource(source, sameName)
    local text = source[1]
    if sameName and source[2] then
        text = text .. " (" .. source[2] .. ")"
    end
    if source[3] then
        text = text .. " " .. source[3] .. "%"
    end
    return text
end

-- The lines under an item that say where to get it: for each kind of source in
-- ns.ITEM_SOURCES its label, each source on a line of its own, and a line with their zones;
-- and the auction house when the item can be traded. Long lines go on over more lines.
local function AddSourceLines(state, itemID)
    local sources = ns.ITEM_SOURCES and ns.ITEM_SOURCES[itemID]
    if sources then
        for _, kind in ipairs(SOURCE_KINDS) do
            local list = sources[kind.key]
            if list and #list > 0 then
                AddLine(state, COLOUR_NOTE .. L[kind.label] .. "|r", SOURCE_INDENT)
                -- The sources and their zones are shown in alphabetical order.
                local sorted = {}
                for index, source in ipairs(list) do
                    sorted[index] = source
                end
                table.sort(sorted, function(a, b)
                    return a[1] < b[1]
                end)
                -- Names that occur more than once get their zone, so the sources can be told apart.
                local nameCount = {}
                for _, source in ipairs(list) do
                    nameCount[source[1]] = (nameCount[source[1]] or 0) + 1
                end
                local zones, seenZones = {}, {}
                for _, source in ipairs(sorted) do
                    AddLine(state, COLOUR_NOTE .. FormatSource(source, nameCount[source[1]] > 1) .. "|r",
                        SOURCE_ENTRY_INDENT, nil, nil, nil, true)
                    local zone = source[2]
                    if zone and not seenZones[zone] then
                        seenZones[zone] = true
                        table.insert(zones, zone)
                    end
                end
                local more = (list.total or #list) - #list
                if more > 0 then
                    AddLine(state, COLOUR_NOTE .. L["and %d more"]:format(more) .. "|r", SOURCE_ENTRY_INDENT)
                end
                if #zones > 0 then
                    table.sort(zones)
                    AddLine(state, COLOUR_NOTE .. L["Zone: %s"]:format(table.concat(zones, ", ")) .. "|r",
                        SOURCE_INDENT, nil, nil, nil, true)
                end
            end
        end
    end
    if IsTradeable(itemID) then
        AddLine(state, COLOUR_NOTE .. L["Auction house"] .. "|r", SOURCE_INDENT)
    end
end

-- In a finished quest everything was handed in, so each line gets a tick instead of a count. In a
-- list with ticks the addon does not know the bags, so only the amount needed is shown.
local function AddItems(state, items, view, done)
    for _, item in ipairs(items) do
        local itemID, need, name = ResolveItem(item, view.class, view.faction)
        local text
        if done then
            text = ICON_DONE .. " " .. name
        elseif not view.Count then
            text = need and (L["Needs %d"]:format(need) .. "  " .. name) or name
        elseif need then
            local have = view.Count(itemID)
            local colour = have >= need and COLOUR_ENOUGH or COLOUR_SHORT
            text = colour .. have .. " / " .. need .. "|r  " .. name
        else
            text = COLOUR_NOTE .. view.Count(itemID) .. "|r  " .. name
        end
        AddItemLine(state, text, itemID)
        -- Where to get it is only of use while the item is still needed.
        if not done then
            AddSourceLines(state, itemID)
        end
    end
end

local function AddDetails(state, step, variant, view, done)
    local items = variant and variant.items or step.items
    if items then
        AddItems(state, items, view, done)
    end
    if step.gold then
        if done then
            AddLine(state, ICON_DONE .. " " .. L["%d gold"]:format(step.gold), DETAIL_INDENT)
        elseif not view.Gold then
            AddLine(state, L["Needs %d gold"]:format(step.gold), DETAIL_INDENT)
        else
            local have = view.Gold()
            local colour = have >= step.gold and COLOUR_ENOUGH or COLOUR_SHORT
            AddLine(state, colour .. have .. " / " .. step.gold .. "|r  " .. L["gold"], DETAIL_INDENT)
        end
    end
    local note = variant and variant.note or step.note
    if note then
        AddLine(state, COLOUR_NOTE .. note .. "|r", DETAIL_INDENT, nil, nil, nil, true)
    end
end

-- A random step with no variant known yet shows all four.
local function AddStepDetails(state, step, variant, view, done)
    if step.variants and not variant then
        for _, each in ipairs(step.variants) do
            AddDetails(state, step, each, view, false)
        end
    else
        AddDetails(state, step, variant, view, done)
    end
end

-- Quests in the quest log --------------------------------------------------------------------

-- The ID of the step's quest that is in the quest log.
local function GetLogQuestID(step, variant, class)
    local ids = (variant and variant.ids) or step.ids or class.quests[step.classQuest]
    for _, id in ipairs(ids) do
        if IsInLog(id) then
            return id
        end
    end
end

-- Quest tracking by quest ID where the game has it, otherwise by the quest's place in the log.
local function IsWatched(questID)
    if C_QuestLog.GetQuestWatchType then
        return C_QuestLog.GetQuestWatchType(questID) ~= nil
    end
    local index = C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID)
    return index and IsQuestWatched and IsQuestWatched(index) or false
end

local function ToggleWatch(questID)
    if IsWatched(questID) then
        if C_QuestLog.RemoveQuestWatch then
            C_QuestLog.RemoveQuestWatch(questID)
        elseif RemoveQuestWatch then
            RemoveQuestWatch(C_QuestLog.GetLogIndexForQuestID(questID))
        end
    else
        if C_QuestLog.AddQuestWatch then
            C_QuestLog.AddQuestWatch(questID)
        elseif AddQuestWatch then
            AddQuestWatch(C_QuestLog.GetLogIndexForQuestID(questID))
        end
    end
end

-- The quest's details in the world map's quest log where the game has it, otherwise the quest
-- selected in the classic quest log window.
local function OpenInQuestLog(questID)
    if QuestMapFrame_OpenToQuestDetails then
        QuestMapFrame_OpenToQuestDetails(questID)
        return
    end
    local index = C_QuestLog.GetLogIndexForQuestID and C_QuestLog.GetLogIndexForQuestID(questID)
    if index and QuestLogFrame and SelectQuestLogEntry then
        ShowUIPanel(QuestLogFrame)
        SelectQuestLogEntry(index)
        if QuestLog_Update then
            QuestLog_Update()
        end
    end
end

-- Steps --------------------------------------------------------------------------------------

local function HasList(step)
    return step.items or step.gold or step.variants or step.note
end

-- A quest in the quest log is folded out until it is folded in; every other quest is folded in
-- until it is folded out. The choice is kept per quest.
local function IsExpanded(step, stepState)
    local saved = DungeonSetTrackerDB.expanded[step.name]
    if saved ~= nil then
        return saved
    end
    return stepState == "inLog"
end

-- The steps of the quest chain in their order, from the first step of part 1 to the last of
-- part 4, as the keys the ticks are kept under.
local function GetChainKeys()
    local keys = {}
    for partIndex, part in ipairs(ns.PARTS) do
        for stepIndex in ipairs(part.steps) do
            table.insert(keys, StepKey(partIndex, stepIndex))
        end
    end
    return keys
end

-- The chain is done in order, so ticking a quest also ticks every quest before it, and
-- unticking a quest also unticks every quest after it.
local function SetChainTick(ticks, key, tick)
    local keys = GetChainKeys()
    local position
    for index, each in ipairs(keys) do
        if each == key then
            position = index
        end
    end
    if not position then
        ticks[key] = tick or nil
        return
    end
    if tick then
        for index = 1, position do
            ticks[keys[index]] = true
        end
    else
        for index = position, #keys do
            ticks[keys[index]] = nil
        end
    end
end

-- A list with ticks: click a quest to tick it or untick it, together with the quests before or
-- after it. Under a quest not ticked are the items it needs.
local function AddTickStep(state, step, key, view)
    local ticked = view.ticks[key] == true
    local name = StepName(step, view.class)
    AddLine(state, (ticked and COLOUR_DONE or COLOUR_IN_LOG) .. name .. "|r", STEP_INDENT, function()
        if IsModifiedClick("CHATLINK") then
            PutName(name)
            return
        end
        SetChainTick(view.ticks, key, not ticked)
        ns.Refresh()
    end, nil, ticked)
    if not ticked and HasList(step) then
        AddStepDetails(state, step, nil, view, false)
    end
end

local function AddStep(state, step, key, view)
    if view.kind == "ticks" then
        AddTickStep(state, step, key, view)
        return
    end
    local stepState, variant = view.State(step, key)
    local icon, colour
    if stepState == "done" then
        icon, colour = ICON_DONE, COLOUR_DONE
    elseif stepState == "inLog" then
        icon, colour = ICON_IN_LOG, COLOUR_IN_LOG
    else
        icon, colour = ICON_MISSING, COLOUR_MISSING
    end
    local name = StepName(step, view.class)
    local label = icon .. " " .. colour .. name .. "|r"
    -- Shift-click puts the quest's name where an item's name goes (PutName), as a quest link when
    -- the quest is in the log. On a quest in the quest log of the character you are logged in as:
    -- Alt-click (Option-click on a Mac) turns its tracking on or off, Ctrl-click (Cmd-click on a
    -- Mac) opens it in the quest log.
    local logID = view.kind == "live" and stepState == "inLog" and GetLogQuestID(step, variant, view.class)
    local function ModifiedClick()
        if IsModifiedClick("CHATLINK") then
            PutName(name, logID and GetQuestLink and GetQuestLink(logID) or nil)
            return true
        elseif not logID then
            return false
        elseif IsAltKeyDown() then
            ToggleWatch(logID)
            return true
        elseif IsControlKeyDown() or (IsMetaKeyDown and IsMetaKeyDown()) then
            OpenInQuestLog(logID)
            return true
        end
    end
    if not HasList(step) then
        AddLine(state, label, STEP_INDENT + 18, ModifiedClick)
        return
    end
    local expanded = IsExpanded(step, stepState)
    AddLine(state, (expanded and ICON_EXPANDED or ICON_COLLAPSED) .. " " .. label, STEP_INDENT, function()
        if ModifiedClick() then
            return
        end
        DungeonSetTrackerDB.expanded[step.name] = not expanded
        ns.Refresh()
    end)
    if expanded then
        AddStepDetails(state, step, variant, view, stepState == "done")
    end
end

-- Dungeon sets --------------------------------------------------------------------------------

-- A piece of a dungeon set, with a line under it in grey: its slot and where it drops. In a list
-- with ticks a click ticks it or unticks it; Shift-click puts its name where an item's name goes.
local function AddSetPiece(state, piece, view)
    local itemID, slot, source = piece[1], piece[3], piece[4]
    local name = ItemName(itemID, piece[2])
    if view.kind == "ticks" then
        local ticked = HasPiece(view, itemID)
        AddLine(state, (ticked and COLOUR_DONE or COLOUR_IN_LOG) .. name .. "|r", STEP_INDENT, function()
            if IsModifiedClick("CHATLINK") then
                ItemClick(itemID)
                return
            end
            view.ticks[SetTickKey(itemID)] = not ticked or nil
            ns.Refresh()
        end, itemID, ticked)
    else
        local owned = HasPiece(view, itemID)
        local text = owned and (ICON_DONE .. " " .. COLOUR_DONE .. name .. "|r")
            or (ICON_MISSING .. " " .. COLOUR_MISSING .. name .. "|r")
        AddLine(state, text, STEP_INDENT, function()
            ItemClick(itemID)
        end, itemID)
    end
    AddLine(state, COLOUR_NOTE .. (SLOT_NAMES[slot] or slot) .. ", " .. DropText(source) .. "|r", STEP_INDENT + 18, nil, nil, nil, true)
end

local function AddSet(state, set, view)
    AddLine(state, COLOUR_HEADER .. set.name .. "|r")
    AddLine(state, COLOUR_NOTE .. set.place .. ", " .. L["levels %s"]:format(set.levels) .. "|r", STEP_INDENT, nil, nil, nil, true)
    AddLine(state, " ")
    for _, piece in ipairs(set.pieces) do
        AddSetPiece(state, piece, view)
    end
end

-- The header under the title: the Showing and Set fields, Rename and Delete for a named list,
-- and a line about what is shown. The list starts below it.
local SetFrameTitle
local function UpdateHeader(view)
    local set = GetChosenSet()
    SetFrameTitle(window, set and "Dungeon Set Tracker" or "Dungeon Set Tracker (Tier 0.5)")
    selector.Text:SetText(COLOUR_NOTE .. L["Showing:"] .. "|r " .. view.title)
    setSelector.Text:SetText(COLOUR_NOTE .. L["Set:"] .. "|r " .. (set and set.name or L["Dungeon Set 2 (Tier 0.5)"]))
    local top = -80
    local isList = view.list ~= nil
    local hasTicks = view.kind == "ticks"
    renameButton:SetShown(isList)
    deleteButton:SetShown(isList)
    resetButton:SetShown(hasTicks)
    resetButton:ClearAllPoints()
    if isList then
        renameButton:SetPoint("TOPLEFT", PADDING, top)
        resetButton:SetPoint("LEFT", deleteButton, "RIGHT", 6, 0)
    elseif hasTicks then
        resetButton:SetPoint("TOPLEFT", PADDING, top)
    end
    if hasTicks then
        top = top - 26
    end
    local info
    if view.kind == "snapshot" then
        local updated = tonumber(date("%d", view.character.updated)) .. date(" %b %H:%M", view.character.updated)
        info = L["Updated %s, when you last played %s."]:format(updated, view.character.name)
        if not set then
            info = info .. " " .. L["Alt-click and Ctrl-click work only for the character you are logged in as."]
        end
    elseif view.kind == "ticks" then
        info = set and L["Your own ticks. Click a piece to tick it or untick it."]
            or L["Your own ticks. Click a quest to tick it or untick it."]
    end
    infoText:SetShown(info ~= nil)
    if info then
        infoText:ClearAllPoints()
        infoText:SetPoint("TOPLEFT", PADDING, top)
        infoText:SetText(info)
        top = top - infoText:GetStringHeight() - 6
    end
    scroll:SetPoint("TOPLEFT", PADDING, top)
end

local function Refresh()
    if not window or not window:IsShown() then
        return
    end
    local view = GetView()
    UpdateHeader(view)
    local state = { count = 0, y = 0 }
    local set = GetChosenSet()
    if set then
        AddSet(state, set, view)
        if view.kind == "live" and not DungeonSetTrackerCharDB.bankScanned then
            AddLine(state, " ")
            AddLine(state, COLOUR_NOTE .. L["Open your bank once to count the items in it too."] .. "|r", nil, nil, nil, nil, true)
        end
    elseif not view.class then
        AddLine(state, COLOUR_NOTE .. L["This class is not tracked yet."] .. "|r", nil, nil, nil, nil, true)
    else
        for partIndex, part in ipairs(ns.PARTS) do
            if partIndex > 1 then
                AddLine(state, " ")
            end
            local rewards = {}
            for _, slot in ipairs(part.rewards) do
                table.insert(rewards, ItemName(view.class.d2[slot][1], view.class.d2[slot][2]))
            end
            -- A part is folded out until it is folded in; the choice is kept per part for all
            -- characters.
            local folded = DungeonSetTrackerDB.foldedParts[part.title]
            AddLine(state, (folded and ICON_COLLAPSED or ICON_EXPANDED) .. " " .. COLOUR_HEADER .. L[part.title] .. "|r", nil, function()
                DungeonSetTrackerDB.foldedParts[part.title] = not folded or nil
                ns.Refresh()
            end)
            if not folded then
                AddLine(state, COLOUR_NOTE .. table.concat(rewards, ", ") .. "|r", 18, nil, nil, nil, true)
                for stepIndex, step in ipairs(part.steps) do
                    AddStep(state, step, StepKey(partIndex, stepIndex), view)
                end
            end
        end
        if view.kind == "live" and not DungeonSetTrackerCharDB.bankScanned then
            AddLine(state, " ")
            AddLine(state, COLOUR_NOTE .. L["Open your bank once to count the items in it too."] .. "|r", nil, nil, nil, nil, true)
        end
    end
    for index = state.count + 1, #lines do
        lines[index]:Hide()
    end
    scrollChild:SetHeight(math.max(1, state.y))
end
ns.Refresh = Refresh

local function SavePosition()
    local point, _, relativePoint, x, y = window:GetPoint()
    DungeonSetTrackerDB.position = { point, relativePoint, x, y }
end

-- Windows ------------------------------------------------------------------------------------

function SetFrameTitle(frame, title)
    if frame.SetTitle then
        frame:SetTitle(title)
    else
        local titleText = frame.TitleText or (frame.TitleContainer and frame.TitleContainer.TitleText)
        if titleText then
            titleText:SetText(title)
        end
    end
end

-- While the player moves and the mouse is not over the window, the whole window fades
-- (background, border and text), as the world map does.
local MOVING_ALPHA = 0.5
local FADE_SPEED = 4 -- alpha per second

local function AddMovingFade(frame)
    local alpha = 1
    local function Apply()
        frame:SetAlpha(alpha)
    end
    frame:HookScript("OnUpdate", function(self, elapsed)
        local target = (IsPlayerMoving() and not self:IsMouseOver()) and MOVING_ALPHA or 1
        if alpha == target then
            return
        end
        if alpha < target then
            alpha = math.min(target, alpha + FADE_SPEED * elapsed)
        else
            alpha = math.max(target, alpha - FADE_SPEED * elapsed)
        end
        Apply()
    end)
    frame:HookScript("OnHide", function()
        alpha = 1
        Apply()
    end)
end

-- A window in the game's own style with a title and a close button; Escape closes it.
local function CreateStyledFrame(name, width, height, title)
    local frame = CreateFrame("Frame", name, UIParent, "ButtonFrameTemplate")
    if ButtonFrameTemplate_HidePortrait then
        ButtonFrameTemplate_HidePortrait(frame)
    end
    if ButtonFrameTemplate_HideButtonBar then
        ButtonFrameTemplate_HideButtonBar(frame)
    end
    if frame.Inset then
        frame.Inset:Hide()
    end
    if frame.Bg then
        frame.Bg:SetAlpha(1)
    end
    frame:SetSize(width, height)
    frame:SetFrameStrata("HIGH")
    -- Raised above the other windows in its layer when shown or clicked, so the contents of
    -- windows that overlap never mix.
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    SetFrameTitle(frame, title)
    table.insert(UISpecialFrames, name)
    AddMovingFade(frame)
    return frame
end

-- A dark field with a down arrow that opens a menu, as the selector in Mini Tweaker's Vendors
-- window.
local function CreateSelectorButton(parent, onClick)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetHeight(20)
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    button:SetBackdropColor(0.05, 0.05, 0.05, 1)
    button:SetBackdropBorderColor(0.6, 0.5, 0.25)
    local text = button:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("LEFT", 6, 0)
    text:SetPoint("RIGHT", -20, 0)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    text:SetTextColor(1, 1, 1)
    button.Text = text
    local arrow = button:CreateTexture(nil, "OVERLAY")
    arrow:SetTexture("Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up")
    arrow:SetSize(18, 18)
    arrow:SetPoint("RIGHT", -1, 0)
    local highlight = button:CreateTexture(nil, "HIGHLIGHT")
    highlight:SetPoint("TOPLEFT", 1, -1)
    highlight:SetPoint("BOTTOMRIGHT", -1, 1)
    highlight:SetColorTexture(1, 1, 1, 0.1)
    button:SetScript("OnClick", onClick)
    return button
end
ns.CreateSelectorButton = CreateSelectorButton

local function CreateTextButton(parent, text, onClick)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetText(text)
    button:SetSize(button:GetFontString():GetStringWidth() + 24, 22)
    button:SetScript("OnClick", onClick)
    return button
end

-- Help ---------------------------------------------------------------------------------------

-- The text of the Help page under Dungeon Set Tracker on the options page (see options.lua).
ns.HELP_TEXT = table.concat({
    "|cffffd100" .. L["The list"] .. "|r",
    L["The quest chain for a class's Dungeon Set 2, also called Tier 0.5, in four parts. Under each part are the pieces it gives."],
    ICON_DONE .. " " .. L["Done"] .. "   " .. ICON_IN_LOG .. " " .. L["In your quest log"] .. "   " .. ICON_MISSING .. " " .. L["Not done"],
    "",
    "|cffffd100" .. L["Choosing what to show"] .. "|r",
    L["Click the Showing field below the title:"],
    L["Your characters: each character you have played with the addon on, and how far it has come. Another character's list is from the last time you played it."],
    L["Classes: a list for each class, where you tick the quests yourself."],
    L["Named lists: lists with a name you give them, for example for a friend. Make one with + New list, and rename or delete it with the buttons below the Showing field."],
    L["Set: the Dungeon Set 2 quest chain, or one of the new dungeon sets with where each piece drops."],
    "",
    "|cffffd100" .. L["Item lists"] .. "|r",
    L["Click a quest with + or - to fold its list out or in. A quest in your quest log is folded out to begin with. The list shows how many of each item you have and how many the quest needs. In a finished quest each item has a tick."],
    L["Click a part's heading with + or - to fold the whole part out or in."],
    L["In a list with ticks, click a quest to tick it or untick it. Under a quest that is not ticked are the items it needs."],
    L["The quest chain is done in order, so ticking a quest also ticks the quests before it, and unticking a quest also unticks the quests after it."],
    L["Reset below the Showing field removes every tick in the list, for the quest chain and every dungeon set, so you can start again."],
    L["Under each item is where you can get it: who drops it, what it is found in, what it is disenchanted from, who sells it, which profession makes it, and whether it can be bought in the auction house."],
    "",
    "|cffffd100" .. L["Shift-click"] .. "|r",
    L["Shift-click an item or a quest to put its name in the auction house search field, else in the text field that has the cursor, or in the chat."],
    "",
    "|cffffd100" .. L["Quests in your quest log"] .. "|r",
    L["Alt-click (Option-click on a Mac): track the quest, or stop tracking it."],
    L["Ctrl-click (Cmd-click on a Mac): open the quest in the quest log."],
    L["These work only for the character you are logged in as."],
    "",
    "|cffffd100" .. L["Bank"] .. "|r",
    L["Items in the bank are counted once you have opened the bank."],
    "",
    "|cffffd100" .. L["Opening the window"] .. "|r",
    L["Type /dst or click the helmet button on the minimap. Drag the button to move it around the minimap."],
    "",
    "|cffffd100" .. L["Options"] .. "|r",
    L["Right-click the helmet button or type /dst options. There you can hide the minimap button, characters and sets."],
}, "\n")

-- Named lists: new, rename, delete ------------------------------------------------------------

local DIALOG_WIDTH = 300
local dialog

local function OpenClassMenu(button)
    MenuUtil.CreateContextMenu(button, function(_, root)
        for _, classFile in ipairs(CLASS_ORDER) do
            root:CreateRadio(GetClassName(classFile), function()
                return dialog.class == classFile
            end, function()
                dialog.class = classFile
                button.Text:SetText(GetClassName(classFile))
            end)
        end
    end)
end

local function CreateDialog()
    dialog = CreateStyledFrame("DungeonSetTrackerListDialog", DIALOG_WIDTH, 100, L["New list"])
    -- A layer above the window and centred on the screen.
    dialog:SetFrameStrata("DIALOG")
    dialog:SetPoint("CENTER")

    dialog.nameLabel = dialog:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    dialog.nameLabel:SetPoint("TOPLEFT", PADDING, -36)
    dialog.nameLabel:SetText(L["Name"])
    dialog.nameBox = CreateFrame("EditBox", nil, dialog, "InputBoxTemplate")
    dialog.nameBox:SetHeight(20)
    dialog.nameBox:SetPoint("TOPLEFT", dialog.nameLabel, "BOTTOMLEFT", 6, -4)
    dialog.nameBox:SetPoint("RIGHT", -PADDING, 0)
    dialog.nameBox:SetAutoFocus(false)
    dialog.nameBox:SetMaxLetters(40)
    dialog.nameBox:SetScript("OnEnterPressed", function()
        dialog.okButton:Click()
    end)
    dialog.nameBox:SetScript("OnEscapePressed", function()
        dialog:Hide()
    end)

    dialog.classLabel = dialog:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    dialog.classLabel:SetPoint("TOPLEFT", PADDING, -86)
    dialog.classLabel:SetText(L["Class"])
    dialog.classButton = CreateSelectorButton(dialog, OpenClassMenu)
    dialog.classButton:SetPoint("TOPLEFT", dialog.classLabel, "BOTTOMLEFT", 0, -4)
    dialog.classButton:SetPoint("RIGHT", -PADDING, 0)

    dialog.message = dialog:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    dialog.message:SetPoint("TOPLEFT", PADDING, -36)
    dialog.message:SetWidth(DIALOG_WIDTH - PADDING * 2)
    dialog.message:SetJustifyH("LEFT")

    dialog.okButton = CreateTextButton(dialog, L["Create"], function()
        dialog.onOk()
    end)
    dialog.okButton:SetPoint("BOTTOMRIGHT", -PADDING, PADDING)
    dialog.cancelButton = CreateTextButton(dialog, L["Cancel"], function()
        dialog:Hide()
    end)
    dialog.cancelButton:SetPoint("RIGHT", dialog.okButton, "LEFT", -6, 0)
    dialog:Hide()
end

-- mode: "new", "rename", "delete" or "reset". view: the list with ticks to reset.
local function ShowListDialog(mode, list, view)
    if not dialog then
        CreateDialog()
    end
    local asksName = mode == "new" or mode == "rename"
    dialog.nameLabel:SetShown(asksName)
    dialog.nameBox:SetShown(asksName)
    dialog.classLabel:SetShown(mode == "new")
    dialog.classButton:SetShown(mode == "new")
    dialog.message:SetShown(not asksName)

    if mode == "new" then
        SetFrameTitle(dialog, L["New list"])
        local _, classFile = UnitClass("player")
        dialog.class = ns.CLASSES[classFile] and classFile or CLASS_ORDER[1]
        dialog.classButton.Text:SetText(GetClassName(dialog.class))
        dialog.nameBox:SetText("")
        dialog.okButton:SetText(L["Create"])
        dialog:SetHeight(170)
        dialog.onOk = function()
            local name = strtrim(dialog.nameBox:GetText() or "")
            if name == "" then
                return
            end
            local id = DungeonSetTrackerDB.nextListID
            DungeonSetTrackerDB.nextListID = id + 1
            DungeonSetTrackerDB.lists[id] = { name = name, class = dialog.class, ticks = {} }
            DungeonSetTrackerCharDB.selected = { kind = "list", id = id }
            dialog:Hide()
            Refresh()
        end
    elseif mode == "rename" then
        SetFrameTitle(dialog, L["Rename list"])
        dialog.nameBox:SetText(list.name)
        dialog.okButton:SetText(L["Save"])
        dialog:SetHeight(120)
        dialog.onOk = function()
            local name = strtrim(dialog.nameBox:GetText() or "")
            if name == "" then
                return
            end
            list.name = name
            dialog:Hide()
            Refresh()
        end
    elseif mode == "reset" then
        -- Every tick in the list goes, for the quest chain and for every dungeon set; the list
        -- itself stays.
        SetFrameTitle(dialog, L["Reset ticks"])
        dialog.message:SetText(L["Remove all ticks in \"%s\"? They cannot be brought back."]:format(view.title))
        dialog.okButton:SetText(L["Reset"])
        dialog:SetHeight(dialog.message:GetStringHeight() + 36 + 50)
        dialog.onOk = function()
            wipe(view.ticks)
            dialog:Hide()
            Refresh()
        end
    else
        SetFrameTitle(dialog, L["Delete list"])
        dialog.message:SetText(L["Delete the list \"%s\"? Its ticks cannot be brought back."]
            :format(list.name .. " - " .. GetClassName(list.class)))
        dialog.okButton:SetText(L["Delete"])
        dialog:SetHeight(dialog.message:GetStringHeight() + 36 + 50)
        dialog.onOk = function()
            for id, each in pairs(DungeonSetTrackerDB.lists) do
                if each == list then
                    DungeonSetTrackerDB.lists[id] = nil
                end
            end
            DungeonSetTrackerCharDB.selected = nil
            dialog:Hide()
            Refresh()
        end
    end
    dialog.okButton:SetWidth(dialog.okButton:GetFontString():GetStringWidth() + 24)
    dialog:Show()
    if asksName then
        dialog.nameBox:SetFocus()
        dialog.nameBox:HighlightText()
    end
end

-- The Showing menu -----------------------------------------------------------------------------

local function MenuLabel(name, view)
    return name .. "   " .. COLOUR_NOTE .. GetProgress(view) .. "|r"
end

local function OpenShowingMenu(button)
    -- The character you are logged in as is saved first, so the menu shows it as it is now.
    TakeSnapshot()
    local selected = GetSelected()
    local ownKey = GetCharacterKey()
    local function Select(value)
        DungeonSetTrackerCharDB.selected = value
        Refresh()
    end
    MenuUtil.CreateContextMenu(button, function(_, root)
        -- Characters hidden on the options page are left out.
        local keys = GetShownCharacterKeys()
        if #keys > 0 then
            root:CreateTitle(L["Your characters"])
        end
        for _, key in ipairs(keys) do
            local character = DungeonSetTrackerDB.characters[key]
            local isOwn = key == ownKey
            local view = isOwn and LiveView() or SnapshotView(character)
            root:CreateRadio(MenuLabel(character.name .. " - " .. GetClassName(character.class), view), function()
                if isOwn then
                    return not selected or (selected.kind == "char" and selected.key == key)
                end
                return selected and selected.kind == "char" and selected.key == key
            end, function()
                Select(not isOwn and { kind = "char", key = key } or nil)
            end)
        end

        if #keys > 0 then
            root:CreateDivider()
        end
        root:CreateTitle(L["Classes (your own ticks)"])
        for _, classFile in ipairs(CLASS_ORDER) do
            root:CreateRadio(MenuLabel(GetClassName(classFile), ClassTicksView(classFile)), function()
                return selected and selected.kind == "class" and selected.class == classFile
            end, function()
                Select({ kind = "class", class = classFile })
            end)
        end

        root:CreateDivider()
        root:CreateTitle(L["Named lists"])
        local ids = {}
        for id in pairs(DungeonSetTrackerDB.lists) do
            table.insert(ids, id)
        end
        table.sort(ids, function(a, b)
            return DungeonSetTrackerDB.lists[a].name:lower() < DungeonSetTrackerDB.lists[b].name:lower()
        end)
        for _, id in ipairs(ids) do
            local list = DungeonSetTrackerDB.lists[id]
            if ns.CLASSES[list.class] then
                root:CreateRadio(MenuLabel(list.name .. " - " .. GetClassName(list.class), ListView(list)), function()
                    return selected and selected.kind == "list" and selected.id == id
                end, function()
                    Select({ kind = "list", id = id })
                end)
            end
        end
        root:CreateButton(L["+ New list..."], function()
            ShowListDialog("new")
        end)
    end)
end

-- The Set menu: the Dungeon Set 2 quest chain, or one of the dungeon sets, kept per character.
-- Sets hidden on the options page are left out.
local function OpenSetMenu(button)
    local function Select(key)
        DungeonSetTrackerCharDB.set = key ~= QUEST_CHAIN_SET and key or nil
        Refresh()
    end
    MenuUtil.CreateContextMenu(button, function(_, root)
        local showChain = IsSetShown(QUEST_CHAIN_SET)
        if showChain then
            root:CreateRadio(L["Dungeon Set 2 (Tier 0.5)"], function()
                return GetChosenSetKey() == QUEST_CHAIN_SET
            end, function()
                Select(QUEST_CHAIN_SET)
            end)
        end
        local shownSets = {}
        for _, set in ipairs(ns.DUNGEON_SETS) do
            if IsSetShown(set.key) then
                table.insert(shownSets, set)
            end
        end
        if #shownSets > 0 then
            if showChain then
                root:CreateDivider()
            end
            root:CreateTitle(L["Dungeon sets"])
        end
        for _, set in ipairs(shownSets) do
            local label = set.name .. "   " .. COLOUR_NOTE .. set.place .. ", " .. set.levels .. "|r"
            root:CreateRadio(label, function()
                return GetChosenSetKey() == set.key
            end, function()
                Select(set.key)
            end)
        end
    end)
end

-- Gives the window the chosen text size. It keeps its top left corner where it is on the screen.
function ns.ApplyTextSize()
    local scale = GetTextScale()
    if window then
        local oldScale = window:GetScale()
        local left, top = window:GetLeft(), window:GetTop()
        window:SetScale(scale)
        if left and top then
            window:ClearAllPoints()
            window:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left * oldScale / scale, top * oldScale / scale)
            SavePosition()
        end
    end
end

-- Main window --------------------------------------------------------------------------------

local function CreateWindow()
    window = CreateStyledFrame("DungeonSetTrackerWindow", WINDOW_WIDTH, WINDOW_HEIGHT, "Dungeon Set Tracker (Tier 0.5)")
    -- Scaled before it is placed, as the kept place is in the window's own scale.
    window:SetScale(GetTextScale())
    window:SetMovable(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    local position = DungeonSetTrackerDB.position
    if position then
        window:SetPoint(position[1], UIParent, position[2], position[3], position[4])
    else
        window:SetPoint("CENTER")
    end

    -- "?" at the left of the title bar opens the Help page on the options page; placed as the Aa button
    -- in Mini Tweaker's windows.
    local helpButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    helpButton:SetSize(20, 18)
    helpButton:SetText("?")
    helpButton:SetPoint("TOPLEFT", 6, -2)
    local closeButton = window.CloseButton or _G["DungeonSetTrackerWindowCloseButton"]
    if closeButton then
        -- In the close button's layer, above the frame's border and title, which cover lower layers.
        helpButton:SetFrameLevel(closeButton:GetFrameLevel())
    end
    helpButton:SetScript("OnClick", function()
        ns.OpenHelp()
    end)

    -- Aa beside "?" opens a menu with the text sizes, the same choice as on the options page.
    local sizeButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    sizeButton:SetSize(32, 18)
    sizeButton:SetText("Aa")
    sizeButton:SetPoint("LEFT", helpButton, "RIGHT", 4, 0)
    sizeButton:SetFrameLevel(helpButton:GetFrameLevel())
    sizeButton:SetScript("OnClick", function(self)
        MenuUtil.CreateContextMenu(self, function(_, root)
            root:CreateTitle(L["Text size"])
            AddTextSizeChoices(root)
        end)
    end)
    sizeButton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["Text size"])
        GameTooltip:AddLine(L["Choose the size of the text in the window."], 1, 1, 1, true)
        GameTooltip:Show()
    end)
    sizeButton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- The Showing field: who or which list the window shows.
    selector = CreateSelectorButton(window, OpenShowingMenu)
    selector:SetPoint("TOPLEFT", PADDING, -32)
    selector:SetPoint("RIGHT", window, "RIGHT", -PADDING, 0)

    -- The Set field: the Dungeon Set 2 quest chain or one of the dungeon sets.
    setSelector = CreateSelectorButton(window, OpenSetMenu)
    setSelector:SetPoint("TOPLEFT", PADDING, -56)
    setSelector:SetPoint("RIGHT", window, "RIGHT", -PADDING, 0)

    -- Rename and Delete, shown for a named list.
    renameButton = CreateTextButton(window, L["Rename"], function()
        local view = GetView()
        if view.list then
            ShowListDialog("rename", view.list)
        end
    end)
    renameButton:SetPoint("TOPLEFT", PADDING, -80)
    deleteButton = CreateTextButton(window, L["Delete"], function()
        local view = GetView()
        if view.list then
            ShowListDialog("delete", view.list)
        end
    end)
    deleteButton:SetPoint("LEFT", renameButton, "RIGHT", 6, 0)
    -- Reset, shown for every list with ticks: removes all its ticks to start again.
    resetButton = CreateTextButton(window, L["Reset"], function()
        local view = GetView()
        if view.kind == "ticks" then
            ShowListDialog("reset", view.list, view)
        end
    end)

    infoText = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    infoText:SetWidth(WINDOW_WIDTH - PADDING * 2)
    infoText:SetJustifyH("LEFT")
    infoText:SetTextColor(0.85, 0.85, 0.85)

    scroll = CreateFrame("ScrollFrame", "DungeonSetTrackerScroll", window, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", PADDING, -80)
    scroll:SetPoint("BOTTOMRIGHT", -PADDING - 22, PADDING)
    scrollChild = CreateFrame("Frame", nil, scroll)
    scrollChild:SetWidth(WINDOW_WIDTH - PADDING * 2 - 26)
    scrollChild:SetHeight(1)
    scroll:SetScrollChild(scrollChild)

    window:HookScript("OnShow", Refresh)
    window:Hide()
end

local function Toggle()
    if not window then
        CreateWindow()
    end
    window:SetShown(not window:IsShown())
end
ns.ToggleWindow = Toggle
ns.Refresh = Refresh
ns.GetClassName = GetClassName

-- The dungeon set data comes from a guide, not from the game: once per login each item's name in
-- the game is compared with the name in data.lua, and an item that differs or is missing is said
-- in the chat.
local function CheckSetData()
    -- The names in data.lua are English, so on a client in another language every name differs.
    local locale = GetLocale()
    if locale ~= "enUS" and locale ~= "enGB" then
        return
    end
    local doesExist = C_Item and C_Item.DoesItemExistByID
    for _, set in ipairs(ns.DUNGEON_SETS) do
        for _, piece in ipairs(set.pieces) do
            local itemID, name = piece[1], piece[2]
            if doesExist and not doesExist(itemID) then
                print(("Dungeon Set Tracker: " .. L["item %d (%s) does not exist in the game, so the set data is wrong."])
                    :format(itemID, name))
            elseif Item and Item.CreateFromItemID then
                local item = Item:CreateFromItemID(itemID)
                item:ContinueOnItemLoad(function()
                    local gameName = item:GetItemName()
                    if gameName and gameName ~= name then
                        print(("Dungeon Set Tracker: " .. L["item %d is %s in the game, not %s, so the set data is wrong."])
                            :format(itemID, gameName, name))
                    end
                end)
            end
        end
    end
end

-- Item tooltips ------------------------------------------------------------------------------
-- An item a quest in the chain needs says so in its tooltip, as long as the character you are
-- logged in as has not done that quest. A random step (Bodley's components and amulet pieces)
-- names only the variant in the quest log; before it is taken, every variant's item names it.

local function AddStepItemLines(tooltip, itemID, class, faction)
    for _, part in ipairs(ns.PARTS) do
        for _, step in ipairs(part.steps) do
            local state, variant = GetStepState(step, class)
            if state ~= "done" then
                local lists = {}
                if variant then
                    lists[1] = variant.items
                elseif step.variants then
                    for _, each in ipairs(step.variants) do
                        table.insert(lists, each.items)
                    end
                else
                    lists[1] = step.items
                end
                local used = false
                for _, items in ipairs(lists) do
                    for _, item in ipairs(items or {}) do
                        if ResolveItem(item, class, faction) == itemID then
                            used = true
                        end
                    end
                end
                if used then
                    tooltip:AddLine("Dungeon Set Tracker: " .. L["used for %s"]:format(StepName(step, class)),
                        NORMAL_FONT_COLOR:GetRGB())
                end
            end
        end
    end
end

local function OnItemTooltip(tooltip, data)
    if tooltip ~= GameTooltip or not (data and data.id) then
        return
    end
    local _, classFile = UnitClass("player")
    local class = ns.CLASSES[classFile]
    if class then
        AddStepItemLines(tooltip, data.id, class, UnitFactionGroup("player"))
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, OnItemTooltip)
end

-- Events -------------------------------------------------------------------------------------

local setDataChecked = false
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:RegisterEvent("QUEST_TURNED_IN")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("PLAYER_MONEY")
events:RegisterEvent("BANKFRAME_OPENED")
events:RegisterEvent("BANKFRAME_CLOSED")
events:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
    events:RegisterEvent("QUEST_DATA_LOAD_RESULT")
end
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            DungeonSetTrackerDB = DungeonSetTrackerDB or {}
            DungeonSetTrackerDB.expanded = DungeonSetTrackerDB.expanded or {}
            DungeonSetTrackerDB.foldedParts = DungeonSetTrackerDB.foldedParts or {}
            -- The place of the help window, which is now a page on the options page.
            DungeonSetTrackerDB.helpPlace = nil
            DungeonSetTrackerDB.characters = DungeonSetTrackerDB.characters or {}
            DungeonSetTrackerDB.classTicks = DungeonSetTrackerDB.classTicks or {}
            DungeonSetTrackerDB.lists = DungeonSetTrackerDB.lists or {}
            DungeonSetTrackerDB.nextListID = DungeonSetTrackerDB.nextListID or 1
            DungeonSetTrackerCharDB = DungeonSetTrackerCharDB or {}
            DungeonSetTrackerCharDB.bank = DungeonSetTrackerCharDB.bank or {}
            DungeonSetTrackerDB.profile = DungeonSetTrackerDB.profile or {}
            DungeonSetTrackerDB.ownProfileCharacters = DungeonSetTrackerDB.ownProfileCharacters or {}
        end
        return
    end
    if event == "PLAYER_ENTERING_WORLD" and not setDataChecked then
        setDataChecked = true
        MoveOldCharacterKey()
        -- Kept in step with the character's own choice, which is saved per character.
        DungeonSetTrackerDB.ownProfileCharacters[GetCharacterKey()] = DungeonSetTrackerCharDB.ownProfile or nil
        CheckSetData()
    end
    if event == "BANKFRAME_OPENED" then
        bankOpen = true
        ScanBank()
    elseif event == "BANKFRAME_CLOSED" then
        bankOpen = false
    elseif bankOpen and (event == "PLAYERBANKSLOTS_CHANGED" or event == "BAG_UPDATE_DELAYED") then
        ScanBank()
    end
    if event ~= "GET_ITEM_INFO_RECEIVED" and event ~= "QUEST_DATA_LOAD_RESULT" then
        ScheduleSnapshot()
    end
    Refresh()
end)

-- /dst options opens the options page; /dst alone opens and closes the window.
SLASH_DUNGEONSETTRACKER1 = "/dst"
SlashCmdList.DUNGEONSETTRACKER = function(message)
    if message:lower():match("^%s*options%s*$") then
        ns.OpenSettings()
    else
        Toggle()
    end
end
