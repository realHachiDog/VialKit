-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\GuildBridge.lua
-- Optional integration with Guild Ledger: Forever (`_G.GuildLedgerAPI` v2)
-- Sends craftable consumables directly into Guild Ledger Work Orders with mats & crafter lookup
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local _, VK = ...

local function GetGuildLedgerAPI()
    local api = rawget(_G, "GuildLedgerAPI")
    if type(api) == "table" and type(api.OpenWorkOrder) == "function" and type(api.FindGuildCrafters) == "function" then
        return api
    end
    return nil
end

function VK:HasGuildLedgerAPI()
    if IsInGuild and not IsInGuild() then return false end
    return GetGuildLedgerAPI() ~= nil
end

function VK:GetGuildCraftersForItem(itemId)
    local api = GetGuildLedgerAPI()
    if not api or (IsInGuild and not IsInGuild()) then return {} end
    local meta = VK.ITEMS and VK.ITEMS[itemId]
    local itemName = VK.GetItemNameSafe(itemId) or (meta and meta.note) or ""
    local profName = (meta and meta.prof and VK.PROF_NAMES_EN and VK.PROF_NAMES_EN[meta.prof]) or ""
    if itemName == "" and profName == "" then return {} end

    local ok, list = pcall(api.FindGuildCrafters, api, itemName, profName)
    if ok and type(list) == "table" then
        return list
    end
    return {}
end

function VK:BuildWorkOrderNote(info)
    if type(info) ~= "table" then return "" end
    local needQty = math.max(1, info.missing or info.goal or 1)
    local haveMats = (info.matDetails and #info.matDetails > 0 and (info.craftableNow or 0) >= needQty)
    local prefix = haveMats
        and ("[VialKit] x" .. tostring(needQty) .. " — Mats ready: ")
        or  ("[VialKit] x" .. tostring(needQty) .. " — Mats: ")

    local parts = {}
    if info.matDetails and #info.matDetails > 0 then
        for i = 1, #info.matDetails do
            local m = info.matDetails[i]
            local req = (m.perCraft or 1) * needQty
            local mName = VK.GetItemNameSafe(m.itemId) or ("#" .. tostring(m.itemId))
            parts[#parts + 1] = tostring(req) .. "x " .. mName
        end
    end

    local note = prefix .. (#parts > 0 and table.concat(parts, ", ") or "see item")
    if string.len(note) > 180 then
        note = string.sub(note, 1, 177) .. "..."
    end
    return note
end

function VK:SendWorkOrderToGuildLedger(info, preferDirect)
    local api = GetGuildLedgerAPI()
    if not api or (IsInGuild and not IsInGuild()) or type(info) ~= "table" then
        return false
    end

    local itemName = VK.GetItemNameSafe(info.itemId) or (info.meta and info.meta.note) or ("Item #" .. tostring(info.itemId))
    local needQty = math.max(1, info.missing or info.goal or 1)
    local itemTitle = itemName .. " x" .. tostring(needQty)
    local profName = (info.profId and VK.PROF_NAMES_EN and VK.PROF_NAMES_EN[info.profId]) or ""
    local haveMats = (info.matDetails and #info.matDetails > 0 and (info.craftableNow or 0) >= needQty) and true or false
    local note = self:BuildWorkOrderNote(info)

    local isDirect = false
    local targetCrafter = nil
    if preferDirect then
        local crafters = self:GetGuildCraftersForItem(info.itemId)
        for i = 1, #crafters do
            local c = crafters[i]
            if c and c.online and c.knowsRecipe and c.player and c.player ~= "" then
                isDirect = true
                targetCrafter = c.player
                break
            end
        end
        if not targetCrafter then
            for i = 1, #crafters do
                local c = crafters[i]
                if c and c.online and c.player and c.player ~= "" then
                    isDirect = true
                    targetCrafter = c.player
                    break
                end
            end
        end
    end

    local ok, opened = pcall(api.OpenWorkOrder, api, {
        itemName      = itemTitle,
        profession    = profName,
        haveMats      = haveMats,
        note          = note,
        isDirect      = isDirect,
        targetCrafter = targetCrafter,
    })
    return ok and opened == true
end
