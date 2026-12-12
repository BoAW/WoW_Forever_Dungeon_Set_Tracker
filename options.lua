local addonName, ns = ...
local L = ns.L

-- The options page under Options > AddOns: the profile in use, the minimap button, the text size, and which
-- characters and sets are shown in the window's Showing and Set fields. Everything is saved in
-- the profile in use (see Profiles in dungeon_set_tracker.lua). Under it is a Help page.

local COLOUR_NOTE = "|cffc0c0c0"
local LEFT = 16
local INDENT = 32
local ROW_HEIGHT = 26

local panel = CreateFrame("Frame")
panel:Hide()

local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
scroll:SetPoint("TOPLEFT", 0, -4)
scroll:SetPoint("BOTTOMRIGHT", -28, 4)
local content = CreateFrame("Frame", nil, scroll)
content:SetSize(600, 10)
scroll:SetScrollChild(content)

local function CreateText(font)
    local text = content:CreateFontString(nil, "ARTWORK", font)
    text:SetJustifyH("LEFT")
    return text
end

-- A checkbox with its label to the right; the label can be clicked too.
local function CreateCheckbox(onClick)
    local check = CreateFrame("CheckButton", nil, content, "UICheckButtonTemplate")
    check:SetSize(ROW_HEIGHT, ROW_HEIGHT)
    check.Label = check:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    check.Label:SetPoint("LEFT", check, "RIGHT", 4, 1)
    check:SetHitRectInsets(0, -400, 0, 0)
    check:SetScript("OnClick", function(self)
        onClick(self, self:GetChecked())
    end)
    return check
end

-- The parts made once ------------------------------------------------------------------------

local title = CreateText("GameFontHighlightHuge")
title:SetText("Dungeon Set Tracker")
local divider = content:CreateTexture(nil, "ARTWORK")
divider:SetColorTexture(1, 1, 1, 0.15)
divider:SetHeight(1)
local description = CreateText("GameFontHighlight")
description:SetText(L["Tracks the Dungeon Set 2 (Tier 0.5) quest chain and the new dungeon sets. Open the window with /dst or the helmet button on the minimap."])

local profileHeader = CreateText("GameFontHighlightLarge")
profileHeader:SetText(L["Profile"])
local profileText = CreateText("GameFontNormal")
profileText:SetTextColor(0.8, 0.8, 0.8)
profileText:SetText(L["All characters use the shared profile until you choose another one."])
local profileLabel = CreateText("GameFontNormal")
profileLabel:SetText(L["Profile in use"])
local profileSelector
local profileCharacters = CreateText("GameFontNormal")
profileCharacters:SetTextColor(0.8, 0.8, 0.8)

local generalHeader = CreateText("GameFontHighlightLarge")
generalHeader:SetText(L["General"])
local Layout
local minimapCheck = CreateCheckbox(function(_, checked)
    ns.GetProfile().hideMinimapButton = not checked or nil
    ns.UpdateMinimapButton()
end)
minimapCheck.Label:SetText(L["Show minimap button"])
local minimapText = CreateText("GameFontNormalSmall")
minimapText:SetTextColor(0.8, 0.8, 0.8)
minimapText:SetText(L["Shows the helmet button on the edge of the minimap. Drag it to move it. When it is hidden, type /dst options to come back here."])

local textSizeLabel = CreateText("GameFontNormal")
textSizeLabel:SetText(L["Text size"])
local textSizeSelector
local textSizeText = CreateText("GameFontNormalSmall")
textSizeText:SetTextColor(0.8, 0.8, 0.8)
textSizeText:SetText(L["The size of the text in the window. The window grows with the text. The Aa button in the window changes it too."])

local charactersHeader = CreateText("GameFontHighlightLarge")
charactersHeader:SetText(L["Characters"])
local charactersText = CreateText("GameFontNormalSmall")
charactersText:SetTextColor(0.8, 0.8, 0.8)
charactersText:SetText(L["Untick a character to hide it from the Showing field. Its progress is kept."])

local setsHeader = CreateText("GameFontHighlightLarge")
setsHeader:SetText(L["Sets"])
local setsText = CreateText("GameFontNormalSmall")
setsText:SetTextColor(0.8, 0.8, 0.8)
setsText:SetText(L["Untick a set to hide it from the Set field. At least one set is always shown."])

-- Rows for characters and sets, made as they are needed and reused.
local characterRows, setRows = {}, {}

local function GetRow(rows, index)
    local row = rows[index]
    if not row then
        row = CreateCheckbox(function(self, checked)
            local hidden = self.hiddenTable
            hidden[self.key] = not checked or nil
            ns.Refresh()
            Layout()
        end)
        rows[index] = row
    end
    return row
end

-- Data ---------------------------------------------------------------------------------------

local function ClassColour(classFile)
    local colour = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    return colour and colour.colorStr and ("|c" .. colour.colorStr) or "|cffffffff"
end

