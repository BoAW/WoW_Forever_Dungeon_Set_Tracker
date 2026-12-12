local _, ns = ...
local L = ns.L

-- A round button on the edge of the minimap that opens and closes the window. It can be dragged
-- along the edge; its place is kept as an angle around the minimap's centre.
local ICON = "Interface\\Icons\\INV_Helmet_01"
-- Away from Mini Tweaker's button (225), so the two do not lie on top of each other.
local DEFAULT_ANGLE = 195
-- How far outside the minimap's edge the button's centre sits.
local EDGE_OFFSET = 10

local button

local function PlaceButton()
    local angle = DungeonSetTrackerDB.minimapButtonAngle or DEFAULT_ANGLE
    local radius = Minimap:GetWidth() / 2 + EDGE_OFFSET
    local scale = Minimap:GetEffectiveScale() / button:GetEffectiveScale()
    local rad = math.rad(angle)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(rad) * radius * scale, math.sin(rad) * radius * scale)
end

-- While dragging, the button follows the cursor's direction from the minimap's centre.
local function FollowCursor()
    local centerX, centerY = Minimap:GetCenter()
    local cursorX, cursorY = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    DungeonSetTrackerDB.minimapButtonAngle =
        math.deg(math.atan2(cursorY / scale - centerY, cursorX / scale - centerX)) % 360
    PlaceButton()
end

local function ShowTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Dungeon Set Tracker")
    GameTooltip:AddLine(L["Click to open or close the window."], 1, 1, 1)
    GameTooltip:AddLine(L["Right-click to open the options."], 1, 1, 1)
    GameTooltip:AddLine(L["Drag to move the button around the minimap."], 1, 1, 1)
    GameTooltip:Show()
end

-- The same layout as the game's own minimap buttons: icon, dark background and ring.
local function CreateButton()
    button = CreateFrame("Button", "DungeonSetTrackerMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON)
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then
            ns.OpenSettings()
        else
            ns.ToggleWindow()
        end
    end)
    button:SetScript("OnDragStart", function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate", FollowCursor)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", ShowTooltip)
    button:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    PlaceButton()
    button:SetShown(not ns.GetProfile().hideMinimapButton)
end

-- Shows or hides the button after the option on the options page, also when the profile changes.
function ns.UpdateMinimapButton()
    if button then
        button:SetShown(not ns.GetProfile().hideMinimapButton)
    end
end

-- After ADDON_LOADED, so the saved variables are set up.
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", CreateButton)
