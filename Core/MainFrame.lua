-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\MainFrame.lua
-- Obsidian-Gold consumable checklist, self-craft breakdown & 1-click AH shopping UI
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local _, VK = ...

local WHITE_TEX = "Interface\\Buttons\\WHITE8x8"
local ICON_TEX  = "Interface\\AddOns\\VialKit\\Media\\Icon"

local WIN_W     = 740
local WIN_H     = 548
local INNER_W   = 716
local ROW_W     = 694

local ACTION_STYLES = {
    READY    = { stripe = { 0.22, 0.85, 0.46 }, bg = { 0.09, 0.22, 0.14, 0.90 }, border = { 0.22, 0.85, 0.46, 0.65 }, hex = "38D975" },
    CRAFT    = { stripe = { 0.06, 0.78, 0.62 }, bg = { 0.06, 0.22, 0.20, 0.90 }, border = { 0.06, 0.78, 0.62, 0.65 }, hex = "10B981" },
    BUY_MATS = { stripe = { 0.96, 0.72, 0.16 }, bg = { 0.24, 0.18, 0.06, 0.92 }, border = { 0.96, 0.72, 0.16, 0.70 }, hex = "FFD700" },
    BUY      = { stripe = { 0.38, 0.65, 0.98 }, bg = { 0.09, 0.16, 0.28, 0.92 }, border = { 0.38, 0.65, 0.98, 0.68 }, hex = "60A5FA" },
}

local mainFrame    = nil
---@type Frame?
local scrollChild  = nil
local modeButtons  = {}
local catButtons   = {}
local rowPool      = {}
local expandedKey  = nil
local lastAnalysis = {}

local function GetOwnedCountSafe(itemId)
    if type(itemId) ~= "number" then return 0 end
    if C_Item and C_Item.GetItemCount then
        local ok, n = pcall(C_Item.GetItemCount, itemId, true)
        if ok and not VK.IsSecretValue(n) and type(n) == "number" then
            return n
        end
    end
    local legacyCount = rawget(_G, "GetItemCount")
    if type(legacyCount) == "function" then
        local ok, n = pcall(legacyCount, itemId, true)
        if ok and not VK.IsSecretValue(n) and type(n) == "number" then
            return n
        end
    end
    return 0
end

local function CreateBorderedBtn(parent, text, w, h, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    b:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    b:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
    b:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
    local fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    fs:SetText(text)
    b.label = fs

    local accent = b:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 1)
    accent:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    accent:SetColorTexture(0.06, 0.78, 0.56, 0.95)
    accent:Hide()
    b.accent = accent

    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.95, 0.76, 0.28, 1.0)
        if not self._vkActive then
            self:SetBackdropColor(0.11, 0.14, 0.20, 0.98)
        end
    end)
    b:SetScript("OnLeave", function(self)
        if not self._vkActive then
            self:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
            self:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
        end
    end)
    return b
end

local function SetBtnActive(b, active, withAccent)
    if not b then return end
    b._vkActive = active and true or false
    if active then
        b:SetBackdropColor(0.11, 0.19, 0.17, 0.98)
        b:SetBackdropBorderColor(0.90, 0.72, 0.26, 1.0)
        b.label:SetTextColor(1.00, 0.87, 0.38)
        if withAccent and b.accent then b.accent:Show() end
    else
        b:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
        b:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
        b.label:SetTextColor(0.82, 0.86, 0.93)
        if b.accent then b.accent:Hide() end
    end
end

local function ItemMatchesCat(cat, filter)
    if filter == "all" then return true end
    if filter == "flask_elixir" then return cat == "flask" or cat == "elixir" end
    return cat == filter
end

