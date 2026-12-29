-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\MinimapButton.lua
-- Zero-library draggable minimap button using VialKit Logo #1 (Media\Icon.tga)

local _, VK = ...

local ICON_TEX = "Interface\\AddOns\\VialKit\\Media\\Icon"
local btn      = nil

local function PositionButton()
    if not btn or not Minimap then return end
    local db = VK:EnsureDB()
    local angle = math.rad(db.minimapAngle or 210)
    local radius = ((Minimap.GetWidth and Minimap:GetWidth() or 140) * 0.5) + 8
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

function VK:UpdateMinimapVisibility()
    if not btn then return end
    btn:SetShown(VK:EnsureDB().minimapShown and true or false)
end

function VK:InitMinimapButton()
    if btn or not Minimap then return btn end

    local b = CreateFrame("Button", "VialKitMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")

    local icon = b:CreateTexture(nil, "BACKGROUND")
    icon:SetSize(21, 21)
    icon:SetPoint("CENTER", 0, 0)
    icon:SetTexture(ICON_TEX)
    icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    if icon.SetMask then
        pcall(icon.SetMask, icon, "Interface\\CharacterFrame\\TempPortraitAlphaMask")
    end

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    hl:SetBlendMode("ADD")

    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = (UIParent and UIParent:GetEffectiveScale()) or 1
            if mx and my then
                local deg = math.deg(math.atan2((cy / scale) - my, (cx / scale) - mx))
                VK:EnsureDB().minimapAngle = deg
                PositionButton()
            end
        end)
    end)
    b:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    b:SetScript("OnClick", function(_, mouseBtn)
        if mouseBtn == "RightButton" then
            local db = VK:EnsureDB()
            db.mode = VK.CycleValue(VK.MODES, db.mode)
            if VK.RefreshMainFrame then VK:RefreshMainFrame() end
            VK.Print("Mode: |cffE5B842" .. string.upper(db.mode) .. "|r")
        else
            if VK.ToggleMainFrame then VK:ToggleMainFrame(false) end
        end
    end)

    b:SetScript("OnEnter", function(self)
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:AddLine("VialKit v" .. VK.version, 0.06, 0.73, 0.51)
            GameTooltip:AddLine(VK.L["LBL_MINIMAP_TIP"] or "Left-Click: Toggle VialKit  •  Right-Click: Switch Mode", 0.85, 0.88, 0.92)
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    btn = b
    PositionButton()
    self:UpdateMinimapVisibility()
    return b
end
