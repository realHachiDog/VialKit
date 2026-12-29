-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\Init.lua
-- Namespace, SavedVariables, spec/class detection, formatting & slash commands
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local ADDON_NAME, VK = ...
_G.VialKit = VK

VK.name        = ADDON_NAME
VK.version     = "1.0.0"
VK.L           = VK.L or {}
VK.professions = {} -- [skillLineID] = rank
VK.profNames   = {} -- [skillLineID] = name

VK.MODES = { "leveling", "budget", "prebis", "raid", "resist" }
VK.CATS  = { "all", "flask_elixir", "potion", "food", "weapon", "utility", "resist" }

VK.CLASSES = {
    "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
    "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}

VK.SPEC_NAMES = {
    WARRIOR = { "Arms", "Fury", "Protection" },
    PALADIN = { "Holy", "Protection", "Retribution" },
    HUNTER  = { "Beast Mastery", "Marksmanship", "Survival" },
    ROGUE   = { "Assassination", "Combat", "Subtlety" },
    PRIEST  = { "Discipline", "Holy", "Shadow" },
    SHAMAN  = { "Elemental", "Enhancement", "Restoration" },
    MAGE    = { "Arcane", "Fire", "Frost" },
    WARLOCK = { "Affliction", "Demonology", "Destruction" },
    DRUID   = { "Balance", "Feral", "Restoration" },
}

VK.PROF_NAMES_EN = {
    [171] = "Alchemy",
    [185] = "Cooking",
    [129] = "First Aid",
    [164] = "Blacksmithing",
    [333] = "Enchanting",
    [202] = "Engineering",
}

VK.DEFAULTS = {
    mode          = "leveling",
    cat           = "all",
    minimapShown  = true,
    minimapAngle  = 210,
    goals         = {}, -- [itemId] = customQty
    altPicks      = {}, -- [slotKey] = chosenItemId
    liveRecipes   = {}, -- [itemId] = { prof = id, mats = { { id, qty }, ... } }
    ahPrices      = {}, -- [itemId] = copperPrice
    windowPoint   = "CENTER",
    windowRel     = "CENTER",
    windowX       = 0,
    windowY       = 0,
}

local issecretvalueFn  = rawget(_G, "issecretvalue")
local canaccessvalueFn = rawget(_G, "canaccessvalue")
local legacyGetTabs    = rawget(_G, "GetNumTalentTabs")
local legacyGetTabInfo = rawget(_G, "GetTalentTabInfo")
local legacyGetSpec    = rawget(_G, "GetSpecialization")
local legacyItemInfo   = rawget(_G, "GetItemInfo")
local legacyItemIcon   = rawget(_G, "GetItemIcon")

local itemNameCache = {}
local itemTexCache  = {}

function VK.IsSecretValue(v)
    if v == nil then return false end
    if type(issecretvalueFn) == "function" then
        local ok, res = pcall(issecretvalueFn, v)
        if ok and res then return true end
    end
    if type(canaccessvalueFn) == "function" then
        local ok, res = pcall(canaccessvalueFn, v)
        if ok and res == false then return true end
    end
    return false
end

function VK.WipeTable(t)
    if type(t) ~= "table" then return end
    if type(wipe) == "function" then
        wipe(t)
        return
    end
    for k in pairs(t) do
        t[k] = nil
    end
end

function VK.Print(msg)
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage("|cff10B981[VialKit]|r " .. tostring(msg))
    end
end

function VK:EnsureDB()
    if type(_G.VialKitDB) ~= "table" then
        _G.VialKitDB = {}
    end
    local db = _G.VialKitDB
    for k, v in pairs(VK.DEFAULTS) do
        if db[k] == nil then
            if type(v) == "table" then
                db[k] = {}
            else
                db[k] = v
            end
        end
    end
    if type(db.goals) ~= "table" then db.goals = {} end
    if type(db.altPicks) ~= "table" then db.altPicks = {} end
    if type(db.liveRecipes) ~= "table" then db.liveRecipes = {} end
    if type(db.ahPrices) ~= "table" then db.ahPrices = {} end
    local validMode = false
    for i = 1, #VK.MODES do
        if db.mode == VK.MODES[i] then validMode = true; break end
    end
    if not validMode then db.mode = "leveling" end
    return db
end

function VK:ResetDB()
    if type(_G.VialKitDB) ~= "table" then
        _G.VialKitDB = {}
    end
    local db = _G.VialKitDB
    local savedLive = db.liveRecipes
    local savedPrices = db.ahPrices
    VK.WipeTable(db)
    for k, v in pairs(VK.DEFAULTS) do
        if type(v) == "table" then
            db[k] = {}
        else
            db[k] = v
        end
    end
    if type(savedLive) == "table" then db.liveRecipes = savedLive end
    if type(savedPrices) == "table" then db.ahPrices = savedPrices end
    VK.overrideClass = nil
    VK.overrideSpec  = nil
    VK.overrideLevel = nil
    if VK.RefreshMainFrame then VK:RefreshMainFrame() end
    if VK.UpdateMinimapVisibility then VK:UpdateMinimapVisibility() end
end

function VK.FormatMoney(copper)
    if type(copper) ~= "number" or copper <= 0 then
        return "|cff94A3B8" .. (VK.L["LBL_NO_PRICE"] or "no price") .. "|r"
    end
    local total = math.floor(copper + 0.5)
    local g = math.floor(total / 10000)
    local s = math.floor((total % 10000) / 100)
    local c = total % 100
    if g > 0 then
        return string.format("|cffFFD700%dg|r |cffC7C7CF%ds|r", g, s)
    elseif s > 0 then
        return string.format("|cffC7C7CF%ds|r |cffEDA55F%dc|r", s, c)
    end
    return string.format("|cffEDA55F%dc|r", c)
end

function VK.GetItemNameSafe(itemId)
    if type(itemId) ~= "number" then return nil end
    if itemNameCache[itemId] then return itemNameCache[itemId] end
    if C_Item and C_Item.GetItemNameByID then
        local ok, nm = pcall(C_Item.GetItemNameByID, itemId)
        if ok and not VK.IsSecretValue(nm) and type(nm) == "string" and nm ~= "" then
            itemNameCache[itemId] = nm
            return nm
        end
    end
    if C_Item and C_Item.GetItemInfo then
        local ok, nm = pcall(C_Item.GetItemInfo, itemId)
        if ok and not VK.IsSecretValue(nm) and type(nm) == "string" and nm ~= "" then
            itemNameCache[itemId] = nm
            return nm
        end
    end
    if type(legacyItemInfo) == "function" then
        local ok, nm = pcall(legacyItemInfo, itemId)
        if ok and not VK.IsSecretValue(nm) and type(nm) == "string" and nm ~= "" then
            itemNameCache[itemId] = nm
            return nm
        end
    end
    return nil
end

function VK.GetItemIconSafe(itemId)
    if type(itemId) ~= "number" then return 134400 end
    if itemTexCache[itemId] then return itemTexCache[itemId] end
    if C_Item and C_Item.GetItemIconByID then
        local ok, tex = pcall(C_Item.GetItemIconByID, itemId)
        if ok and not VK.IsSecretValue(tex) and tex ~= nil then
            itemTexCache[itemId] = tex
            return tex
        end
    end
    if type(legacyItemIcon) == "function" then
        local ok, tex = pcall(legacyItemIcon, itemId)
        if ok and not VK.IsSecretValue(tex) and tex ~= nil then
            itemTexCache[itemId] = tex
            return tex
        end
    end
    return 134400
end

function VK.GetPlayerClassFile()
    if not UnitClass then return "WARRIOR" end
    local _, cf = UnitClass("player")
    if VK.IsSecretValue(cf) or type(cf) ~= "string" then return "WARRIOR" end
    return cf
end

function VK.GetPlayerLevelSafe()
    if not UnitLevel then return 60 end
    local ok, lvl = pcall(UnitLevel, "player")
    if ok and not VK.IsSecretValue(lvl) and type(lvl) == "number" and lvl > 0 then
        return lvl
    end
    return 60
end

local function PickBestSpec(p1, p2, p3)
    local idx, best = 1, p1
    if p2 > best then idx = 2; best = p2 end
    if p3 > best then idx = 3; best = p3 end
    return idx, (p1 + p2 + p3)
end

-- WoW: Forever (16001) spec detector: checks Classic TalentTabs & C_Traits before GetSpecialization()
function VK.DetectPlayerSpec()
    if type(legacyGetTabs) == "function" and type(legacyGetTabInfo) == "function" then
        local okN, numTabs = pcall(legacyGetTabs)
        if okN and type(numTabs) == "number" and numTabs >= 3 then
            local pts = { 0, 0, 0 }
            for i = 1, 3 do
                local okT, a, b, c, d, e = pcall(legacyGetTabInfo, i)
                if okT then
                    local spent = (type(e) == "number" and e) or (type(c) == "number" and c) or 0
                    if type(d) == "number" and type(e) ~= "number" then spent = d end
                    if not VK.IsSecretValue(spent) and type(spent) == "number" then
                        pts[i] = spent
                    end
                end
                local _ = a; _ = b
            end
            local idx, total = PickBestSpec(pts[1], pts[2], pts[3])
            if total > 0 then return idx end
        end
    end

    if C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_Traits and C_Traits.GetConfigInfo then
        local okC, cfgId = pcall(C_ClassTalents.GetActiveConfigID)
        if okC and not VK.IsSecretValue(cfgId) and type(cfgId) == "number" and cfgId > 0 then
            local okI, info = pcall(C_Traits.GetConfigInfo, cfgId)
            if okI and type(info) == "table" and type(info.treeIDs) == "table" then
                if #info.treeIDs >= 3 and C_Traits.GetTreeCurrencyInfo then
                    local pts = { 0, 0, 0 }
                    for i = 1, 3 do
                        local okCur, list = pcall(C_Traits.GetTreeCurrencyInfo, cfgId, info.treeIDs[i], true)
                        if okCur and type(list) == "table" then
                            for j = 1, #list do
                                local sp = list[j] and list[j].spent
                                if not VK.IsSecretValue(sp) and type(sp) == "number" then
                                    pts[i] = pts[i] + sp
                                end
                            end
                        end
                    end
                    local idx, total = PickBestSpec(pts[1], pts[2], pts[3])
                    if total > 0 then return idx end
                elseif #info.treeIDs == 1 and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo then
                    local okN, nodes = pcall(C_Traits.GetTreeNodes, info.treeIDs[1])
                    if okN and type(nodes) == "table" and #nodes > 0 then
                        local minX, maxX = math.huge, -math.huge
                        local recs = {}
                        for j = 1, #nodes do
                            local okD, nd = pcall(C_Traits.GetNodeInfo, cfgId, nodes[j])
                            if okD and type(nd) == "table" and type(nd.posX) == "number" then
                                if nd.posX < minX then minX = nd.posX end
                                if nd.posX > maxX then maxX = nd.posX end
                                local rk = (not VK.IsSecretValue(nd.ranksPurchased) and type(nd.ranksPurchased) == "number") and nd.ranksPurchased or 0
                                if rk > 0 then
                                    recs[#recs + 1] = { x = nd.posX, r = rk }
                                end
                            end
                        end
                        if #recs > 0 and maxX > minX then
                            local span = maxX - minX
                            local pts = { 0, 0, 0 }
                            for j = 1, #recs do
                                local bucket = math.min(3, math.max(1, math.floor(((recs[j].x - minX) / span) * 3) + 1))
                                pts[bucket] = pts[bucket] + recs[j].r
                            end
                            local idx, total = PickBestSpec(pts[1], pts[2], pts[3])
                            if total > 0 then return idx end
                        end
                    end
                end
            end
        end
    end

    if C_SpecializationInfo and C_SpecializationInfo.GetSpecialization then
        local okS, s = pcall(C_SpecializationInfo.GetSpecialization)
        if okS and not VK.IsSecretValue(s) and type(s) == "number" and s >= 1 and s <= 3 then
            return s
        end
    elseif type(legacyGetSpec) == "function" then
        local okS, s = pcall(legacyGetSpec)
        if okS and not VK.IsSecretValue(s) and type(s) == "number" and s >= 1 and s <= 3 then
            return s
        end
    end
    return 1
end

function VK:GetEffectiveProfile()
    local cf = self.overrideClass or VK.GetPlayerClassFile()
    local spec = self.overrideSpec or VK.DetectPlayerSpec()
    local lvl = self.overrideLevel or VK.GetPlayerLevelSafe()
    local names = VK.SPEC_NAMES[cf] or VK.SPEC_NAMES.WARRIOR
    local specName = names[spec] or names[1]
    return cf, spec, specName, lvl
end

function VK.CycleValue(list, cur)
    for i = 1, #list do
        if list[i] == cur then
            return list[(i % #list) + 1]
        end
    end
    return list[1]
end

function VK.MakeSlotKey(alts)
    if type(alts) ~= "table" or #alts == 0 then return "" end
    local parts = {}
    for i = 1, #alts do
        parts[i] = tostring(alts[i])
    end
    return table.concat(parts, ",")
end

function VK:GetActiveSlotItem(slot)
    if type(slot) ~= "table" or type(slot.alts) ~= "table" or #slot.alts == 0 then
        return nil
    end
    local db = self:EnsureDB()
    local picked = db.altPicks and db.altPicks[slot.key]
    if picked then
        for i = 1, #slot.alts do
            if slot.alts[i] == picked then
                return picked
            end
        end
    end
    return slot.alts[1]
end

function VK:SetActiveSlotItem(slotKey, itemId)
    if not slotKey or slotKey == "" or type(itemId) ~= "number" then return end
    local db = self:EnsureDB()
    db.altPicks[slotKey] = itemId
    if self.IsMainFrameShown and self:IsMainFrameShown() and self.RefreshMainFrame then
        self:RefreshMainFrame()
    end
end

function VK:CycleSlotItem(slot)
    if type(slot) ~= "table" or type(slot.alts) ~= "table" or #slot.alts < 2 then return end
    local activeId = self:GetActiveSlotItem(slot)
    local nextId = slot.alts[1]
    for i = 1, #slot.alts do
        if slot.alts[i] == activeId then
            nextId = slot.alts[(i % #slot.alts) + 1]
            break
        end
    end
    self:SetActiveSlotItem(slot.key, nextId)
end

local function HandleSlash(msg)
    local db = VK:EnsureDB()
    local input = strtrim and strtrim(msg or "") or tostring(msg or "")
    local cmd, arg = string.match(string.lower(input), "^(%S*)%s*(.*)$")

    if cmd == "" or cmd == "toggle" or cmd == "show" then
        if VK.ToggleMainFrame then VK:ToggleMainFrame() end
    elseif cmd == "mode" then
        for i = 1, #VK.MODES do
            if arg == VK.MODES[i] then
                db.mode = arg
                if VK.RefreshMainFrame then VK:RefreshMainFrame() end
                VK.Print("Mode: |cffE5B842" .. string.upper(db.mode) .. "|r")
                return
            end
        end
        VK.Print("Usage: /vk mode leveling|budget|prebis|raid|resist")
    elseif cmd == "ah" then
        if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(false) end
    elseif cmd == "mats" then
        if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(true) end
    elseif cmd == "minimap" then
        db.minimapShown = not db.minimapShown
        if VK.UpdateMinimapVisibility then VK:UpdateMinimapVisibility() end
        VK.Print("Minimap button: " .. (db.minimapShown and "|cff38D975ON|r" or "|cff94A3B8OFF|r"))
    elseif cmd == "reset" then
        VK:ResetDB()
        VK.Print("Settings & window position reset.")
    else
        VK.Print("Commands: /vk | /vk mode leveling|budget|prebis|raid|resist | /vk ah | /vk mats | /vk minimap | /vk reset")
    end
end

_G.SLASH_VIALKIT1 = "/vk"
_G.SLASH_VIALKIT2 = "/vialkit"
_G.SlashCmdList["VIALKIT"] = HandleSlash

local boot = CreateFrame("Frame")
boot:RegisterEvent("ADDON_LOADED")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        VK:EnsureDB()
    elseif event == "PLAYER_LOGIN" then
        VK:EnsureDB()
        if VK.ScanProfessions then VK:ScanProfessions() end
        if VK.InitAuctionBridge then VK:InitAuctionBridge() end
        if VK.InitMinimapButton then VK:InitMinimapButton() end
        if VK.InitMainFrame then VK:InitMainFrame() end
        VK.Print("v" .. VK.version .. " loaded. Type |cffE5B842/vk|r or open the Auction House.")
        self:UnregisterEvent("PLAYER_LOGIN")
    end
end)