local function GetQualityColorHex(itemId)
    if C_Item and C_Item.GetItemQualityByID then
        local ok, q = pcall(C_Item.GetItemQualityByID, itemId)
        if ok and type(q) == "number" and q > 1 then
            local cols = rawget(_G, "ITEM_QUALITY_COLORS")
            local c = type(cols) == "table" and cols[q]
            if type(c) == "table" and c.r and c.g and c.b then
                return string.format("%02x%02x%02x", math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
            end
        end
    end
    return "F1F5F9"
end

local function GetClassColorHex(classFile)
    local rcc = rawget(_G, "RAID_CLASS_COLORS")
    local c = type(rcc) == "table" and rcc[classFile]
    if type(c) == "table" and c.r and c.g and c.b then
        return string.format("%02x%02x%02x", math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
    end
    return "E5B842"
end

local function AcquireRow(idx)
    if rowPool[idx] then return rowPool[idx] end
    local r = CreateFrame("Frame", nil, scrollChild, "BackdropTemplate")
    r:SetWidth(ROW_W)
    r:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    r:SetBackdropColor(0.055, 0.075, 0.11, 0.92)
    r:SetBackdropBorderColor(0.18, 0.22, 0.30, 0.85)
    r._vkBaseR, r._vkBaseG, r._vkBaseB = 0.055, 0.075, 0.11
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.86, 0.68, 0.26, 0.95)
    end)
    r:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.18, 0.22, 0.30, 0.85)
    end)

    -- Left status accent stripe (3px)
    local stripe = r:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(3)
    stripe:SetPoint("TOPLEFT", r, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(0.22, 0.85, 0.46, 0.95)
    r.stripe = stripe

    -- Framed 30x30 item icon
    local iconFrame = CreateFrame("Frame", nil, r, "BackdropTemplate")
    iconFrame:SetSize(32, 32)
    iconFrame:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -7)
    iconFrame:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    iconFrame:SetBackdropColor(0.02, 0.03, 0.05, 1.0)
    iconFrame:SetBackdropBorderColor(0.28, 0.34, 0.44, 0.90)

    local iconBtn = CreateFrame("Button", nil, iconFrame)
    iconBtn:SetPoint("TOPLEFT", iconFrame, "TOPLEFT", 1, -1)
    iconBtn:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -1, 1)
    local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
    iconTex:SetAllPoints()
    iconTex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.iconTex = iconTex
    iconBtn:SetScript("OnEnter", function(self)
        r:SetBackdropBorderColor(0.86, 0.68, 0.26, 0.95)
        if r._vkItemId and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            pcall(GameTooltip.SetItemByID, GameTooltip, r._vkItemId)
            GameTooltip:Show()
        end
    end)
    iconBtn:SetScript("OnLeave", function()
        r:SetBackdropBorderColor(0.18, 0.22, 0.30, 0.85)
        if GameTooltip then GameTooltip:Hide() end
    end)
    iconBtn:SetScript("OnClick", function()
        if r._vkCanExpand and r._vkSlotKey then
            expandedKey = (expandedKey == r._vkSlotKey) and nil or r._vkSlotKey
            VK:RefreshMainFrame()
        end
    end)

    local nameFS = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -8)
    nameFS:SetWidth(252)
    nameFS:SetJustifyH("LEFT")
    nameFS:SetWordWrap(false)
    r.nameFS = nameFS

    local noteFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    noteFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -25)
    noteFS:SetWidth(252)
    noteFS:SetJustifyH("LEFT")
    noteFS:SetWordWrap(false)
    noteFS:SetTextColor(0.58, 0.66, 0.78)
    r.noteFS = noteFS

    -- Compact Alt selector button (only visible when slot has non-stacking alternatives)
    local altBtn = CreateBorderedBtn(r, VK.L["BTN_ALT"] or "Alt", 36, 18, nil)
    altBtn:SetPoint("TOPLEFT", r, "TOPLEFT", 264, -14)
    altBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    altBtn:SetScript("OnClick", function(_, button)
        if not r._vkSlot then return end
        if button == "RightButton" then
            VK:CycleSlotItem(r._vkSlot)
        else
            expandedKey = (expandedKey == r._vkSlot.key) and nil or r._vkSlot.key
            VK:RefreshMainFrame()
        end
    end)
    altBtn:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.98, 0.80, 0.30, 1.0)
        if not (r._vkSlot and GameTooltip) then return end
        local L = VK.L or {}
        local slot = r._vkSlot
        local activeId = VK:GetActiveSlotItem(slot)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        local hdrStack = (slot.stack and slot.stack ~= "") and ("  |cff94A3B8[" .. slot.stack .. "]|r") or ""
        GameTooltip:AddLine((L["LBL_ALTS_HEADER"] or "Alternatives (Pick 1 — Non-Stacking):") .. hdrStack, 0.96, 0.78, 0.28)
        for j = 1, #slot.alts do
            local aid = slot.alts[j]
            local aMeta = VK.ITEMS[aid]
            local aName = VK.GetItemNameSafe(aid) or (aMeta and aMeta.note) or ("Item #" .. aid)
            local aPrice = VK:GetItemPrice(aid)
            local pTxt = aPrice and VK.FormatMoney(aPrice) or "|cff64748B-|r"
            local tags = ""
            if j == 1 then tags = tags .. " |cff38D975[" .. (L["LBL_BIS_TAG"] or "BiS") .. "]|r" end
            if aid == activeId then tags = tags .. " |cffFBBF24[" .. (L["LBL_ACTIVE"] or "Active") .. "]|r" end
            GameTooltip:AddDoubleLine(aName .. tags, pTxt, 0.92, 0.95, 0.99, 1, 1, 1)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["LBL_ALT_TIP_HINT"] or "Left-Click: Expand  •  Right-Click: Quick Swap", 0.58, 0.66, 0.78)
        GameTooltip:Show()
    end)
    altBtn:SetScript("OnLeave", function(self)
        if self._vkPinned then
            self:SetBackdropColor(0.14, 0.12, 0.06, 0.96)
            self:SetBackdropBorderColor(0.92, 0.72, 0.24, 0.98)
        else
            self:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
            self:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
        end
        if GameTooltip then GameTooltip:Hide() end
    end)
    altBtn:Hide()
    r.altBtn = altBtn

    -- Editable goal stepper: [-] Have/Goal [+]
    local minusBtn = CreateBorderedBtn(r, "-", 18, 18, function()
        if not r._vkItemId then return end
        local db = VK:EnsureDB()
        local cur = db.goals[r._vkItemId] or (VK.ITEMS[r._vkItemId] and VK.ITEMS[r._vkItemId].goal) or 5
        db.goals[r._vkItemId] = math.max(1, cur - 1)
        VK:RefreshMainFrame()
    end)
    minusBtn:SetPoint("TOPLEFT", r, "TOPLEFT", 308, -14)

    local countFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countFS:SetPoint("LEFT", minusBtn, "RIGHT", 2, 0)
    countFS:SetWidth(54)
    countFS:SetJustifyH("CENTER")
    r.countFS = countFS

    local plusBtn = CreateBorderedBtn(r, "+", 18, 18, function()
        if not r._vkItemId then return end
        local db = VK:EnsureDB()
        local cur = db.goals[r._vkItemId] or (VK.ITEMS[r._vkItemId] and VK.ITEMS[r._vkItemId].goal) or 5
        db.goals[r._vkItemId] = math.min(200, cur + 1)
        VK:RefreshMainFrame()
    end)
    plusBtn:SetPoint("LEFT", countFS, "RIGHT", 2, 0)

    -- Pill-styled status badge
    local badgeBg = CreateFrame("Frame", nil, r, "BackdropTemplate")
    badgeBg:SetSize(82, 20)
    badgeBg:SetPoint("TOPLEFT", r, "TOPLEFT", 410, -13)
    badgeBg:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    local badgeFS = badgeBg:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    badgeFS:SetPoint("CENTER", 0, 0)
    badgeFS:SetJustifyH("CENTER")
    r.badgeBg = badgeBg
    r.badgeFS = badgeFS

    local priceFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    priceFS:SetPoint("TOPLEFT", r, "TOPLEFT", 496, -17)
    priceFS:SetWidth(72)
    priceFS:SetJustifyH("RIGHT")
    r.priceFS = priceFS

    local ahBtn = CreateBorderedBtn(r, VK.L["BTN_AH"] or "AH", 34, 22, function()
        if r._vkItemId and VK.SearchItemOnAH then
            VK:SearchItemOnAH(r._vkItemId)
        end
    end)
    ahBtn:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -12)
    r.ahBtn = ahBtn

    local matsBtn = CreateBorderedBtn(r, VK.L["BTN_MATS"] or "Mats", 40, 22, function()
        if not r._vkSlotKey then return end
        expandedKey = (expandedKey == r._vkSlotKey) and nil or r._vkSlotKey
        VK:RefreshMainFrame()
    end)
    matsBtn:SetPoint("RIGHT", ahBtn, "LEFT", -4, 0)
    r.matsBtn = matsBtn

    -- Optional Guild Ledger Work Order button (shown only when Guild Ledger API v2 is available & item is craftable)
    local woBtn = CreateBorderedBtn(r, VK.L["BTN_ORDER"] or "WO", 32, 22, nil)
    woBtn:SetPoint("RIGHT", matsBtn, "LEFT", -4, 0)
    woBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    woBtn:SetScript("OnClick", function(_, button)
        if not (r._vkInfo and VK.SendWorkOrderToGuildLedger) then return end
        VK:SendWorkOrderToGuildLedger(r._vkInfo, button == "RightButton")
    end)
    woBtn:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(0.95, 0.76, 0.28, 1.0)
        if not (r._vkInfo and GameTooltip) then return end
        local L = VK.L or {}
        local info = r._vkInfo
        local needQty = math.max(1, info.missing or info.goal or 1)
        local haveMats = (info.matDetails and #info.matDetails > 0 and (info.craftableNow or 0) >= needQty)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Guild Ledger Work Order", 0.90, 0.72, 0.26)
        local matTxt = haveMats and "|cff38D975Mats ready (Bags + Bank)|r" or "|cffFBBF24Need mats|r"
        GameTooltip:AddDoubleLine("Quantity: x" .. tostring(needQty), matTxt, 0.85, 0.88, 0.92, 1, 1, 1)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["LBL_GUILD_CRAFTERS"] or "Guild Crafters:", 0.40, 0.80, 1.0)
        local crafters = VK.GetGuildCraftersForItem and VK:GetGuildCraftersForItem(info.itemId) or {}
        if #crafters == 0 then
            GameTooltip:AddLine(L["LBL_NO_CRAFTERS"] or "No synced crafters found yet (posts public order)", 0.58, 0.66, 0.78)
        else
            local limit = math.min(5, #crafters)
            for j = 1, limit do
                local c = crafters[j]
                local statusTag = c.online and "|cff38D975[Online]|r" or "|cff64748B[Offline]|r"
                local recTag = c.knowsRecipe and " |cffFBBF24[Recipe]|r" or ""
                GameTooltip:AddDoubleLine(c.player .. recTag, statusTag .. " (" .. tostring(c.rank or 0) .. ")", 0.92, 0.95, 0.99, 0.80, 0.85, 0.92)
            end
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["LBL_ORDER_TIP_HINT"] or "Left-Click: Guild Order  •  Right-Click: Direct to Online Crafter", 0.58, 0.66, 0.78)
        GameTooltip:Show()
    end)
    woBtn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
        self:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
        if GameTooltip then GameTooltip:Hide() end
    end)
    woBtn:Hide()
    r.woBtn = woBtn

    -- Expandable inline alternatives + reagent breakdown inset panel
    local detail = CreateFrame("Frame", nil, r, "BackdropTemplate")
    detail:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -46)
    detail:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -46)
    detail:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    detail:SetBackdropColor(0.03, 0.045, 0.07, 0.95)
    detail:SetBackdropBorderColor(0.18, 0.24, 0.34, 0.85)
    detail.altLines = {}
    detail.lines = {}
    detail:Hide()
    r.detail = detail

    rowPool[idx] = r
    return r
