-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\CraftEngine.lua
-- Profession scanner, live C_TradeSkillUI recipe sync, Bags+Bank craft & cost analyzer
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local _, VK = ...

local legacyGetProfessions     = rawget(_G, "GetProfessions")
local legacyGetProfessionInfo  = rawget(_G, "GetProfessionInfo")
local legacyGetItemCount       = rawget(_G, "GetItemCount")

local function GetItemCountSafe(itemId, includeBank)
    if type(itemId) ~= "number" then return 0 end
    if C_Item and C_Item.GetItemCount then
        local ok, n = pcall(C_Item.GetItemCount, itemId, includeBank)
        if ok and not VK.IsSecretValue(n) and type(n) == "number" then
            return n
        end
    end
    if type(legacyGetItemCount) == "function" then
        local ok, n = pcall(legacyGetItemCount, itemId, includeBank)
        if ok and not VK.IsSecretValue(n) and type(n) == "number" then
            return n
        end
    end
    return 0
end

function VK:ScanProfessions()
    VK.WipeTable(self.professions)
    VK.WipeTable(self.profNames)
    if type(legacyGetProfessions) ~= "function" or type(legacyGetProfessionInfo) ~= "function" then
        return
    end
    local ok, p1, p2, _, p4, p5 = pcall(legacyGetProfessions)
    if not ok then return end
    local slots = { p1, p2, p4, p5 }
    for i = 1, 4 do
        local idx = slots[i]
        if type(idx) == "number" then
            local okI, name, _, rank, _, _, _, skillLine = pcall(legacyGetProfessionInfo, idx)
            if okI and not VK.IsSecretValue(skillLine) and type(skillLine) == "number" then
                self.professions[skillLine] = (not VK.IsSecretValue(rank) and type(rank) == "number") and rank or 1
                self.profNames[skillLine] = (not VK.IsSecretValue(name) and type(name) == "string") and name or (VK.PROF_NAMES_EN[skillLine] or "?")
            end
        end
    end
end

