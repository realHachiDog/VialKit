-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\AuctionBridge.lua
-- Auction House button, Auctionator v1 integration & native C_AuctionHouse fallback
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local _, VK = ...

local WHITE_TEX = "Interface\\Buttons\\WHITE8x8"
local ICON_TEX  = "Interface\\AddOns\\VialKit\\Media\\Icon"

local ahButton = nil
local ahOpen   = false

local function GetAuctionatorAPI()
    local auc = rawget(_G, "Auctionator")
    if type(auc) == "table" and type(auc.API) == "table" and type(auc.API.v1) == "table" then
        return auc.API.v1
    end
    return nil
end

function VK:HasAuctionatorAPI()
    return GetAuctionatorAPI() ~= nil
end

function VK:IsAuctionHouseOpen()
    local ahf = rawget(_G, "AuctionHouseFrame")
    return ahOpen or (ahf and ahf.IsShown and ahf:IsShown()) or false
end

function VK:UpdateAHButtonBadge()
    if not ahButton then return end
    local missing = 0
    if self.GetEffectiveProfile and self.GetKitForProfile and self.AnalyzeItem then
        local cf, specIdx, _, lvl = self:GetEffectiveProfile()
        local db = self:EnsureDB()
        local itemIds = self:GetKitForProfile(cf, specIdx, lvl, db.mode)
        if type(itemIds) == "table" then
            for i = 1, #itemIds do
                local info = self:AnalyzeItem(itemIds[i])
                if info and info.missing and info.missing > 0 then
                    missing = missing + 1
                end
            end
        end
    end

    if ahButton.label then
        if missing > 0 then
            ahButton.label:SetText("|cff10B981VialKit|r |cffFBBF24(" .. tostring(missing) .. ")|r")
        else
            ahButton.label:SetText("|cff10B981VialKit|r |cff38D975OK|r")
        end
    end

    if missing > 0 then
        ahButton._vkBorderR, ahButton._vkBorderG, ahButton._vkBorderB = 0.88, 0.68, 0.22
    else
        ahButton._vkBorderR, ahButton._vkBorderG, ahButton._vkBorderB = 0.22, 0.82, 0.46
    end
    if not ahButton._vkHover then
        ahButton:SetBackdropBorderColor(ahButton._vkBorderR, ahButton._vkBorderG, ahButton._vkBorderB, 0.95)
    end
end

local function AttachAuctionHouseButton()
    local ahf = rawget(_G, "AuctionHouseFrame")
    if not ahf then return nil end

    if not ahButton then
        local b = CreateFrame("Button", "VialKitAHButton", ahf, "BackdropTemplate")
        b:SetSize(132, 22)
        local edge = VK.GetCrispEdgeSize and VK.GetCrispEdgeSize(b) or 1
        b:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
        local t = VK.GetTheme and VK.GetTheme() or nil
        if t then
            b:SetBackdropColor(t.headerBg[1], t.headerBg[2], t.headerBg[3], 0.96)
            b:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.95)
            b._vkBorderR, b._vkBorderG, b._vkBorderB = t.accent2[1], t.accent2[2], t.accent2[3]
        else
            b:SetBackdropColor(0.06, 0.08, 0.12, 0.96)
            b:SetBackdropBorderColor(0.82, 0.66, 0.24, 0.95)
            b._vkBorderR, b._vkBorderG, b._vkBorderB = 0.82, 0.66, 0.24
        end

        local icon = b:CreateTexture(nil, "ARTWORK")
        icon:SetSize(16, 16)
        icon:SetPoint("LEFT", b, "LEFT", 5, 0)
        icon:SetTexture(ICON_TEX)
        icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
        b.icon = icon

        local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", icon, "RIGHT", 6, 0)
        fs:SetPoint("RIGHT", b, "RIGHT", -6, 0)
        fs:SetJustifyH("CENTER")
        fs:SetText("|cff10B981VialKit|r")
        b.label = fs

        b:SetScript("OnClick", function()
            if VK.ToggleMainFrame then
                VK:ToggleMainFrame(true)
            end
        end)
        b:SetScript("OnEnter", function(self)
            self._vkHover = true
            self:SetBackdropColor(0.09, 0.15, 0.14, 0.98)
            self:SetBackdropBorderColor(1.00, 0.84, 0.32, 1.00)
            if GameTooltip then
                GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
                GameTooltip:AddLine("VialKit", 0.06, 0.73, 0.51)
                GameTooltip:AddLine("Click to toggle your consumables & crafting kit.", 0.85, 0.88, 0.92)
                GameTooltip:Show()
            end
        end)
        b:SetScript("OnLeave", function(self)
            self._vkHover = false
            local t2 = VK.GetTheme and VK.GetTheme() or nil
            if t2 then
                self:SetBackdropColor(t2.headerBg[1], t2.headerBg[2], t2.headerBg[3], 0.96)
            else
                self:SetBackdropColor(0.06, 0.08, 0.12, 0.96)
            end
            self:SetBackdropBorderColor(self._vkBorderR or 0.82, self._vkBorderG or 0.66, self._vkBorderB or 0.24, 0.95)
            if GameTooltip then GameTooltip:Hide() end
        end)

        ahButton = b
    end

    ahButton:SetParent(ahf)
    ahButton:ClearAllPoints()
    ahButton:SetPoint("TOPRIGHT", ahf, "TOPRIGHT", -32, -2)
    ahButton:SetFrameLevel(500)
    ahButton:Show()

    if not ahf._vkHooked and ahf.HookScript then
        ahf._vkHooked = true
        ahf:HookScript("OnShow", function()
            AttachAuctionHouseButton()
            VK:UpdateAHButtonBadge()
        end)
    end

    VK:UpdateAHButtonBadge()
    return ahButton