end

local function RenderRowDetail(row, info, slot)
    local d = row.detail
    if d.altHdr then d.altHdr:Hide() end
    for i = 1, #d.altLines do d.altLines[i]:Hide() end
    if d.matHdr then d.matHdr:Hide() end
    for i = 1, #d.lines do d.lines[i]:Hide() end

    local hasAlts = slot and type(slot.alts) == "table" and #slot.alts > 1
    local hasMats = info.matDetails and #info.matDetails > 0
    if not slot or expandedKey ~= slot.key or (not hasAlts and not hasMats) then
        d:Hide()
        return 46
    end

    local L = VK.L or {}
    local y = -4

    -- Section 1: Non-stacking alternatives picker
    if hasAlts then
        if not d.altHdr then
            local hdr = CreateFrame("Frame", nil, d)
            hdr:SetHeight(20)
            local fs = hdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            fs:SetPoint("LEFT", 8, 0)
            hdr.text = fs
            local div = hdr:CreateTexture(nil, "ARTWORK")
            div:SetHeight(1)
            div:SetPoint("BOTTOMLEFT", hdr, "BOTTOMLEFT", 6, 0)
            div:SetPoint("BOTTOMRIGHT", hdr, "BOTTOMRIGHT", -6, 0)
            div:SetColorTexture(0.32, 0.28, 0.16, 0.80)
            d.altHdr = hdr
        end
        d.altHdr:ClearAllPoints()
        d.altHdr:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
        d.altHdr:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
        local stackTag = (slot.stack and slot.stack ~= "") and ("  |cff94A3B8[" .. slot.stack .. "]|r") or ""
        d.altHdr.text:SetText("|cffFBBF24" .. (L["LBL_ALTS_HEADER"] or "Alternatives (Pick 1 — Non-Stacking):") .. "|r" .. stackTag)
        d.altHdr:Show()
        y = y - 24

        local activeId = VK:GetActiveSlotItem(slot)
        for i = 1, #slot.alts do
            local aid = slot.alts[i]
            local lf = d.altLines[i]
            if not lf then
                lf = CreateFrame("Frame", nil, d)
                lf:SetHeight(21)

                local itemBtn = CreateFrame("Button", nil, lf)
                itemBtn:SetPoint("TOPLEFT", lf, "TOPLEFT", 8, 0)
                itemBtn:SetPoint("BOTTOMLEFT", lf, "BOTTOMLEFT", 8, 0)
                itemBtn:SetWidth(382)
                itemBtn:SetScript("OnEnter", function(self)
                    if self._vkAltId and GameTooltip then
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        pcall(GameTooltip.SetItemByID, GameTooltip, self._vkAltId)
                        GameTooltip:Show()
                    end
                end)
                itemBtn:SetScript("OnLeave", function()
                    if GameTooltip then GameTooltip:Hide() end
                end)
                lf.itemBtn = itemBtn

                local aIcon = itemBtn:CreateTexture(nil, "ARTWORK")
                aIcon:SetSize(14, 14)
                aIcon:SetPoint("LEFT", itemBtn, "LEFT", 2, 0)
                aIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                lf.aIcon = aIcon

                local aNameFS = itemBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aNameFS:SetPoint("LEFT", aIcon, "RIGHT", 6, 0)
                aNameFS:SetWidth(356)
                aNameFS:SetJustifyH("LEFT")
                aNameFS:SetWordWrap(false)
                lf.aNameFS = aNameFS

                local aQtyFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aQtyFS:SetPoint("LEFT", 396, 0)
                aQtyFS:SetWidth(62)
                aQtyFS:SetJustifyH("RIGHT")
                lf.aQtyFS = aQtyFS

                local aPriceFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aPriceFS:SetPoint("LEFT", 464, 0)
                aPriceFS:SetWidth(96)
                aPriceFS:SetJustifyH("RIGHT")
                lf.aPriceFS = aPriceFS

                local aUseBtn = CreateBorderedBtn(lf, L["BTN_USE"] or "Use", 54, 16, function(self)
                    if self._vkSlotKey and self._vkAltId then
                        VK:SetActiveSlotItem(self._vkSlotKey, self._vkAltId)
                    end
                end)
                aUseBtn:SetPoint("RIGHT", lf, "RIGHT", -8, 0)
                lf.aUseBtn = aUseBtn

                local aActiveFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aActiveFS:SetPoint("RIGHT", lf, "RIGHT", -8, 0)
                aActiveFS:SetWidth(54)
                aActiveFS:SetJustifyH("CENTER")
                lf.aActiveFS = aActiveFS

                d.altLines[i] = lf
            end

            lf:ClearAllPoints()
            lf:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
            lf:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
            lf.itemBtn._vkAltId = aid
            lf.aIcon:SetTexture(VK.GetItemIconSafe(aid))
            local aMeta = VK.ITEMS[aid]
            local aName = VK.GetItemNameSafe(aid) or (aMeta and aMeta.note) or ("Item #" .. aid)
            local qHex = GetQualityColorHex(aid)
            local bisTag = (i == 1) and (" |cff38D975(" .. (L["LBL_BIS_TAG"] or "BiS") .. ")|r") or ""
            local shortNote = (aMeta and aMeta.note) and ("  |cff64748B• " .. aMeta.note .. "|r") or ""
            lf.aNameFS:SetText("|cff" .. qHex .. aName .. "|r" .. bisTag .. shortNote)

            local owned = GetOwnedCountSafe(aid)
            lf.aQtyFS:SetText((owned > 0) and ("|cff38D975x" .. owned .. "|r") or "|cff64748Bx0|r")

            local aPrice = VK:GetItemPrice(aid)
            lf.aPriceFS:SetText(aPrice and VK.FormatMoney(aPrice) or "|cff64748B-|r")

            local isActive = (aid == activeId)
            if isActive then
                lf.aUseBtn:Hide()
                lf.aActiveFS:SetText("|cffFBBF24" .. (L["LBL_ACTIVE"] or "Active") .. "|r")
                lf.aActiveFS:Show()
            else
                lf.aActiveFS:Hide()
                lf.aUseBtn._vkSlotKey = slot.key
                lf.aUseBtn._vkAltId = aid
                lf.aUseBtn.label:SetText(L["BTN_USE"] or "Use")
                lf.aUseBtn:Show()
            end
            lf:Show()
            y = y - 22
        end

        if hasMats then
            y = y - 6
        end
    end

    -- Section 2: Reagent breakdown for the currently active item
    if hasMats then
        if not d.matHdr then
            local hdr = CreateFrame("Frame", nil, d)
            hdr:SetHeight(20)
            local fs = hdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            fs:SetPoint("LEFT", 8, 0)
            hdr.text = fs
            local gBtn = CreateBorderedBtn(hdr, L["BTN_GUILD_ORDER"] or "Guild Order", 88, 16, function()
                if row._vkInfo and VK.SendWorkOrderToGuildLedger then
                    VK:SendWorkOrderToGuildLedger(row._vkInfo, false)
                end
            end)
            gBtn:SetPoint("RIGHT", hdr, "RIGHT", -8, 0)
            hdr.guildOrderBtn = gBtn
            local div = hdr:CreateTexture(nil, "ARTWORK")
            div:SetHeight(1)
            div:SetPoint("BOTTOMLEFT", hdr, "BOTTOMLEFT", 6, 0)
            div:SetPoint("BOTTOMRIGHT", hdr, "BOTTOMRIGHT", -6, 0)
            div:SetColorTexture(0.18, 0.24, 0.34, 0.80)
            d.matHdr = hdr
        end
        d.matHdr:ClearAllPoints()
        d.matHdr:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
        d.matHdr:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
        if d.matHdr.guildOrderBtn then
            d.matHdr.guildOrderBtn.label:SetText(L["BTN_GUILD_ORDER"] or "Guild Order")
            d.matHdr.guildOrderBtn:SetShown(VK.HasGuildLedgerAPI and VK:HasGuildLedgerAPI() and info.profId ~= nil)
        end
        local profTxt = (info.profId and (VK.profNames[info.profId] or VK.PROF_NAMES_EN[info.profId])) or "-"
        local liveTag = info.isLiveRecipe and " |cff38D975(live)|r" or ""
        local craftTag = info.canProf
            and ("|cff10B981" .. (L["LBL_CRAFTABLE"] or "Craftable now:") .. " " .. tostring(info.craftableNow) .. "|r")
            or ("|cff94A3B8" .. (L["LBL_PROF_REQUIRED"] or "Profession:") .. " " .. profTxt .. "|r")
        d.matHdr.text:SetText((L["LBL_MAT_BREAKDOWN"] or "Reagents (Bags + Bank):") .. "  " .. craftTag .. liveTag)
        d.matHdr:Show()
        y = y - 24

        for i = 1, #info.matDetails do
            local m = info.matDetails[i]
            local lf = d.lines[i]
            if not lf then
                lf = CreateFrame("Frame", nil, d)
                lf:SetHeight(20)

                local mIcon = lf:CreateTexture(nil, "ARTWORK")
                mIcon:SetSize(14, 14)
                mIcon:SetPoint("LEFT", 10, 0)
                mIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                lf.mIcon = mIcon

                local nameFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                nameFS:SetPoint("LEFT", mIcon, "RIGHT", 6, 0)
                nameFS:SetWidth(272)
                nameFS:SetJustifyH("LEFT")
                nameFS:SetWordWrap(false)
                lf.nameFS = nameFS

                local qtyFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                qtyFS:SetPoint("LEFT", 312, 0)
                qtyFS:SetWidth(134)
                qtyFS:SetJustifyH("RIGHT")
                lf.qtyFS = qtyFS

                local pFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                pFS:SetPoint("LEFT", 454, 0)
                pFS:SetWidth(94)
                pFS:SetJustifyH("RIGHT")
                lf.pFS = pFS

                local sBtn = CreateBorderedBtn(lf, L["BTN_AH"] or "AH", 36, 16, function(self)
                    if self._vkMatId and VK.SearchItemOnAH then
                        VK:SearchItemOnAH(self._vkMatId)
                    end
                end)
                sBtn:SetPoint("RIGHT", lf, "RIGHT", -8, 0)
                lf.sBtn = sBtn

                d.lines[i] = lf
            end
            lf:ClearAllPoints()
            lf:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
            lf:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
            lf.mIcon:SetTexture(VK.GetItemIconSafe(m.itemId))
            local mName = VK.GetItemNameSafe(m.itemId) or ("Item #" .. m.itemId)
            lf.nameFS:SetText(mName .. " |cff94A3B8(x" .. m.perCraft .. ")|r")
            local qCol = (m.have >= m.need) and "38D975" or "F59E0B"
            local bankTxt = (m.inBank > 0) and (" (" .. m.inBank .. " " .. (L["LBL_BANK"] or "bank") .. ")") or ""
            lf.qtyFS:SetText(string.format("|cff%s%d / %d|r%s", qCol, m.have, m.need, bankTxt))
            lf.pFS:SetText(m.unit and VK.FormatMoney(m.unit) or "-")
            lf.sBtn._vkMatId = m.itemId
            lf:Show()
            y = y - 21
        end
    end

    local detailH = (-y) + 6
    d:SetHeight(detailH)
    d:Show()
    return 46 + detailH + 8