local function GetCharacterKeys()
    local keys = {}
    for key, character in pairs(DungeonSetTrackerDB.characters) do
        if ns.CLASSES[character.class] then
            table.insert(keys, key)
        end
    end
    table.sort(keys, function(a, b)
        return DungeonSetTrackerDB.characters[a].name < DungeonSetTrackerDB.characters[b].name
    end)
    return keys
end

-- The Set field's sets in its order: the Dungeon Set 2 quest chain, then the dungeon sets.
local function GetSets()
    local sets = { { key = ns.QUEST_CHAIN_SET, name = L["Dungeon Set 2 (Tier 0.5)"], where = L["Quest chain"] } }
    for _, set in ipairs(ns.DUNGEON_SETS) do
        table.insert(sets, { key = set.key, name = set.name, where = set.place .. ", " .. set.levels })
    end
    return sets
end

local function OwnProfileTitle()
    return L["This character only (%s)"]:format(ns.GetFullName())
end

local function ProfileCharactersText()
    if DungeonSetTrackerCharDB.ownProfile then
        return ns.GetFullName()
    end
    local names, ownKey, ownListed = {}, ns.GetCharacterKey(), false
    for _, key in ipairs(GetCharacterKeys()) do
        if not DungeonSetTrackerDB.ownProfileCharacters[key] then
            table.insert(names, DungeonSetTrackerDB.characters[key].name)
            ownListed = ownListed or key == ownKey
        end
    end
    if not ownListed then
        table.insert(names, 1, ns.GetFullName())
    end
    return table.concat(names, ", ")
end

local function OpenProfileMenu(button)
    local function Select(own)
        ns.SetOwnProfile(own)
        ns.UpdateMinimapButton()
        ns.ApplyTextSize()
        ns.Refresh()
        Layout()
    end
    MenuUtil.CreateContextMenu(button, function(_, root)
        root:CreateRadio(L["Shared by all characters"], function()
            return not DungeonSetTrackerCharDB.ownProfile
        end, function()
            Select(false)
        end)
        root:CreateRadio(OwnProfileTitle(), function()
            return DungeonSetTrackerCharDB.ownProfile == true
        end, function()
            Select(true)
        end)
    end)
end

profileSelector = ns.CreateSelectorButton(content, OpenProfileMenu)
profileSelector:SetWidth(300)

textSizeSelector = ns.CreateSelectorButton(content, function(button)
    MenuUtil.CreateContextMenu(button, function(_, root)
        ns.AddTextSizeChoices(root, Layout)
    end)
end)
textSizeSelector:SetWidth(140)

-- Layout -------------------------------------------------------------------------------------

-- Places everything from the top down and fills in the values of the profile in use.
function Layout()
    local width = math.max(scroll:GetWidth(), 400)
    content:SetWidth(width)
    local y = -12

    local function Place(region, x, height, gap)
        region:ClearAllPoints()
        region:SetPoint("TOPLEFT", content, "TOPLEFT", x, y)
        y = y - height - (gap or 0)
    end
    local function PlaceText(text, x, gap)
        text:SetWidth(width - x - LEFT)
        Place(text, x, text:GetStringHeight(), gap)
    end

    PlaceText(title, LEFT, 10)
    divider:ClearAllPoints()
    divider:SetPoint("TOPLEFT", content, "TOPLEFT", LEFT, y)
    divider:SetPoint("TOPRIGHT", content, "TOPRIGHT", -LEFT, y)
    y = y - 10
    PlaceText(description, LEFT, 22)

    local profile = ns.GetProfile()

    PlaceText(profileHeader, LEFT, 8)
    PlaceText(profileText, INDENT, 10)
    profileLabel:ClearAllPoints()
    profileLabel:SetPoint("TOPLEFT", content, "TOPLEFT", INDENT, y - 3)
    profileSelector:ClearAllPoints()
    profileSelector:SetPoint("TOPLEFT", content, "TOPLEFT", INDENT + 140, y)
    profileSelector.Text:SetText(DungeonSetTrackerCharDB.ownProfile and OwnProfileTitle() or L["Shared by all characters"])
    y = y - 30
    profileCharacters:SetText(L["Characters on this profile: %s"]:format(ProfileCharactersText()))
    PlaceText(profileCharacters, INDENT, 22)

    PlaceText(generalHeader, LEFT, 8)
    minimapCheck:SetChecked(not profile.hideMinimapButton)
    Place(minimapCheck, INDENT, ROW_HEIGHT, 2)
    PlaceText(minimapText, INDENT + ROW_HEIGHT + 4, 12)
    textSizeLabel:ClearAllPoints()
    textSizeLabel:SetPoint("TOPLEFT", content, "TOPLEFT", INDENT, y - 3)
    textSizeSelector:ClearAllPoints()
    textSizeSelector:SetPoint("TOPLEFT", content, "TOPLEFT", INDENT + 140, y)
    textSizeSelector.Text:SetText(ns.GetTextSizeLabel())
    y = y - 26
    PlaceText(textSizeText, INDENT, 22)

    PlaceText(charactersHeader, LEFT, 8)
    PlaceText(charactersText, INDENT, 6)
    local ownKey = ns.GetCharacterKey()
    local keys = GetCharacterKeys()
    for index, key in ipairs(keys) do
        local character = DungeonSetTrackerDB.characters[key]
        local row = GetRow(characterRows, index)
        row.key = key
        row.hiddenTable = profile.hiddenCharacters
        row:SetChecked(not profile.hiddenCharacters[key])
        row.Label:SetText(character.name .. "   " .. ClassColour(character.class) .. ns.GetClassName(character.class)
            .. "|r" .. (key == ownKey and (COLOUR_NOTE .. "   (" .. L["this character"] .. ")|r") or ""))
        row:Show()
        Place(row, INDENT, ROW_HEIGHT)
    end
    for index = #keys + 1, #characterRows do
        characterRows[index]:Hide()
    end
    y = y - 22

    PlaceText(setsHeader, LEFT, 8)
    PlaceText(setsText, INDENT, 6)
    local sets = GetSets()
    local shownCount = 0
    for _, set in ipairs(sets) do
        if not profile.hiddenSets[set.key] then
            shownCount = shownCount + 1
        end
    end
    for index, set in ipairs(sets) do
        local row = GetRow(setRows, index)
        local shown = not profile.hiddenSets[set.key]
        row.key = set.key
        row.hiddenTable = profile.hiddenSets
        row:SetChecked(shown)
        -- The last set that is shown cannot be unticked, so the Set field always has one.
        row:SetEnabled(not (shown and shownCount == 1))
        row.Label:SetText(set.name .. "   " .. COLOUR_NOTE .. set.where .. "|r")
        row:Show()
        Place(row, INDENT, ROW_HEIGHT)
    end
    for index = #sets + 1, #setRows do
        setRows[index]:Hide()
    end

    content:SetHeight(-y + 16)