function VK:GetProfSummaryText()
    local parts = {}
    for _, sl in ipairs({ 171, 185, 129, 164, 333, 202 }) do
        local rk = self.professions[sl]
        if rk then
            local nm = self.profNames[sl] or VK.PROF_NAMES_EN[sl] or tostring(sl)
            parts[#parts + 1] = string.format("|cff10B981%s|r |cffCBD5E1%d|r", nm, rk)
        end
    end
    if #parts == 0 then
        return "|cff94A3B8" .. (VK.L["LBL_NO_PROFS"] or "No crafting professions detected") .. "|r"
    end
    return table.concat(parts, "  •  ")
end

-- Live C_TradeSkillUI recipe cache: updates exact Forever reagent lists when user opens a profession window
local function SyncOpenTradeSkill()
    local ts = C_TradeSkillUI
    if not (ts and ts.GetAllRecipeIDs and ts.GetRecipeInfo and ts.GetRecipeSchematic) then return end
    local db = VK:EnsureDB()
    local okLine, lineInfo = pcall(ts.GetBaseProfessionInfo)
    local profId = (okLine and type(lineInfo) == "table" and type(lineInfo.professionID) == "number") and lineInfo.professionID or nil
    if not profId then return end

    local okIds, recipeIds = pcall(ts.GetAllRecipeIDs)
    if not okIds or type(recipeIds) ~= "table" then return end

    for i = 1, #recipeIds do
        local rid = recipeIds[i]
        local okR, rInfo = pcall(ts.GetRecipeInfo, rid)
        if okR and type(rInfo) == "table" and rInfo.learned then
            local okS, schem = pcall(ts.GetRecipeSchematic, rid, false)
            if okS and type(schem) == "table" and type(schem.outputItemID) == "number" then
                local outId = schem.outputItemID
                if VK.ITEMS[outId] and type(schem.reagentSlotSchematics) == "table" then
                    local mats = {}
                    for j = 1, #schem.reagentSlotSchematics do
                        local slot = schem.reagentSlotSchematics[j]
                        if type(slot) == "table" and type(slot.reagents) == "table" and slot.reagents[1] then
                            local mid = slot.reagents[1].itemID
                            local qty = slot.quantityRequired or 1
                            if type(mid) == "number" and type(qty) == "number" and qty > 0 then
                                mats[#mats + 1] = { mid, qty }
                            end
                        end
                    end
                    if #mats > 0 then
                        db.liveRecipes[outId] = { prof = profId, mats = mats }
                    end
                end
            end
        end
    end
end

-- Price lookup: Auctionator DB -> VialKit native AH cache -> Auctionator vendor price
function VK:GetItemPrice(itemId)
    if type(itemId) ~= "number" then return nil, "none" end
    local auc = rawget(_G, "Auctionator")
    if type(auc) == "table" and type(auc.API) == "table" and type(auc.API.v1) == "table" then
        local getAuc = auc.API.v1.GetAuctionPriceByItemID
        if type(getAuc) == "function" then
            local ok, p = pcall(getAuc, "VialKit", itemId)
            if ok and not VK.IsSecretValue(p) and type(p) == "number" and p > 0 then
                return p, "ah"
            end
        end
    end

    local db = VK:EnsureDB()
    local cached = db.ahPrices and db.ahPrices[itemId]
    if type(cached) == "number" and cached > 0 then
        return cached, "cache"
    end

    if type(auc) == "table" and type(auc.API) == "table" and type(auc.API.v1) == "table" then
        local getVendor = auc.API.v1.GetVendorPriceByItemID
        if type(getVendor) == "function" then
            local okV, vp = pcall(getVendor, "VialKit", itemId)
            if okV and not VK.IsSecretValue(vp) and type(vp) == "number" and vp > 0 then
                return vp, "vendor"
            end
        end
    end
    return nil, "none"
end

function VK:GetRecipeForItem(itemId)
    local db = VK:EnsureDB()
    local live = db.liveRecipes and db.liveRecipes[itemId]
    if live and type(live.mats) == "table" and #live.mats > 0 then
        return live.prof, live.mats, true
    end
    local meta = VK.ITEMS[itemId]
    if meta and meta.prof and type(meta.mats) == "table" and #meta.mats > 0 then
        return meta.prof, meta.mats, false
    end
    return nil, nil, false
end

function VK:AnalyzeItem(itemId, customGoal)
    local meta = VK.ITEMS[itemId]
    if not meta then return nil end

    local db = VK:EnsureDB()
    local goal = customGoal or (db.goals and db.goals[itemId]) or meta.goal or 5
    local inBags = GetItemCountSafe(itemId, false)
    local totalHave = GetItemCountSafe(itemId, true)
    local inBank = math.max(0, totalHave - inBags)
    local missing = math.max(0, goal - totalHave)

    local buyUnitPrice, priceSrc = self:GetItemPrice(itemId)
    local buyTotalMissing = (buyUnitPrice and missing > 0) and (buyUnitPrice * missing) or 0

    local profId, mats, isLive = self:GetRecipeForItem(itemId)
    local canProf = (profId ~= nil) and (self.professions[profId] ~= nil)
    local craftableNow = 0
    ---@type number?
    local craftUnitCost = 0
    local allMatsPriced = false
    local matDetails = {}
    local missingMatsTotalCost = 0

    if mats and #mats > 0 then
        allMatsPriced = true
        craftableNow = math.huge
        for i = 1, #mats do
            local mid = mats[i][1]
            local perCraft = mats[i][2] or 1
            local mHave = GetItemCountSafe(mid, true)
            local mBags = GetItemCountSafe(mid, false)
            local mBank = math.max(0, mHave - mBags)
            local makes = math.floor(mHave / perCraft)
            if makes < craftableNow then craftableNow = makes end

            local mUnit = self:GetItemPrice(mid)
            if mUnit then
                craftUnitCost = craftUnitCost + (mUnit * perCraft)
            else
                allMatsPriced = false
            end

            local needTotal = perCraft * missing
            local buyMatQty = math.max(0, needTotal - mHave)
            if mUnit and buyMatQty > 0 then
                missingMatsTotalCost = missingMatsTotalCost + (mUnit * buyMatQty)
            end
            matDetails[#matDetails + 1] = {
                itemId   = mid,
                perCraft = perCraft,
                have     = mHave,
                inBank   = mBank,
                need     = needTotal,
                buyQty   = buyMatQty,
                unit     = mUnit,
            }
        end
        if craftableNow == math.huge then craftableNow = 0 end
    end

    if not allMatsPriced then craftUnitCost = nil end

    -- Smart recommendation
    local action = "BUY"
    local savePct = 0
    local smartCost = buyTotalMissing

    if missing <= 0 then
        action = "READY"
        smartCost = 0
    elseif canProf and craftableNow >= missing then
        action = "CRAFT"
        smartCost = 0
    elseif canProf and craftableNow > 0 then
        action = "CRAFT"
        local rem = missing - craftableNow
        if buyUnitPrice then
            smartCost = buyUnitPrice * rem
        else
            smartCost = 0
        end
    elseif canProf and craftUnitCost and buyUnitPrice and craftUnitCost < buyUnitPrice then
        action = "BUY_MATS"
        savePct = math.floor(((buyUnitPrice - craftUnitCost) / buyUnitPrice) * 100 + 0.5)
        smartCost = missingMatsTotalCost
    end

    return {
        itemId          = itemId,
        meta            = meta,
        goal            = goal,
        inBags          = inBags,
        inBank          = inBank,
        have            = totalHave,
        missing         = missing,
        buyUnitPrice    = buyUnitPrice,
        priceSrc        = priceSrc,
        buyTotalMissing = buyTotalMissing,
        profId          = profId,
        canProf         = canProf,
        isLiveRecipe    = isLive,
        craftableNow    = craftableNow,
        craftUnitCost   = craftUnitCost,
        matDetails      = matDetails,
        smartCost       = smartCost,
        action          = action,
        savePct         = savePct,
    }
end

local ceEv = CreateFrame("Frame")
ceEv:RegisterEvent("SKILL_LINES_CHANGED")
ceEv:RegisterEvent("BAG_UPDATE_DELAYED")
ceEv:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
pcall(ceEv.RegisterEvent, ceEv, "TRADE_SKILL_SHOW")
pcall(ceEv.RegisterEvent, ceEv, "TRADE_SKILL_LIST_UPDATE")
ceEv:SetScript("OnEvent", function(_, event)
    if event == "SKILL_LINES_CHANGED" then
        VK:ScanProfessions()
    elseif event == "TRADE_SKILL_SHOW" or event == "TRADE_SKILL_LIST_UPDATE" then
        VK:ScanProfessions()
        SyncOpenTradeSkill()
    end
    if VK.IsMainFrameShown and VK:IsMainFrameShown() and VK.RefreshMainFrame then
        VK:RefreshMainFrame()
    end
end)