end

function VK:InitMainFrame()
    if mainFrame then return mainFrame end
    local db = VK:EnsureDB()
    local L = VK.L or {}

    local f = CreateFrame("Frame", "VialKitMainFrame", UIParent, "BackdropTemplate")
    f:SetSize(WIN_W, WIN_H)
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 2 })
    f:SetBackdropColor(0.035, 0.047, 0.075, 0.97)
    f:SetBackdropBorderColor(0.82, 0.66, 0.24, 0.92)
    f:SetPoint(db.windowPoint or "CENTER", UIParent, db.windowRel or "CENTER", db.windowX or 0, db.windowY or 0)
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local c = VK:EnsureDB()
        local pt, _, rel, x, y = self:GetPoint(1)
        if pt then c.windowPoint = pt end
        if rel then c.windowRel = rel end
        if type(x) == "number" then c.windowX = math.floor(x + 0.5) end
        if type(y) == "number" then c.windowY = math.floor(y + 0.5) end
    end)

    if type(UISpecialFrames) == "table" then
        UISpecialFrames[#UISpecialFrames + 1] = "VialKitMainFrame"
    end

    -- Title header strip
    local header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 2, -2)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -2, -2)
    header:SetHeight(42)
    header:SetBackdrop({ bgFile = WHITE_TEX })
    header:SetBackdropColor(0.047, 0.063, 0.094, 0.98)

    local headerDiv = header:CreateTexture(nil, "ARTWORK")
    headerDiv:SetHeight(1)
    headerDiv:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    headerDiv:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    headerDiv:SetColorTexture(0.70, 0.56, 0.24, 0.60)

    local icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("LEFT", header, "LEFT", 12, 0)
    icon:SetTexture(ICON_TEX)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", icon, "RIGHT", 9, 1)
    title:SetText("|cff10B981VialKit|r  |cff64748Bv" .. VK.version .. "|r")

    local closeBtn = CreateBorderedBtn(header, "X", 24, 22, function() f:Hide() end)
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -10, 0)

    -- Alt / Profile switcher buttons
    local clsBtn = CreateBorderedBtn(header, "CLASS", 98, 22, function()
        local cur = VK.overrideClass or VK.GetPlayerClassFile()
        VK.overrideClass = VK.CycleValue(VK.CLASSES, cur)
        VK.overrideSpec = 1
        VK:RefreshMainFrame()
    end)
    clsBtn:SetPoint("RIGHT", closeBtn, "LEFT", -8, 0)
    f.clsBtn = clsBtn

    local specBtn = CreateBorderedBtn(header, "SPEC", 108, 22, function()
        local _, sp = VK:GetEffectiveProfile()
        VK.overrideSpec = (sp % 3) + 1
        VK:RefreshMainFrame()
    end)
    specBtn:SetPoint("RIGHT", clsBtn, "LEFT", -4, 0)
    f.specBtn = specBtn

    local lvlBtn = CreateBorderedBtn(header, "Lv 60", 56, 22, function()
        local _, _, _, lv = VK:GetEffectiveProfile()
        local steps = { 10, 20, 30, 40, 50, 60 }
        local nxt = 60
        for i = 1, #steps do
            if steps[i] > lv then nxt = steps[i]; break end
        end
        if lv >= 60 then nxt = 10 end
        VK.overrideLevel = nxt
        VK:RefreshMainFrame()
    end)
    lvlBtn:SetPoint("RIGHT", specBtn, "LEFT", -4, 0)
    f.lvlBtn = lvlBtn

    local autoBtn = CreateBorderedBtn(header, L["BTN_AUTO"] or "Auto", 48, 22, function()
        VK.overrideClass = nil
        VK.overrideSpec  = nil
        VK.overrideLevel = nil
        VK:RefreshMainFrame()
    end)
    autoBtn:SetPoint("RIGHT", lvlBtn, "LEFT", -4, 0)

    -- Status info row: Professions (left) + Kit readiness (right)
    local profFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    profFS:SetPoint("TOPLEFT", f, "TOPLEFT", 14, -49)
    profFS:SetJustifyH("LEFT")
    profFS:SetText("")
    f.profFS = profFS

    local readyFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    readyFS:SetPoint("TOPRIGHT", f, "TOPRIGHT", -14, -49)
    readyFS:SetJustifyH("RIGHT")
    readyFS:SetText("")
    f.readyFS = readyFS

    -- 5 Edge-to-edge Mode tabs (5 * 140 + 4 * 4 = 716)
    local modeLabels = {
        leveling = L["MODE_LEVELING"] or "Leveling",
        budget   = L["MODE_BUDGET"] or "Budget",
        prebis   = L["MODE_PREBIS"] or "Pre-BiS",
        raid     = L["MODE_RAID"] or "Raid BiS",
        resist   = L["MODE_RESIST"] or "Resistance",
    }
    local mx = 12
    for i = 1, #VK.MODES do
        local mKey = VK.MODES[i]
        local b = CreateBorderedBtn(f, modeLabels[mKey] or mKey, 140, 26, function()
            VK:EnsureDB().mode = mKey
            expandedKey = nil
            VK:RefreshMainFrame()
        end)
        b:SetPoint("TOPLEFT", f, "TOPLEFT", mx, -72)
        modeButtons[mKey] = b
        mx = mx + 144
    end

    -- 7 Edge-to-edge Category filter chips (7 * 98 + 6 * 5 = 716)
    local catLabels = {
        all          = L["CAT_ALL"] or "All",
        flask_elixir = L["CAT_FLASK_ELIXIR"] or "Flask/Elixir",
        potion       = L["CAT_POTION"] or "Potions",
        food         = L["CAT_FOOD"] or "Food/Tea",
        weapon       = L["CAT_WEAPON"] or "Weapon",
        utility      = L["CAT_UTILITY"] or "Utility",
        resist       = L["CAT_RESIST"] or "Resist",
    }
    local cx = 12
    for i = 1, #VK.CATS do
        local cKey = VK.CATS[i]
        local b = CreateBorderedBtn(f, catLabels[cKey] or cKey, 98, 22, function()
            VK:EnsureDB().cat = cKey
            VK:RefreshMainFrame()
        end)
        b:SetPoint("TOPLEFT", f, "TOPLEFT", cx, -104)
        catButtons[cKey] = b
        cx = cx + 103
    end

    -- Column header bar aligned to ROW_W (694px)
    local colHdr = CreateFrame("Frame", nil, f, "BackdropTemplate")
    colHdr:SetSize(ROW_W, 20)
    colHdr:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -132)
    colHdr:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    colHdr:SetBackdropColor(0.043, 0.059, 0.090, 0.96)
    colHdr:SetBackdropBorderColor(0.20, 0.25, 0.34, 0.85)

    local function AddColLabel(text, x, w, align)
        local fs = colHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", colHdr, "LEFT", x, 0)
        fs:SetWidth(w)
        fs:SetJustifyH(align)
        fs:SetTextColor(0.58, 0.65, 0.76)
        fs:SetText(text)
    end
    AddColLabel(L["COL_CONSUMABLE"] or "Consumable", 48, 252, "LEFT")
    AddColLabel(L["COL_STOCK"] or "Have / Goal", 308, 96, "CENTER")
    AddColLabel(L["COL_ACTION"] or "Action", 410, 82, "CENTER")
    AddColLabel(L["COL_AH_UNIT"] or "AH Unit", 496, 72, "RIGHT")
    AddColLabel(L["COL_SEARCH"] or "Search", 572, 114, "RIGHT")

    -- ScrollFrame for consumable rows
    local sf = CreateFrame("ScrollFrame", "VialKitScrollFrame", f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", f, "TOPLEFT", 12, -156)
    sf:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -32, 74)

    scrollChild = CreateFrame("Frame", nil, sf)
    scrollChild:SetWidth(ROW_W)
    scrollChild:SetHeight(1)
    sf:SetScrollChild(scrollChild)

    -- 2-tier non-overlapping footer (60px)
    local footer = CreateFrame("Frame", nil, f, "BackdropTemplate")
    footer:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 10, 10)
    footer:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    footer:SetHeight(60)
    footer:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
    footer:SetBackdropColor(0.055, 0.072, 0.11, 0.96)
    footer:SetBackdropBorderColor(0.24, 0.29, 0.39, 0.92)

    local sumStrip = CreateFrame("Frame", nil, footer, "BackdropTemplate")
    sumStrip:SetPoint("TOPLEFT", footer, "TOPLEFT", 1, -1)
    sumStrip:SetPoint("TOPRIGHT", footer, "TOPRIGHT", -1, -1)
    sumStrip:SetHeight(25)
    sumStrip:SetBackdrop({ bgFile = WHITE_TEX })
    sumStrip:SetBackdropColor(0.043, 0.063, 0.098, 0.98)

    local sumDiv = sumStrip:CreateTexture(nil, "ARTWORK")
    sumDiv:SetHeight(1)
    sumDiv:SetPoint("BOTTOMLEFT", sumStrip, "BOTTOMLEFT", 0, 0)
    sumDiv:SetPoint("BOTTOMRIGHT", sumStrip, "BOTTOMRIGHT", 0, 0)
    sumDiv:SetColorTexture(0.22, 0.28, 0.38, 0.85)

    local sumFS = sumStrip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sumFS:SetPoint("LEFT", sumStrip, "LEFT", 12, 0)
    sumFS:SetPoint("RIGHT", sumStrip, "RIGHT", -12, 0)
    sumFS:SetJustifyH("LEFT")
    sumFS:SetText("")
    f.sumFS = sumFS

    -- Bottom row: AH connection pip + label (left), shopping buttons (right)
    local ahPip = footer:CreateTexture(nil, "ARTWORK")
    ahPip:SetSize(7, 7)
    ahPip:SetPoint("BOTTOMLEFT", footer, "BOTTOMLEFT", 12, 13)
    ahPip:SetColorTexture(0.39, 0.45, 0.55, 1.0)
    f.ahPip = ahPip

    local ahStatusFS = footer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ahStatusFS:SetPoint("LEFT", ahPip, "RIGHT", 7, 0)
    ahStatusFS:SetJustifyH("LEFT")
    ahStatusFS:SetText("")
    f.ahStatusFS = ahStatusFS

    local searchAllBtn = CreateBorderedBtn(footer, L["BTN_SEARCH_MISSING"] or "Search Missing on AH", 156, 22, function()
        if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(false) end
    end)
    searchAllBtn:SetPoint("BOTTOMRIGHT", footer, "BOTTOMRIGHT", -8, 6)

    local searchMatsBtn = CreateBorderedBtn(footer, L["BTN_SEARCH_MATS"] or "Search Missing Mats", 144, 22, function()
        if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(true) end
    end)
    searchMatsBtn:SetPoint("RIGHT", searchAllBtn, "LEFT", -6, 0)

    f:Hide()
    mainFrame = f
    return f