end

panel:SetScript("OnShow", Layout)
panel:SetScript("OnSizeChanged", function()
    if panel:IsShown() then
        Layout()
    end
end)

-- Help page ----------------------------------------------------------------------------------

-- A page of its own under Dungeon Set Tracker with the help text, which can be scrolled; the
-- "?" button in the window opens it.
local helpPanel = CreateFrame("Frame")
helpPanel:Hide()

local helpScroll = CreateFrame("ScrollFrame", nil, helpPanel, "UIPanelScrollFrameTemplate")
helpScroll:SetPoint("TOPLEFT", 0, -4)
helpScroll:SetPoint("BOTTOMRIGHT", -28, 4)
local helpContent = CreateFrame("Frame", nil, helpScroll)
helpContent:SetSize(600, 10)
helpScroll:SetScrollChild(helpContent)

local helpTitle = helpContent:CreateFontString(nil, "ARTWORK", "GameFontHighlightHuge")
helpTitle:SetJustifyH("LEFT")
helpTitle:SetText(L["Help"])
helpTitle:SetPoint("TOPLEFT", LEFT, -12)
local helpDivider = helpContent:CreateTexture(nil, "ARTWORK")
helpDivider:SetColorTexture(1, 1, 1, 0.15)
helpDivider:SetHeight(1)
local helpText = helpContent:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
helpText:SetJustifyH("LEFT")
helpText:SetSpacing(2)

local function LayoutHelp()
    local width = math.max(helpScroll:GetWidth(), 400)
    helpContent:SetWidth(width)
    local y = -12 - helpTitle:GetStringHeight() - 10
    helpDivider:ClearAllPoints()
    helpDivider:SetPoint("TOPLEFT", helpContent, "TOPLEFT", LEFT, y)
    helpDivider:SetPoint("TOPRIGHT", helpContent, "TOPRIGHT", -LEFT, y)
    y = y - 10
    helpText:SetText(ns.HELP_TEXT)
    helpText:SetWidth(width - LEFT * 2)
    helpText:ClearAllPoints()
    helpText:SetPoint("TOPLEFT", helpContent, "TOPLEFT", LEFT, y)
    helpContent:SetHeight(-y + helpText:GetStringHeight() + 16)
end

helpPanel:SetScript("OnShow", LayoutHelp)
helpPanel:SetScript("OnSizeChanged", function()
    if helpPanel:IsShown() then
        LayoutHelp()
    end
end)

-- Registered once the saved variables are loaded.
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:SetScript("OnEvent", function(self, _, loaded)
    if loaded ~= addonName then
        return
    end
    self:UnregisterEvent("ADDON_LOADED")
    local category = Settings.RegisterCanvasLayoutCategory(panel, "Dungeon Set Tracker")
    Settings.RegisterAddOnCategory(category)
    local helpCategory = Settings.RegisterCanvasLayoutSubcategory(category, helpPanel, L["Help"])
    function ns.OpenSettings()
        Settings.OpenToCategory(category:GetID())
    end
    function ns.OpenHelp()
        Settings.OpenToCategory(helpCategory:GetID())
    end
end)
