-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\MinimapButton.lua
-- Zero-library draggable circular minimap button using VialKit Logo (Media\Icon.tga)

local _, VK = ...

local ICON_TEX = "Interface\\AddOns\\VialKit\\Media\\Icon"
local btn      = nil

local function PositionButton()
    if not btn or not Minimap then return end
    local db = VK:EnsureDB()
    local angle = math.rad(db.minimapAngle or 210)
    local radius = 80
    if Minimap.GetWidth and Minimap:GetWidth() and Minimap:GetWidth() > 50 then
        radius = (Minimap:GetWidth() * 0.5) + 8
    end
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
    b:SetSize(32, 32)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:SetToplevel(true)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")

    -- Circular dark minimap backdrop (matches native Blizzard buttons)
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -5)
    bg:SetTexture(136467) -- Interface\Minimap\UI-Minimap-Background

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetSize(20, 20)
    icon:SetPoint("CENTER", b, "CENTER", 0, 1)
    icon:SetTexture(ICON_TEX)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if b.CreateMaskTexture then
        local mask = b:CreateMaskTexture()
        mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetSize(54, 54)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

    local function StopDrag(selfBtn)
        selfBtn._vkDragging = false
        selfBtn:SetScript("OnUpdate", nil)
    end

    b:SetScript("OnDragStart", function(selfBtn)
        selfBtn._vkDragging = true
        selfBtn:SetScript("OnUpdate", function(sb)
            if not sb._vkDragging or (IsMouseButtonDown and not IsMouseButtonDown("LeftButton")) then
                StopDrag(sb)
                return
            end
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = (Minimap and Minimap:GetEffectiveScale()) or (UIParent and UIParent:GetEffectiveScale()) or 1
            if mx and my then
                local deg = math.deg(math.atan2((cy / scale) - my, (cx / scale) - mx))
                VK:EnsureDB().minimapAngle = deg
                PositionButton()
            end
        end)
    end)
    b:SetScript("OnDragStop", StopDrag)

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

    b:SetScript("OnEnter", function(selfBtn)
        if GameTooltip then
            GameTooltip:SetOwner(selfBtn, "ANCHOR_LEFT")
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