end

function VK:IsMainFrameShown()
    return mainFrame and mainFrame:IsShown() or false
end

function VK:ToggleMainFrame(dockToAH)
    local f = self:InitMainFrame()
    if f:IsShown() then
        f:Hide()
        return
    end
    if dockToAH then
        local ahf = rawget(_G, "AuctionHouseFrame")
        if ahf and ahf:IsShown() and ahf.GetRight and ahf.GetTop then
            local right = ahf:GetRight()
            local uiW = UIParent:GetWidth()
            f:ClearAllPoints()
            if right and uiW and (right + WIN_W + 12) < uiW then
                f:SetPoint("TOPLEFT", ahf, "TOPRIGHT", 6, 0)
            else
                f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
            end
        end
    end
    self:ScanProfessions()
    self:RefreshMainFrame()
    f:Show()
end

function VK:RefreshMainFrame()
    if not mainFrame then return end
    local db = VK:EnsureDB()
    local L = VK.L or {}
    local cf, specIdx, specName, lvl = self:GetEffectiveProfile()

    local clsHex = GetClassColorHex(cf)
    mainFrame.clsBtn.label:SetText("|cff" .. clsHex .. cf .. "|r")
    mainFrame.specBtn.label:SetText(specName)
    mainFrame.lvlBtn.label:SetText((L["LBL_LVL_SHORT"] or "Lv") .. " " .. tostring(lvl))
    mainFrame.profFS:SetText(self:GetProfSummaryText())

    for k, btn in pairs(modeButtons) do
        SetBtnActive(btn, db.mode == k, true)
    end
    for k, btn in pairs(catButtons) do
        SetBtnActive(btn, db.cat == k, false)
    end

    -- Build current kit analysis from conflict-free slots (only active pick counts)
    VK.WipeTable(lastAnalysis)
    local slots = self:GetKitSlotsForProfile(cf, specIdx, lvl, db.mode)
    local buySum, smartSum = 0, 0
    local readyCount, totalCount = 0, 0

    for i = 1, #rowPool do rowPool[i]:Hide() end

    local y = 0
    local shownIdx = 0
    for i = 1, #slots do
        local slot = slots[i]
        local activeId = self:GetActiveSlotItem(slot)
        local info = activeId and self:AnalyzeItem(activeId) or nil
        if info then
            lastAnalysis[#lastAnalysis + 1] = info
            totalCount = totalCount + 1
            if info.action == "READY" then readyCount = readyCount + 1 end
            buySum = buySum + (info.buyTotalMissing or 0)
            smartSum = smartSum + (info.smartCost or 0)

            if ItemMatchesCat(info.meta.cat, db.cat) then
                shownIdx = shownIdx + 1
                local r = AcquireRow(shownIdx)
                local hasAlts = (#slot.alts > 1)
                local hasMats = (info.matDetails and #info.matDetails > 0)
                r._vkItemId = info.itemId
                r._vkInfo = info
                r._vkSlot = slot
                r._vkSlotKey = slot.key
                r._vkCanExpand = (hasAlts or hasMats)

                -- Alternating zebra row shading
                if shownIdx % 2 == 0 then
                    r._vkBaseR, r._vkBaseG, r._vkBaseB = 0.075, 0.098, 0.142
                else
                    r._vkBaseR, r._vkBaseG, r._vkBaseB = 0.055, 0.075, 0.110
                end
                r:SetBackdropColor(r._vkBaseR, r._vkBaseG, r._vkBaseB, 0.92)

                local st = ACTION_STYLES[info.action] or ACTION_STYLES.BUY
                r.stripe:SetColorTexture(st.stripe[1], st.stripe[2], st.stripe[3], 0.96)
                r.badgeBg:SetBackdropColor(st.bg[1], st.bg[2], st.bg[3], st.bg[4])
                r.badgeBg:SetBackdropBorderColor(st.border[1], st.border[2], st.border[3], st.border[4])

                r.iconTex:SetTexture(VK.GetItemIconSafe(info.itemId))
                local nm = VK.GetItemNameSafe(info.itemId) or info.meta.note or ("Item #" .. info.itemId)
                local qHex = GetQualityColorHex(info.itemId)
                r.nameFS:SetText("|cff" .. qHex .. nm .. "|r |cff64748B(" .. (L["LBL_LVL_SHORT"] or "Lv") .. (info.meta.minLvl or 1) .. ")|r")

                local textW = hasAlts and 210 or 252
                r.nameFS:SetWidth(textW)
                r.noteFS:SetWidth(textW)

                if hasAlts then
                    local pinned = (expandedKey == slot.key) or (activeId ~= slot.alts[1])
                    r.altBtn._vkPinned = pinned
                    r.altBtn.label:SetText(L["BTN_ALT"] or "Alt")
                    if pinned then
                        r.altBtn:SetBackdropColor(0.14, 0.12, 0.06, 0.96)
                        r.altBtn:SetBackdropBorderColor(0.92, 0.72, 0.24, 0.98)
                        r.altBtn.label:SetTextColor(1.00, 0.87, 0.38)
                    else
                        r.altBtn:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
                        r.altBtn:SetBackdropBorderColor(0.25, 0.31, 0.41, 0.90)
                        r.altBtn.label:SetTextColor(0.82, 0.86, 0.93)
                    end
                    r.altBtn:Show()
                else
                    r.altBtn:Hide()
                end

                local note = info.meta.note or ""
                if note ~= "" and string.lower(note) ~= string.lower(nm) then
                    r.noteFS:SetText(note)
                    r.noteFS:Show()
                    r.nameFS:ClearAllPoints()
                    r.nameFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -8)
                else
                    r.noteFS:Hide()
                    r.nameFS:ClearAllPoints()
                    r.nameFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -16)
                end

                local cCol = (info.missing <= 0) and "38D975" or "FBBF24"
                r.countFS:SetText(string.format("|cff%s%d|r / %d", cCol, info.have, info.goal))

                if info.action == "READY" then
                    r.badgeFS:SetText("|cff" .. st.hex .. (L["STATUS_READY"] or "READY") .. "|r")
                elseif info.action == "CRAFT" then
                    r.badgeFS:SetText("|cff" .. st.hex .. (L["STATUS_CRAFT"] or "CRAFT") .. " x" .. tostring(info.craftableNow) .. "|r")
                elseif info.action == "BUY_MATS" then
                    r.badgeFS:SetText("|cff" .. st.hex .. (L["STATUS_MATS"] or "MATS") .. " -" .. tostring(info.savePct) .. "%|r")
                else
                    r.badgeFS:SetText("|cff" .. st.hex .. (L["STATUS_BUY"] or "BUY") .. "|r")
                end

                if info.buyUnitPrice then
                    r.priceFS:SetText(VK.FormatMoney(info.buyUnitPrice))
                else
                    r.priceFS:SetText("|cff64748B-|r")
                end

                r.matsBtn:SetShown(hasMats)
                if r.woBtn then
                    local showWO = (VK.HasGuildLedgerAPI and VK:HasGuildLedgerAPI() and info.profId ~= nil)
                    r.woBtn.label:SetText(L["BTN_ORDER"] or "WO")
                    r.woBtn:SetShown(showWO)
                end
                local rowH = RenderRowDetail(r, info, slot)
                r:SetHeight(rowH)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -y)
                r:Show()
                y = y + rowH + 5
            end
        end
    end
    if scrollChild then
        scrollChild:SetHeight(math.max(1, y))
    end

    local rCol = (totalCount > 0 and readyCount >= totalCount) and "38D975" or "FBBF24"
    mainFrame.readyFS:SetText(string.format("|cff%s%d / %d %s|r", rCol, readyCount, totalCount, L["LBL_READY_COUNT"] or "Ready"))

    local save = math.max(0, buySum - smartSum)
    local saveTxt = (save > 0) and ("   •   |cff38D975" .. (L["LBL_SAVE"] or "Save") .. " " .. VK.FormatMoney(save) .. "|r") or ""
    mainFrame.sumFS:SetText(
        "|cff94A3B8" .. (L["LBL_BUY_TOTAL"] or "Buy Ready-Made:") .. "|r " .. VK.FormatMoney(buySum) ..
        "   •   |cff94A3B8" .. (L["LBL_SMART_TOTAL"] or "With Self-Craft:") .. "|r " .. VK.FormatMoney(smartSum) .. saveTxt
    )

    local ahConnected = self.IsAuctionHouseOpen and self:IsAuctionHouseOpen()
    local hasAuc = self.HasAuctionatorAPI and self:HasAuctionatorAPI()
    local aucSuffix = hasAuc and ("   •   |cff94A3B8" .. (L["LBL_AUCTIONATOR_DB"] or "Auctionator DB") .. "|r") or ""
    if ahConnected then
        mainFrame.ahPip:SetColorTexture(0.22, 0.85, 0.46, 1.0)
        mainFrame.ahStatusFS:SetText("|cff38D975" .. (L["LBL_AH_CONNECTED"] or "AH Connected") .. "|r" .. aucSuffix)
    else
        mainFrame.ahPip:SetColorTexture(0.39, 0.45, 0.55, 1.0)
        mainFrame.ahStatusFS:SetText("|cff94A3B8" .. (L["LBL_AH_CLOSED"] or "AH Closed") .. "|r" .. aucSuffix)
    end

    if self.UpdateAHButtonBadge then
        self:UpdateAHButtonBadge()
    end