end

function VK:SearchNamesOnAH(names)
    if type(names) ~= "table" or #names == 0 then return false end
    if not self:IsAuctionHouseOpen() then
        VK.Print(VK.L["LBL_OPEN_AH_HINT"] or "Open the Auction House to search items.")
        return false
    end

    local api = GetAuctionatorAPI()
    if api and type(api.MultiSearchExact) == "function" then
        local ok = pcall(api.MultiSearchExact, "VialKit", names)
        if ok then
            VK.Print((VK.L["LBL_SEARCHED_AH"] or "Searching Auction House for:") .. " |cffE5B842" .. tostring(#names) .. " item(s)|r")
            return true
        end
    end

    local ahf = rawget(_G, "AuctionHouseFrame")
    if ahf then
        local dm = rawget(_G, "AuctionHouseFrameDisplayMode")
        if ahf.SetDisplayMode and type(dm) == "table" and dm.Buy then
            pcall(ahf.SetDisplayMode, ahf, dm.Buy)
        end
        if ahf.SearchBar and ahf.SearchBar.SearchBox and ahf.SearchBar.SearchBox.SetText then
            pcall(ahf.SearchBar.SearchBox.SetText, ahf.SearchBar.SearchBox, names[1])
        end
    end

    if C_AuctionHouse and C_AuctionHouse.SendBrowseQuery then
        local query = {
            searchString = names[1],
            sorts = {},
            filters = {},
        }
        local ok = pcall(C_AuctionHouse.SendBrowseQuery, query)
        if ok then
            VK.Print((VK.L["LBL_SEARCHED_AH"] or "Searching Auction House for:") .. " |cffE5B842" .. names[1] .. "|r")
            return true
        end
    end
    return false
end

function VK:SearchItemOnAH(itemId)
    local name = VK.GetItemNameSafe(itemId)
    if not name then
        VK.Print("Item data not cached yet — hover its icon once and retry.")
        return false
    end
    return self:SearchNamesOnAH({ name })
end

-- Passive price cache from native Auction House browse scans (works even without Auctionator!)
local function CacheNativeBrowseResults()
    if not (C_AuctionHouse and C_AuctionHouse.GetBrowseResults) then return end
    local ok, results = pcall(C_AuctionHouse.GetBrowseResults)
    if not ok or type(results) ~= "table" then return end
    local db = VK:EnsureDB()
    local updated = false
    for i = 1, #results do
        local r = results[i]
        if type(r) == "table" and type(r.itemKey) == "table" and type(r.itemKey.itemID) == "number" then
            local id = r.itemKey.itemID
            if VK.ITEMS[id] and type(r.minPrice) == "number" and r.minPrice > 0 then
                db.ahPrices[id] = r.minPrice
                updated = true
            end
        end
    end
    if updated and VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
        VK:RefreshMainFrame()
    end
end

function VK:InitAuctionBridge()
    AttachAuctionHouseButton()
    local api = GetAuctionatorAPI()
    if api and type(api.RegisterForDBUpdate) == "function" then
        pcall(api.RegisterForDBUpdate, "VialKit", function()
            if VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
                VK:RefreshMainFrame()
            end
        end)
    end
end

local ahEv = CreateFrame("Frame")
ahEv:RegisterEvent("ADDON_LOADED")
ahEv:RegisterEvent("AUCTION_HOUSE_SHOW")
ahEv:RegisterEvent("AUCTION_HOUSE_CLOSED")
pcall(ahEv.RegisterEvent, ahEv, "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
ahEv:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == "Blizzard_AuctionHouseUI" then
        AttachAuctionHouseButton()
    elseif event == "AUCTION_HOUSE_SHOW" then
        ahOpen = true
        AttachAuctionHouseButton()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.1, function()
                AttachAuctionHouseButton()
                if VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
                    VK:RefreshMainFrame()
                end
            end)
        end
        if VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
            VK:RefreshMainFrame()
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        ahOpen = false
        if VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
            VK:RefreshMainFrame()
        end
    elseif event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" then
        CacheNativeBrowseResults()
    end
end)