end

function VK:SearchMissingKitOnAH(matsMode)
    if #lastAnalysis == 0 then
        local cf, specIdx, _, lvl = self:GetEffectiveProfile()
        local slots = self:GetKitSlotsForProfile(cf, specIdx, lvl, VK:EnsureDB().mode)
        for i = 1, #slots do
            local activeId = self:GetActiveSlotItem(slots[i])
            local info = activeId and self:AnalyzeItem(activeId) or nil
            if info then lastAnalysis[#lastAnalysis + 1] = info end
        end
    end

    local names, seen = {}, {}
    local function pushName(itemId)
        local nm = VK.GetItemNameSafe(itemId)
        if nm and not seen[nm] then
            seen[nm] = true
            names[#names + 1] = nm
        end
    end

    for i = 1, #lastAnalysis do
        local info = lastAnalysis[i]
        if matsMode then
            if info.canProf and info.missing > 0 and info.matDetails then
                for j = 1, #info.matDetails do
                    local m = info.matDetails[j]
                    if m.buyQty > 0 then pushName(m.itemId) end
                end
            end
        else
            if info.missing > 0 and info.action ~= "CRAFT" then
                pushName(info.itemId)
            end
        end
    end

    if #names == 0 then
        local L = VK.L or {}
        VK.Print(matsMode and (L["LBL_NO_MISSING_MATS"] or "No missing crafting reagents.") or (L["LBL_NOTHING_MISSING"] or "Everything in this kit is already ready!"))
        return
    end
    self:SearchNamesOnAH(names)
end
