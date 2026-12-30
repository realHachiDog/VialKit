-- Copyright (c) 2026 Hachi (realHachiDog). All Rights Reserved.
-- VialKit - Core\MainFrame.lua
-- Modern Voyager/BisChat-inspired consumable checklist, self-craft breakdown & AH shopping UI
-- Pixel-snapped crisp icons + smooth GPU-accelerated UI animations
-- Pure Lua 5.1 / WoW: Forever (16001) - Zero external libraries

local _, VK = ...

local WHITE_TEX = "Interface\\Buttons\\WHITE8x8"
local ICON_TEX  = "Interface\\AddOns\\VialKit\\Media\\Icon"

local WIN_W   = 748
local WIN_H   = 560
local RAIL    = 12
local ROW_W   = 706 -- fits inside ListCard (724) with 4px left pad + 6px scrollbar + 4px right pad
local MODE_W  = 140
local MODE_GAP = 6

local ACTION_STYLES = {
    READY    = { stripe = { 0.22, 0.85, 0.46 }, bg = { 0.08, 0.21, 0.13, 0.92 }, border = { 0.22, 0.85, 0.46, 0.65 }, hex = "38D975" },
    CRAFT    = { stripe = { 0.06, 0.78, 0.62 }, bg = { 0.05, 0.21, 0.19, 0.92 }, border = { 0.06, 0.78, 0.62, 0.65 }, hex = "10B981" },
    BUY_MATS = { stripe = { 0.96, 0.72, 0.16 }, bg = { 0.23, 0.17, 0.05, 0.92 }, border = { 0.96, 0.72, 0.16, 0.70 }, hex = "FFD700" },
    BUY      = { stripe = { 0.38, 0.65, 0.98 }, bg = { 0.08, 0.15, 0.27, 0.92 }, border = { 0.38, 0.65, 0.98, 0.68 }, hex = "60A5FA" },
}

local CAT_ICON_KEYS = {
    all          = "all",
    flask_elixir = "flask",
    potion       = "potion",
    food         = "food",
    weapon       = "weapon",
    utility      = "utility",
    resist       = "resist",
}

---@type any
local mainFrame             = nil
---@type ScrollFrame?
local scrollFrame           = nil
---@type Frame?
local scrollChild           = nil
---@type any
local scrollTrack           = nil
---@type any
local scrollThumb           = nil
---@type any
local modeSlider            = nil
---@type any
local modeSliderDriver      = nil
local modeSliderCurX        = nil
local modeButtons           = {}
local catButtons            = {}
local themedBtns            = {}
local rowPool               = {}
local expandedKey           = nil
local lastAnimatedExpandKey = nil
local pendingCascade        = false
local lastAnalysis          = {}

local function CurTheme()
    return VK.GetTheme and VK.GetTheme() or {
        name       = "Obsidian",
        bg         = { 0.036, 0.044, 0.064, 0.97 },
        headerBg   = { 0.048, 0.060, 0.088, 0.98 },
        cardBg     = { 0.042, 0.054, 0.078, 0.96 },
        rowA       = { 0.054, 0.070, 0.102, 0.94 },
        rowB       = { 0.068, 0.088, 0.126, 0.94 },
        insetBg    = { 0.028, 0.038, 0.060, 0.97 },
        btnBg      = { 0.078, 0.098, 0.140, 0.95 },
        btnHover   = { 0.112, 0.142, 0.198, 0.98 },
        border     = { 0.220, 0.275, 0.365, 0.92 },
        borderSoft = { 0.165, 0.210, 0.285, 0.85 },
        accent     = { 0.063, 0.725, 0.506, 1.00 },
        accent2    = { 0.910, 0.722, 0.259, 1.00 },
        accentHex  = "10B981",
        accent2Hex = "E8B842",
    }
end

local function CrispEdge(frame)
    if VK.GetCrispEdgeSize then
        return VK.GetCrispEdgeSize(frame)
    end
    return 1
end

local function SnapPx(frame, val)
    if VK.SnapPx then
        return VK.SnapPx(frame, val)
    end
    return math.floor(val + 0.5)
end

-- Pixel-snapped crisp texture loader with TRILINEAR filtering so identical icons render identically on every row
local function ApplyCrispIcon(tex, path, size, parentFrame)
    if not tex or not path then return end
    local ok = pcall(tex.SetTexture, tex, path, "CLAMP", "CLAMP", "TRILINEAR")
    if not ok then
        tex:SetTexture(path)
    end
    if tex.SetSnapToPixelGrid then
        pcall(tex.SetSnapToPixelGrid, tex, true)
    end
    if tex.SetTexelSnappingBias then
        pcall(tex.SetTexelSnappingBias, tex, 0)
    end
    if size then
        local sz = SnapPx(parentFrame, size)
        tex:SetSize(sz, sz)
    end
end

local function SetGradientBar(tex, r1, g1, b1, a1, r2, g2, b2, a2)
    tex:SetColorTexture(1, 1, 1, 1)
    if tex.SetGradient and type(CreateColor) == "function" then
        local ok = pcall(tex.SetGradient, tex, "HORIZONTAL",
            CreateColor(r1, g1, b1, a1),
            CreateColor(r2, g2, b2, a2))
        if ok then return end
    end
    tex:SetColorTexture(r1, g1, b1, a1)
end

local function PlayShimmer()
    if not (mainFrame and mainFrame._vkShimmerAnim) then return end
    mainFrame._vkShimmerAnim:Stop()
    mainFrame._vkShimmer:Show()
    mainFrame._vkShimmerAnim:Play()
end

local function HideAnimated()
    if not mainFrame or not mainFrame:IsShown() then return end
    if mainFrame._vkClosing then return end
    if mainFrame._vkOpenAnim then mainFrame._vkOpenAnim:Stop() end
    if mainFrame._vkCloseAnim then
        mainFrame._vkClosing = true
        mainFrame._vkCloseAnim:Stop()
        mainFrame._vkCloseAnim:Play()
    else
        mainFrame:Hide()
    end
end

local function ShowAnimated()
    if not mainFrame then return end
    mainFrame._vkClosing = false
    if mainFrame._vkCloseAnim then mainFrame._vkCloseAnim:Stop() end
    mainFrame:SetAlpha(0)
    mainFrame:Show()
    if mainFrame._vkOpenAnim then
        mainFrame._vkOpenAnim:Stop()
        mainFrame._vkOpenAnim:Play()
    else
        mainFrame:SetAlpha(1)
    end
    PlayShimmer()
end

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

local function PaintBtnState(b)
    if not b then return end
    local t = CurTheme()
    if b._vkDanger and b._vkHover then
        b:SetBackdropColor(0.32, 0.08, 0.10, 0.98)
        b:SetBackdropBorderColor(0.94, 0.32, 0.34, 1.00)
        if b.ico then b.ico:SetVertexColor(1.00, 0.85, 0.85, 1.00) end
        if b.label then b.label:SetTextColor(1.00, 0.90, 0.90) end
        return
    end
    if b._vkActive then
        b:SetBackdropColor(
            t.btnBg[1] * 0.72 + t.accent[1] * 0.20,
            t.btnBg[2] * 0.72 + t.accent[2] * 0.20,
            t.btnBg[3] * 0.72 + t.accent[3] * 0.20,
            0.98
        )
        b:SetBackdropBorderColor(t.accent[1], t.accent[2], t.accent[3], 0.95)
        if b.label then b.label:SetTextColor(1.00, 0.96, 0.86) end
        if b.ico then b.ico:SetVertexColor(t.accent[1], t.accent[2], t.accent[3], 1.00) end
        if b._vkWithAccent and b.accent then
            b.accent:SetColorTexture(t.accent[1], t.accent[2], t.accent[3], 1.00)
            b.accent:Show()
        elseif b.accent then
            b.accent:Hide()
        end
    elseif b._vkPinned then
        b:SetBackdropColor(
            t.btnBg[1] * 0.78 + t.accent2[1] * 0.16,
            t.btnBg[2] * 0.78 + t.accent2[2] * 0.16,
            t.btnBg[3] * 0.78 + t.accent2[3] * 0.16,
            0.98
        )
        b:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.98)
        if b.label then b.label:SetTextColor(t.accent2[1], t.accent2[2], t.accent2[3]) end
        if b.ico then b.ico:SetVertexColor(t.accent2[1], t.accent2[2], t.accent2[3], 1.00) end
        if b.accent then b.accent:Hide() end
    elseif b._vkHover then
        b:SetBackdropColor(t.btnHover[1], t.btnHover[2], t.btnHover[3], t.btnHover[4])
        b:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.95)
        if b.label then b.label:SetTextColor(0.96, 0.98, 1.00) end
        if b.ico then b.ico:SetVertexColor(t.accent2[1], t.accent2[2], t.accent2[3], 1.00) end
        if b.accent then b.accent:Hide() end
    else
        b:SetBackdropColor(t.btnBg[1], t.btnBg[2], t.btnBg[3], t.btnBg[4])
        b:SetBackdropBorderColor(t.border[1], t.border[2], t.border[3], 0.90)
        if b.label then b.label:SetTextColor(0.84, 0.88, 0.94) end
        if b.ico then b.ico:SetVertexColor(0.76, 0.82, 0.90, 0.95) end
        if b.accent then b.accent:Hide() end
    end
end

-- Snap icon and label coordinates to exact physical screen pixels so every identical row button looks identical
local function LayoutBtnContent(b)
    if not b then return end
    if b.ico and b.label then
        local txt = b.label:GetText() or ""
        if txt == "" then
            b.ico:ClearAllPoints()
            b.ico:SetPoint("CENTER", b, "CENTER", 0, 0)
            b.label:Hide()
        else
            local icoW = SnapPx(b, b._vkIcoSize or 11)
            local gap = SnapPx(b, b._vkIcoGap or 4)
            local tw = b.label:GetStringWidth() or 0
            local btnW = b:GetWidth() or 0
            local totalW = icoW + gap + tw
            local startX = SnapPx(b, math.max(2, (btnW - totalW) * 0.5))
            b.ico:SetSize(icoW, icoW)
            b.ico:ClearAllPoints()
            b.ico:SetPoint("LEFT", b, "LEFT", startX, 0)
            b.label:ClearAllPoints()
            b.label:SetPoint("LEFT", b, "LEFT", SnapPx(b, startX + icoW + gap), 0)
            b.label:Show()
        end
    elseif b.ico then
        local icoW = SnapPx(b, b._vkIcoSize or 11)
        b.ico:SetSize(icoW, icoW)
        b.ico:ClearAllPoints()
        b.ico:SetPoint("CENTER", b, "CENTER", 0, 0)
    elseif b.label then
        b.label:ClearAllPoints()
        b.label:SetPoint("CENTER", b, "CENTER", 0, 0)
    end
end

local function CreateModernBtn(parent, opts)
    opts = opts or {}
    local w = opts.w or 48
    local h = opts.h or 22
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(w, h)
    b:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(b) })
    b._vkDanger = opts.danger and true or false
    b._vkIcoSize = opts.iconSize or 11
    b._vkIcoGap = opts.iconGap or 4
    b._vkWithAccent = opts.withAccent and true or false

    if opts.iconKey and VK.ICONS and VK.ICONS[opts.iconKey] then
        local ico = b:CreateTexture(nil, "OVERLAY")
        ApplyCrispIcon(ico, VK.ICONS[opts.iconKey], b._vkIcoSize, b)
        b.ico = ico
    end

    if opts.text ~= nil then
        local fs = b:CreateFontString(nil, "OVERLAY", opts.font or "GameFontHighlightSmall")
        fs:SetText(opts.text)
        b.label = fs
    end

    local accent = b:CreateTexture(nil, "ARTWORK")
    accent:SetHeight(2)
    accent:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 1, 1)
    accent:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -1, 1)
    accent:Hide()
    b.accent = accent

    LayoutBtnContent(b)
    PaintBtnState(b)

    if opts.onClick then
        b:SetScript("OnClick", opts.onClick)
    end
    b:SetScript("OnEnter", function(self)
        self._vkHover = true
        PaintBtnState(self)
        if opts.tooltip and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            if type(opts.tooltip) == "function" then
                opts.tooltip(self)
            else
                GameTooltip:AddLine(opts.tooltip, 0.92, 0.95, 0.99)
            end
            GameTooltip:Show()
        end
    end)
    b:SetScript("OnLeave", function(self)
        self._vkHover = false
        PaintBtnState(self)
        if opts.tooltip and GameTooltip then
            GameTooltip:Hide()
        end
    end)

    if not opts.skipGlobalThemeList then
        themedBtns[#themedBtns + 1] = b
    end
    return b
end

local function SetBtnText(b, text)
    if not b or not b.label then return end
    b.label:SetText(text)
    LayoutBtnContent(b)
end

local function SetBtnActive(b, active, withAccent)
    if not b then return end
    b._vkActive = active and true or false
    b._vkWithAccent = withAccent and true or false
    PaintBtnState(b)
end

-- Smooth sliding underline bar beneath the 5 Mode tabs
local function GetModeTabX(modeKey)
    for i = 1, #VK.MODES do
        if VK.MODES[i] == modeKey then
            return RAIL + (i - 1) * (MODE_W + MODE_GAP) + 1
        end
    end
    return RAIL + 1
end

local function SlideModeUnderline(modeKey, instant)
    if not (mainFrame and modeSlider and modeSliderDriver) then return end
    local targetX = SnapPx(mainFrame, GetModeTabX(modeKey))
    local t = CurTheme()
    modeSlider:SetColorTexture(t.accent[1], t.accent[2], t.accent[3], 1.0)
    modeSlider:Show()

    if instant or not modeSliderCurX then
        modeSliderDriver:SetScript("OnUpdate", nil)
        modeSliderCurX = targetX
        modeSlider:ClearAllPoints()
        modeSlider:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", targetX, -99)
        return
    end

    local startX = modeSliderCurX
    if math.abs(targetX - startX) < 0.5 then
        modeSliderDriver:SetScript("OnUpdate", nil)
        modeSliderCurX = targetX
        modeSlider:ClearAllPoints()
        modeSlider:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", targetX, -99)
        return
    end

    local elapsed = 0
    local duration = 0.16
    modeSliderDriver:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + (dt or 0)
        local p = math.min(1, elapsed / duration)
        local ease = 1 - ((1 - p) * (1 - p) * (1 - p))
        local cur = SnapPx(mainFrame, startX + (targetX - startX) * ease)
        modeSliderCurX = cur
        modeSlider:ClearAllPoints()
        modeSlider:SetPoint("TOPLEFT", mainFrame, "TOPLEFT", cur, -99)
        if p >= 1 then
            modeSliderCurX = targetX
            self:SetScript("OnUpdate", nil)
        end
    end)
end

local function PulseBadge(badgeBg)
    if not badgeBg then return end
    if not badgeBg._vkPulseAnim then
        local ag = badgeBg:CreateAnimationGroup()
        local a1 = ag:CreateAnimation("Alpha")
        a1:SetFromAlpha(0.55)
        a1:SetToAlpha(1.0)
        a1:SetDuration(0.16)
        a1:SetSmoothing("OUT")
        badgeBg._vkPulseAnim = ag
    end
    badgeBg._vkPulseAnim:Stop()
    badgeBg._vkPulseAnim:Play()
end

local function ItemMatchesCat(cat, filter)
    if filter == "all" then return true end
    if filter == "flask_elixir" then return cat == "flask" or cat == "elixir" end
    return cat == filter
end

local function GetQualityColor(itemId)
    if C_Item and C_Item.GetItemQualityByID then
        local ok, q = pcall(C_Item.GetItemQualityByID, itemId)
        if ok and type(q) == "number" and q > 1 then
            local cols = rawget(_G, "ITEM_QUALITY_COLORS")
            local c = type(cols) == "table" and cols[q]
            if type(c) == "table" and c.r and c.g and c.b then
                local hex = string.format("%02x%02x%02x", math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
                return hex, c.r, c.g, c.b
            end
        end
    end
    return "F1F5F9", 0.30, 0.36, 0.46
end

local function GetClassColorHex(classFile)
    local rcc = rawget(_G, "RAID_CLASS_COLORS")
    local c = type(rcc) == "table" and rcc[classFile]
    if type(c) == "table" and c.r and c.g and c.b then
        return string.format("%02x%02x%02x", math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
    end
    return "E5B842"
end

-- Custom thin scrollbar sync (vertical scroll snapped to physical pixels)
local function UpdateCustomScrollbar()
    if not (scrollFrame and scrollChild and scrollTrack and scrollThumb) then return end
    local visH = scrollFrame:GetHeight() or 0
    local contentH = scrollChild:GetHeight() or 0
    local maxScroll = math.max(0, contentH - visH)
    local curScroll = scrollFrame:GetVerticalScroll() or 0
    if curScroll > maxScroll then
        curScroll = maxScroll
    elseif curScroll < 0 then
        curScroll = 0
    end
    curScroll = SnapPx(scrollFrame, curScroll)
    scrollFrame:SetVerticalScroll(curScroll)

    if maxScroll <= 0.5 or visH <= 1 then
        scrollTrack:Hide()
        return
    end
    scrollTrack:Show()
    local trackH = scrollTrack:GetHeight() or visH
    local thumbH = math.max(26, math.floor(trackH * (visH / contentH)))
    local travel = math.max(0, trackH - thumbH)
    local ratio = (maxScroll > 0) and (curScroll / maxScroll) or 0
    local thumbOffset = SnapPx(scrollTrack, travel * ratio)
    scrollThumb:SetHeight(thumbH)
    scrollThumb:ClearAllPoints()
    scrollThumb:SetPoint("TOP", scrollTrack, "TOP", 0, -thumbOffset)
end

local function PaintScrollbarTheme()
    local t = CurTheme()
    if scrollTrack then
        scrollTrack:SetBackdropColor(t.insetBg[1], t.insetBg[2], t.insetBg[3], 0.85)
    end
    if scrollThumb then
        if scrollThumb._vkDragging or scrollThumb._vkHover then
            scrollThumb:SetBackdropColor(t.accent[1], t.accent[2], t.accent[3], 0.92)
        else
            scrollThumb:SetBackdropColor(t.border[1], t.border[2], t.border[3], 0.90)
        end
    end
end

local function ApplyThemeToRow(r)
    if not r then return end
    local t = CurTheme()
    local edge = CrispEdge(r)
    if r._vkIsAltRow then
        r._vkBaseR, r._vkBaseG, r._vkBaseB = t.rowB[1], t.rowB[2], t.rowB[3]
    else
        r._vkBaseR, r._vkBaseG, r._vkBaseB = t.rowA[1], t.rowA[2], t.rowA[3]
    end
    r:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
    r:SetBackdropColor(r._vkBaseR, r._vkBaseG, r._vkBaseB, 0.95)
    if r._vkHover then
        r:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.95)
    else
        r:SetBackdropBorderColor(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.90)
    end
    if r.detail then
        r.detail:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
        r.detail:SetBackdropColor(t.insetBg[1], t.insetBg[2], t.insetBg[3], 0.97)
        r.detail:SetBackdropBorderColor(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.92)
        if r.detail.altDiv then
            r.detail.altDiv:SetColorTexture(t.accent2[1], t.accent2[2], t.accent2[3], 0.45)
        end
        if r.detail.matDiv then
            r.detail.matDiv:SetColorTexture(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.85)
        end
    end
    if r.altBtn then PaintBtnState(r.altBtn) end
    if r.minusBtn then PaintBtnState(r.minusBtn) end
    if r.plusBtn then PaintBtnState(r.plusBtn) end
    if r.ahBtn then PaintBtnState(r.ahBtn) end
    if r.matsBtn then PaintBtnState(r.matsBtn) end
    if r.woBtn then PaintBtnState(r.woBtn) end
end

local function ApplyThemeToMainFrame()
    if not mainFrame then return end
    local t = CurTheme()
    local edge = CrispEdge(mainFrame)
    mainFrame:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
    mainFrame:SetBackdropColor(t.bg[1], t.bg[2], t.bg[3], t.bg[4])
    mainFrame:SetBackdropBorderColor(t.border[1], t.border[2], t.border[3], 0.95)

    if mainFrame.topGrad then
        SetGradientBar(mainFrame.topGrad,
            t.accent[1], t.accent[2], t.accent[3], 1.0,
            t.accent2[1], t.accent2[2], t.accent2[3], 1.0)
    end
    if mainFrame.header then
        mainFrame.header:SetBackdropColor(t.headerBg[1], t.headerBg[2], t.headerBg[3], 0.98)
    end
    if mainFrame.headerDiv then
        mainFrame.headerDiv:SetColorTexture(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.95)
    end
    if mainFrame.titleFS then
        mainFrame.titleFS:SetText("|cff" .. t.accentHex .. "VialKit|r  |cff64748Bv" .. VK.version .. "|r")
    end
    if mainFrame.profIco then
        mainFrame.profIco:SetVertexColor(t.accent[1], t.accent[2], t.accent[3], 0.95)
    end
    if mainFrame.listCard then
        mainFrame.listCard:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
        mainFrame.listCard:SetBackdropColor(t.cardBg[1], t.cardBg[2], t.cardBg[3], t.cardBg[4])
        mainFrame.listCard:SetBackdropBorderColor(t.border[1], t.border[2], t.border[3], 0.90)
    end
    if mainFrame.colHdr then
        mainFrame.colHdr:SetBackdropColor(t.headerBg[1], t.headerBg[2], t.headerBg[3], 0.98)
    end
    if mainFrame.colDiv then
        mainFrame.colDiv:SetColorTexture(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.95)
    end
    if mainFrame.footer then
        mainFrame.footer:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
        mainFrame.footer:SetBackdropColor(t.headerBg[1], t.headerBg[2], t.headerBg[3], 0.98)
        mainFrame.footer:SetBackdropBorderColor(t.border[1], t.border[2], t.border[3], 0.90)
    end
    if mainFrame.sumStrip then
        mainFrame.sumStrip:SetBackdropColor(t.insetBg[1], t.insetBg[2], t.insetBg[3], 0.96)
    end
    if mainFrame.sumDiv then
        mainFrame.sumDiv:SetColorTexture(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.95)
    end
    if modeSlider then
        modeSlider:SetColorTexture(t.accent[1], t.accent[2], t.accent[3], 1.0)
    end

    for i = 1, #themedBtns do
        local b = themedBtns[i]
        b:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = edge })
        PaintBtnState(b)
    end
    for i = 1, #rowPool do
        ApplyThemeToRow(rowPool[i])
    end
    PaintScrollbarTheme()
end

local function AcquireRow(idx)
    if rowPool[idx] then return rowPool[idx] end
    local r = CreateFrame("Frame", nil, scrollChild, "BackdropTemplate")
    r:SetWidth(ROW_W)
    r:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(r) })
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        self._vkHover = true
        local t = CurTheme()
        self:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.95)
    end)
    r:SetScript("OnLeave", function(self)
        self._vkHover = false
        local t = CurTheme()
        self:SetBackdropBorderColor(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.90)
    end)

    -- Reusable staggered fade-in GPU animation
    local fadeAG = r:CreateAnimationGroup()
    local fadeAlpha = fadeAG:CreateAnimation("Alpha")
    fadeAlpha:SetFromAlpha(0)
    fadeAlpha:SetToAlpha(1)
    fadeAlpha:SetDuration(0.14)
    fadeAlpha:SetSmoothing("OUT")
    fadeAG:SetScript("OnFinished", function()
        r:SetAlpha(1)
    end)
    r._vkFadeAnim = fadeAG
    r._vkFadeAlpha = fadeAlpha

    -- 1px subtle top sheen
    local sheen = r:CreateTexture(nil, "ARTWORK")
    sheen:SetHeight(1)
    sheen:SetPoint("TOPLEFT", r, "TOPLEFT", 1, -1)
    sheen:SetPoint("TOPRIGHT", r, "TOPRIGHT", -1, -1)
    sheen:SetColorTexture(1, 1, 1, 0.04)

    -- Left status accent stripe (3px)
    local stripe = r:CreateTexture(nil, "ARTWORK")
    stripe:SetWidth(3)
    stripe:SetPoint("TOPLEFT", r, "TOPLEFT", 1, -1)
    stripe:SetPoint("BOTTOMLEFT", r, "BOTTOMLEFT", 1, 1)
    stripe:SetColorTexture(0.22, 0.85, 0.46, 0.95)
    r.stripe = stripe

    -- Framed 30x30 item icon (32x32 outer border, quality-tinted)
    local iconFrame = CreateFrame("Frame", nil, r, "BackdropTemplate")
    iconFrame:SetSize(32, 32)
    iconFrame:SetPoint("TOPLEFT", r, "TOPLEFT", 10, -7)
    iconFrame:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(iconFrame) })
    iconFrame:SetBackdropColor(0.02, 0.03, 0.05, 1.0)
    iconFrame:SetBackdropBorderColor(0.28, 0.34, 0.44, 0.90)
    r.iconFrame = iconFrame

    local iconBtn = CreateFrame("Button", nil, iconFrame)
    iconBtn:SetPoint("TOPLEFT", iconFrame, "TOPLEFT", 1, -1)
    iconBtn:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -1, 1)
    local iconTex = iconBtn:CreateTexture(nil, "ARTWORK")
    iconTex:SetAllPoints()
    iconTex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.iconTex = iconTex
    iconBtn:SetScript("OnEnter", function(self)
        r._vkHover = true
        local t = CurTheme()
        r:SetBackdropBorderColor(t.accent2[1], t.accent2[2], t.accent2[3], 0.95)
        if r._vkItemId and GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            pcall(GameTooltip.SetItemByID, GameTooltip, r._vkItemId)
            GameTooltip:Show()
        end
    end)
    iconBtn:SetScript("OnLeave", function()
        r._vkHover = false
        local t = CurTheme()
        r:SetBackdropBorderColor(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.90)
        if GameTooltip then GameTooltip:Hide() end
    end)
    iconBtn:SetScript("OnClick", function()
        if r._vkCanExpand and r._vkSlotKey then
            if expandedKey == r._vkSlotKey then
                expandedKey = nil
                lastAnimatedExpandKey = nil
            else
                expandedKey = r._vkSlotKey
            end
            VK:RefreshMainFrame()
        end
    end)

    local nameFS = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -8)
    nameFS:SetWidth(262)
    nameFS:SetJustifyH("LEFT")
    nameFS:SetWordWrap(false)
    r.nameFS = nameFS

    local noteFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    noteFS:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -25)
    noteFS:SetWidth(262)
    noteFS:SetJustifyH("LEFT")
    noteFS:SetWordWrap(false)
    noteFS:SetTextColor(0.58, 0.66, 0.78)
    r.noteFS = noteFS

    -- Compact Alt selector button (46x18 at x=262..308, crisp bold shuffle icon)
    local altBtn = CreateModernBtn(r, {
        w = 46, h = 18,
        text = VK.L["BTN_ALT"] or "Alt",
        iconKey = "swap", iconSize = 11, iconGap = 3,
        skipGlobalThemeList = true,
    })
    altBtn:SetPoint("TOPLEFT", r, "TOPLEFT", 262, -14)
    altBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    altBtn:SetScript("OnClick", function(_, button)
        if not r._vkSlot then return end
        if button == "RightButton" then
            VK:CycleSlotItem(r._vkSlot)
        else
            if expandedKey == r._vkSlot.key then
                expandedKey = nil
                lastAnimatedExpandKey = nil
            else
                expandedKey = r._vkSlot.key
            end
            VK:RefreshMainFrame()
        end
    end)
    altBtn:SetScript("OnEnter", function(self)
        self._vkHover = true
        PaintBtnState(self)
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
        self._vkHover = false
        PaintBtnState(self)
        if GameTooltip then GameTooltip:Hide() end
    end)
    altBtn:Hide()
    r.altBtn = altBtn

    -- Editable goal stepper: [-] Have/Goal [+] (x=316..412)
    local minusBtn = CreateModernBtn(r, {
        w = 18, h = 18, text = "-",
        skipGlobalThemeList = true,
        onClick = function()
            if not r._vkItemId then return end
            local db = VK:EnsureDB()
            local cur = db.goals[r._vkItemId] or (VK.ITEMS[r._vkItemId] and VK.ITEMS[r._vkItemId].goal) or 5
            db.goals[r._vkItemId] = math.max(1, cur - 1)
            PulseBadge(r.badgeBg)
            VK:RefreshMainFrame()
        end,
    })
    minusBtn:SetPoint("TOPLEFT", r, "TOPLEFT", 316, -14)
    r.minusBtn = minusBtn

    local countFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    countFS:SetPoint("LEFT", minusBtn, "RIGHT", 2, 0)
    countFS:SetWidth(56)
    countFS:SetJustifyH("CENTER")
    r.countFS = countFS

    local plusBtn = CreateModernBtn(r, {
        w = 18, h = 18, text = "+",
        skipGlobalThemeList = true,
        onClick = function()
            if not r._vkItemId then return end
            local db = VK:EnsureDB()
            local cur = db.goals[r._vkItemId] or (VK.ITEMS[r._vkItemId] and VK.ITEMS[r._vkItemId].goal) or 5
            db.goals[r._vkItemId] = math.min(200, cur + 1)
            PulseBadge(r.badgeBg)
            VK:RefreshMainFrame()
        end,
    })
    plusBtn:SetPoint("LEFT", countFS, "RIGHT", 2, 0)
    r.plusBtn = plusBtn

    -- Pill-styled status badge (84x20 at x=418..502)
    local badgeBg = CreateFrame("Frame", nil, r, "BackdropTemplate")
    badgeBg:SetSize(84, 20)
    badgeBg:SetPoint("TOPLEFT", r, "TOPLEFT", 418, -13)
    badgeBg:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(badgeBg) })
    local badgeFS = badgeBg:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    badgeFS:SetPoint("CENTER", 0, 0)
    badgeFS:SetJustifyH("CENTER")
    r.badgeBg = badgeBg
    r.badgeFS = badgeFS

    -- Price readout (x=504..566, width 62; leaves clean 8px gap before woBtn at x=574)
    local priceFS = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    priceFS:SetPoint("TOPLEFT", r, "TOPLEFT", 504, -17)
    priceFS:SetWidth(62)
    priceFS:SetJustifyH("RIGHT")
    r.priceFS = priceFS

    -- Right action buttons anchored flush -8 (x=574..698: 38 + 4 + 48 + 4 + 30 = 124)
    local ahBtn = CreateModernBtn(r, {
        w = 30, h = 22,
        iconKey = "search", iconSize = 13,
        tooltip = VK.L["BTN_SEARCH_ITEM"] or "Search on Auction House",
        skipGlobalThemeList = true,
        onClick = function()
            if r._vkItemId and VK.SearchItemOnAH then
                VK:SearchItemOnAH(r._vkItemId)
            end
        end,
    })
    ahBtn:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -12)
    r.ahBtn = ahBtn

    local matsBtn = CreateModernBtn(r, {
        w = 48, h = 22,
        text = VK.L["BTN_MATS"] or "Mats",
        iconKey = "mats", iconSize = 11, iconGap = 3,
        skipGlobalThemeList = true,
        onClick = function()
            if not r._vkSlotKey then return end
            if expandedKey == r._vkSlotKey then
                expandedKey = nil
                lastAnimatedExpandKey = nil
            else
                expandedKey = r._vkSlotKey
            end
            VK:RefreshMainFrame()
        end,
    })
    matsBtn:SetPoint("RIGHT", ahBtn, "LEFT", -4, 0)
    r.matsBtn = matsBtn

    local woBtn = CreateModernBtn(r, {
        w = 38, h = 22,
        text = VK.L["BTN_ORDER"] or "WO",
        iconKey = "guild", iconSize = 11, iconGap = 3,
        skipGlobalThemeList = true,
    })
    woBtn:SetPoint("RIGHT", matsBtn, "LEFT", -4, 0)
    woBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    woBtn:SetScript("OnClick", function(_, button)
        if not (r._vkInfo and VK.SendWorkOrderToGuildLedger) then return end
        VK:SendWorkOrderToGuildLedger(r._vkInfo, button == "RightButton")
    end)
    woBtn:SetScript("OnEnter", function(self)
        self._vkHover = true
        PaintBtnState(self)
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
        self._vkHover = false
        PaintBtnState(self)
        if GameTooltip then GameTooltip:Hide() end
    end)
    woBtn:Hide()
    r.woBtn = woBtn

    -- Expandable inline alternatives + reagent breakdown inset panel
    local detail = CreateFrame("Frame", nil, r, "BackdropTemplate")
    detail:SetPoint("TOPLEFT", r, "TOPLEFT", 48, -46)
    detail:SetPoint("TOPRIGHT", r, "TOPRIGHT", -8, -46)
    detail:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(detail) })
    detail.altLines = {}
    detail.lines = {}

    local dAG = detail:CreateAnimationGroup()
    local dAlpha = dAG:CreateAnimation("Alpha")
    dAlpha:SetFromAlpha(0)
    dAlpha:SetToAlpha(1)
    dAlpha:SetDuration(0.16)
    dAlpha:SetSmoothing("OUT")
    dAG:SetScript("OnFinished", function()
        detail:SetAlpha(1)
    end)
    detail._vkRevealAnim = dAG

    detail:Hide()
    r.detail = detail

    ApplyThemeToRow(r)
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

    local t = CurTheme()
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
            local xBtn = CreateModernBtn(hdr, {
                w = 20, h = 16,
                iconKey = "close", iconSize = 10, danger = true,
                onClick = function()
                    expandedKey = nil
                    lastAnimatedExpandKey = nil
                    VK:RefreshMainFrame()
                end,
            })
            xBtn:SetPoint("RIGHT", hdr, "RIGHT", -8, 0)
            hdr.closeBtn = xBtn
            local div = hdr:CreateTexture(nil, "ARTWORK")
            div:SetHeight(1)
            div:SetPoint("BOTTOMLEFT", hdr, "BOTTOMLEFT", 6, 0)
            div:SetPoint("BOTTOMRIGHT", hdr, "BOTTOMRIGHT", -6, 0)
            d.altDiv = div
            d.altHdr = hdr
        end
        d.altDiv:SetColorTexture(t.accent2[1], t.accent2[2], t.accent2[3], 0.45)
        d.altHdr:ClearAllPoints()
        d.altHdr:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
        d.altHdr:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
        local stackTag = (slot.stack and slot.stack ~= "") and ("  |cff94A3B8[" .. slot.stack .. "]|r") or ""
        d.altHdr.text:SetText("|cff" .. t.accent2Hex .. (L["LBL_ALTS_HEADER"] or "Alternatives (Pick 1 — Non-Stacking):") .. "|r" .. stackTag)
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
                itemBtn:SetWidth(388)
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
                itemBtn:SetScript("OnClick", function(self)
                    if not (self._vkSlotKey and self._vkAltId) then return end
                    expandedKey = nil
                    lastAnimatedExpandKey = nil
                    if self._vkIsActive then
                        VK:RefreshMainFrame()
                    else
                        VK:SetActiveSlotItem(self._vkSlotKey, self._vkAltId)
                    end
                end)
                lf.itemBtn = itemBtn

                local aIcon = itemBtn:CreateTexture(nil, "ARTWORK")
                aIcon:SetSize(14, 14)
                aIcon:SetPoint("LEFT", itemBtn, "LEFT", 2, 0)
                aIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
                lf.aIcon = aIcon

                local aNameFS = itemBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aNameFS:SetPoint("LEFT", aIcon, "RIGHT", 6, 0)
                aNameFS:SetWidth(362)
                aNameFS:SetJustifyH("LEFT")
                aNameFS:SetWordWrap(false)
                lf.aNameFS = aNameFS

                local aQtyFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aQtyFS:SetPoint("LEFT", 402, 0)
                aQtyFS:SetWidth(60)
                aQtyFS:SetJustifyH("RIGHT")
                lf.aQtyFS = aQtyFS

                local aPriceFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aPriceFS:SetPoint("LEFT", 468, 0)
                aPriceFS:SetWidth(96)
                aPriceFS:SetJustifyH("RIGHT")
                lf.aPriceFS = aPriceFS

                local aUseBtn = CreateModernBtn(lf, {
                    w = 56, h = 16,
                    text = L["BTN_USE"] or "Use",
                    onClick = function(self)
                        if self._vkSlotKey and self._vkAltId then
                            expandedKey = nil
                            lastAnimatedExpandKey = nil
                            VK:SetActiveSlotItem(self._vkSlotKey, self._vkAltId)
                        end
                    end,
                })
                aUseBtn:SetPoint("RIGHT", lf, "RIGHT", -8, 0)
                lf.aUseBtn = aUseBtn

                local aActiveFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                aActiveFS:SetPoint("RIGHT", lf, "RIGHT", -8, 0)
                aActiveFS:SetWidth(56)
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
            local qHex = GetQualityColor(aid)
            local bisTag = (i == 1) and (" |cff38D975(" .. (L["LBL_BIS_TAG"] or "BiS") .. ")|r") or ""
            local shortNote = (aMeta and aMeta.note) and ("  |cff64748B• " .. aMeta.note .. "|r") or ""
            lf.aNameFS:SetText("|cff" .. qHex .. aName .. "|r" .. bisTag .. shortNote)

            local owned = GetOwnedCountSafe(aid)
            lf.aQtyFS:SetText((owned > 0) and ("|cff38D975x" .. owned .. "|r") or "|cff64748Bx0|r")

            local aPrice = VK:GetItemPrice(aid)
            lf.aPriceFS:SetText(aPrice and VK.FormatMoney(aPrice) or "|cff64748B-|r")

            local isActive = (aid == activeId)
            lf.itemBtn._vkSlotKey = slot.key
            lf.itemBtn._vkIsActive = isActive
            if isActive then
                lf.aUseBtn:Hide()
                lf.aActiveFS:SetText("|cff" .. t.accent2Hex .. (L["LBL_ACTIVE"] or "Active") .. "|r")
                lf.aActiveFS:Show()
            else
                lf.aActiveFS:Hide()
                lf.aUseBtn._vkSlotKey = slot.key
                lf.aUseBtn._vkAltId = aid
                SetBtnText(lf.aUseBtn, L["BTN_USE"] or "Use")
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
            local xBtn = CreateModernBtn(hdr, {
                w = 20, h = 16,
                iconKey = "close", iconSize = 10, danger = true,
                onClick = function()
                    expandedKey = nil
                    lastAnimatedExpandKey = nil
                    VK:RefreshMainFrame()
                end,
            })
            xBtn:SetPoint("RIGHT", hdr, "RIGHT", -8, 0)
            hdr.closeBtn = xBtn
            local gBtn = CreateModernBtn(hdr, {
                w = 104, h = 16,
                text = L["BTN_GUILD_ORDER"] or "Guild Order",
                iconKey = "guild", iconSize = 11, iconGap = 4,
                onClick = function()
                    if row._vkInfo and VK.SendWorkOrderToGuildLedger then
                        VK:SendWorkOrderToGuildLedger(row._vkInfo, false)
                    end
                end,
            })
            gBtn:SetPoint("RIGHT", xBtn, "LEFT", -6, 0)
            hdr.guildOrderBtn = gBtn
            local div = hdr:CreateTexture(nil, "ARTWORK")
            div:SetHeight(1)
            div:SetPoint("BOTTOMLEFT", hdr, "BOTTOMLEFT", 6, 0)
            div:SetPoint("BOTTOMRIGHT", hdr, "BOTTOMRIGHT", -6, 0)
            d.matDiv = div
            d.matHdr = hdr
        end
        d.matDiv:SetColorTexture(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.85)
        d.matHdr:ClearAllPoints()
        d.matHdr:SetPoint("TOPLEFT", d, "TOPLEFT", 0, y)
        d.matHdr:SetPoint("TOPRIGHT", d, "TOPRIGHT", 0, y)
        if d.matHdr.closeBtn then
            d.matHdr.closeBtn:SetShown(not hasAlts)
        end
        if d.matHdr.guildOrderBtn then
            d.matHdr.guildOrderBtn:ClearAllPoints()
            if hasAlts then
                d.matHdr.guildOrderBtn:SetPoint("RIGHT", d.matHdr, "RIGHT", -8, 0)
            else
                d.matHdr.guildOrderBtn:SetPoint("RIGHT", d.matHdr.closeBtn, "LEFT", -6, 0)
            end
            SetBtnText(d.matHdr.guildOrderBtn, L["BTN_GUILD_ORDER"] or "Guild Order")
            d.matHdr.guildOrderBtn:SetShown(VK.HasGuildLedgerAPI and VK:HasGuildLedgerAPI() and info.profId ~= nil)
        end
        local profTxt = (info.profId and (VK.profNames[info.profId] or VK.PROF_NAMES_EN[info.profId])) or "-"
        local liveTag = info.isLiveRecipe and " |cff38D975(live)|r" or ""
        local craftTag = info.canProf
            and ("|cff" .. t.accentHex .. (L["LBL_CRAFTABLE"] or "Craftable now:") .. " " .. tostring(info.craftableNow) .. "|r")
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
                nameFS:SetWidth(284)
                nameFS:SetJustifyH("LEFT")
                nameFS:SetWordWrap(false)
                lf.nameFS = nameFS

                local qtyFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                qtyFS:SetPoint("LEFT", 322, 0)
                qtyFS:SetWidth(134)
                qtyFS:SetJustifyH("RIGHT")
                lf.qtyFS = qtyFS

                local pFS = lf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                pFS:SetPoint("LEFT", 464, 0)
                pFS:SetWidth(94)
                pFS:SetJustifyH("RIGHT")
                lf.pFS = pFS

                local sBtn = CreateModernBtn(lf, {
                    w = 28, h = 16,
                    iconKey = "search", iconSize = 11,
                    tooltip = L["BTN_SEARCH_ITEM"] or "Search on Auction House",
                    onClick = function(self)
                        if self._vkMatId and VK.SearchItemOnAH then
                            VK:SearchItemOnAH(self._vkMatId)
                        end
                    end,
                })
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

    if expandedKey == slot.key and lastAnimatedExpandKey ~= expandedKey then
        lastAnimatedExpandKey = expandedKey
        if d._vkRevealAnim then
            d._vkRevealAnim:Stop()
            d:SetAlpha(0)
            d._vkRevealAnim:Play()
        end
    end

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
    f:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(f) })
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

    -- Smooth GPU open & close animations (zero snap on finish)
    local openAG = f:CreateAnimationGroup()
    local oAlpha = openAG:CreateAnimation("Alpha")
    oAlpha:SetFromAlpha(0)
    oAlpha:SetToAlpha(1)
    oAlpha:SetDuration(0.18)
    oAlpha:SetSmoothing("OUT")
    local oScale = openAG:CreateAnimation("Scale")
    oScale:SetOrigin("CENTER", 0, 0)
    oScale:SetScaleFrom(0.97, 0.97)
    oScale:SetScaleTo(1.0, 1.0)
    oScale:SetDuration(0.18)
    oScale:SetSmoothing("OUT")
    openAG:SetScript("OnFinished", function()
        f:SetAlpha(1)
    end)
    f._vkOpenAnim = openAG

    local closeAG = f:CreateAnimationGroup()
    local cAlpha = closeAG:CreateAnimation("Alpha")
    cAlpha:SetFromAlpha(1)
    cAlpha:SetToAlpha(0)
    cAlpha:SetDuration(0.13)
    cAlpha:SetSmoothing("IN")
    local cScale = closeAG:CreateAnimation("Scale")
    cScale:SetOrigin("CENTER", 0, 0)
    cScale:SetScaleFrom(1.0, 1.0)
    cScale:SetScaleTo(0.97, 0.97)
    cScale:SetDuration(0.13)
    cScale:SetSmoothing("IN")
    closeAG:SetScript("OnFinished", function()
        f._vkClosing = false
        f:Hide()
        f:SetAlpha(1)
    end)
    f._vkCloseAnim = closeAG

    -- Top 2px gradient accent bar + clipped shimmer sweep
    local topGradWrap = CreateFrame("Frame", nil, f)
    topGradWrap:SetHeight(2)
    topGradWrap:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    topGradWrap:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    topGradWrap:SetClipsChildren(true)

    local topGrad = topGradWrap:CreateTexture(nil, "ARTWORK")
    topGrad:SetAllPoints()
    f.topGrad = topGrad

    local shimmer = topGradWrap:CreateTexture(nil, "OVERLAY")
    shimmer:SetSize(110, 2)
    shimmer:SetPoint("LEFT", topGradWrap, "LEFT", -110, 0)
    shimmer:SetColorTexture(1, 1, 1, 0.55)
    shimmer:SetBlendMode("ADD")
    shimmer:Hide()
    f._vkShimmer = shimmer

    local shimAG = shimmer:CreateAnimationGroup()
    local shimTrans = shimAG:CreateAnimation("Translation")
    shimTrans:SetOffset(WIN_W + 110, 0)
    shimTrans:SetDuration(0.55)
    shimTrans:SetSmoothing("IN_OUT")
    shimAG:SetScript("OnFinished", function()
        shimmer:Hide()
    end)
    f._vkShimmerAnim = shimAG

    -- Title header strip (height 44)
    local header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -3)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -3)
    header:SetHeight(44)
    header:SetBackdrop({ bgFile = WHITE_TEX })
    f.header = header

    local headerDiv = header:CreateTexture(nil, "ARTWORK")
    headerDiv:SetHeight(1)
    headerDiv:SetPoint("BOTTOMLEFT", header, "BOTTOMLEFT", 0, 0)
    headerDiv:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
    f.headerDiv = headerDiv

    local icon = header:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("LEFT", header, "LEFT", 12, 0)
    icon:SetTexture(ICON_TEX)
    icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    f.titleFS = title

    local closeBtn = CreateModernBtn(header, {
        w = 24, h = 22,
        iconKey = "close", iconSize = 11, danger = true,
        tooltip = L["BTN_CLOSE"] or "Close",
        onClick = function() HideAnimated() end,
    })
    closeBtn:SetPoint("RIGHT", header, "RIGHT", -10, 0)

    local themeBtn = CreateModernBtn(header, {
        w = 24, h = 22,
        iconKey = "theme", iconSize = 13,
        tooltip = function()
            local cur = CurTheme()
            GameTooltip:AddLine("Theme: " .. (cur.name or "Obsidian"), 0.96, 0.80, 0.30)
            GameTooltip:AddLine("Click to cycle: Obsidian • Midnight • Forest", 0.72, 0.78, 0.88)
        end,
    })
    themeBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)
    if themeBtn.ico then
        local tPulse = themeBtn.ico:CreateAnimationGroup()
        local s1 = tPulse:CreateAnimation("Scale")
        s1:SetOrder(1)
        s1:SetOrigin("CENTER", 0, 0)
        s1:SetScaleFrom(1.0, 1.0)
        s1:SetScaleTo(0.78, 0.78)
        s1:SetDuration(0.07)
        s1:SetSmoothing("IN")
        local s2 = tPulse:CreateAnimation("Scale")
        s2:SetOrder(2)
        s2:SetOrigin("CENTER", 0, 0)
        s2:SetScaleFrom(0.78, 0.78)
        s2:SetScaleTo(1.15, 1.15)
        s2:SetDuration(0.08)
        s2:SetSmoothing("OUT")
        local s3 = tPulse:CreateAnimation("Scale")
        s3:SetOrder(3)
        s3:SetOrigin("CENTER", 0, 0)
        s3:SetScaleFrom(1.15, 1.15)
        s3:SetScaleTo(1.0, 1.0)
        s3:SetDuration(0.07)
        s3:SetSmoothing("IN_OUT")
        themeBtn._vkPulseAnim = tPulse
    end
    themeBtn:SetScript("OnClick", function(self)
        local c = VK:EnsureDB()
        c.theme = VK.CycleValue(VK.THEME_ORDER, c.theme or "obsidian")
        if self._vkPulseAnim then
            self._vkPulseAnim:Stop()
            self._vkPulseAnim:Play()
        end
        ApplyThemeToMainFrame()
        PlayShimmer()
        pendingCascade = true
        VK:RefreshMainFrame()
    end)

    -- Alt / Profile switcher buttons
    local clsBtn = CreateModernBtn(header, {
        w = 88, h = 22, text = "CLASS",
        onClick = function()
            local cur = VK.overrideClass or VK.GetPlayerClassFile()
            VK.overrideClass = VK.CycleValue(VK.CLASSES, cur)
            VK.overrideSpec = 1
            expandedKey = nil
            lastAnimatedExpandKey = nil
            pendingCascade = true
            VK:RefreshMainFrame()
        end,
    })
    clsBtn:SetPoint("RIGHT", themeBtn, "LEFT", -8, 0)
    f.clsBtn = clsBtn

    local specBtn = CreateModernBtn(header, {
        w = 104, h = 22, text = "SPEC",
        onClick = function()
            local _, sp = VK:GetEffectiveProfile()
            VK.overrideSpec = (sp % 3) + 1
            expandedKey = nil
            lastAnimatedExpandKey = nil
            pendingCascade = true
            VK:RefreshMainFrame()
        end,
    })
    specBtn:SetPoint("RIGHT", clsBtn, "LEFT", -4, 0)
    f.specBtn = specBtn

    local lvlBtn = CreateModernBtn(header, {
        w = 54, h = 22, text = "Lv 60",
        onClick = function()
            local _, _, _, lv = VK:GetEffectiveProfile()
            local steps = { 10, 20, 30, 40, 50, 60 }
            local nxt = 60
            for i = 1, #steps do
                if steps[i] > lv then nxt = steps[i]; break end
            end
            if lv >= 60 then nxt = 10 end
            VK.overrideLevel = nxt
            expandedKey = nil
            lastAnimatedExpandKey = nil
            pendingCascade = true
            VK:RefreshMainFrame()
        end,
    })
    lvlBtn:SetPoint("RIGHT", specBtn, "LEFT", -4, 0)
    f.lvlBtn = lvlBtn

    local autoBtn = CreateModernBtn(header, {
        w = 58, h = 22,
        text = L["BTN_AUTO"] or "Auto",
        iconKey = "auto", iconSize = 11, iconGap = 4,
    })
    autoBtn:SetPoint("RIGHT", lvlBtn, "LEFT", -4, 0)
    if autoBtn.ico then
        local rotAG = autoBtn.ico:CreateAnimationGroup()
        local rot = rotAG:CreateAnimation("Rotation")
        rot:SetRadians(-6.283185)
        rot:SetDuration(0.32)
        rot:SetSmoothing("OUT")
        autoBtn._vkSpinAnim = rotAG
    end
    autoBtn:SetScript("OnClick", function(self)
        VK.overrideClass = nil
        VK.overrideSpec  = nil
        VK.overrideLevel = nil
        expandedKey = nil
        lastAnimatedExpandKey = nil
        pendingCascade = true
        if self._vkSpinAnim then
            self._vkSpinAnim:Stop()
            self._vkSpinAnim:Play()
        end
        VK:RefreshMainFrame()
    end)

    -- Profession & Readiness info strip (y=-53, unified 12px rail)
    local profIco = f:CreateTexture(nil, "OVERLAY")
    ApplyCrispIcon(profIco, VK.ICONS.craft, 13, f)
    profIco:SetPoint("TOPLEFT", f, "TOPLEFT", RAIL, -54)
    f.profIco = profIco

    local profFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    profFS:SetPoint("LEFT", profIco, "RIGHT", 6, 0)
    profFS:SetJustifyH("LEFT")
    profFS:SetText("")
    f.profFS = profFS

    local readyIco = f:CreateTexture(nil, "OVERLAY")
    ApplyCrispIcon(readyIco, VK.ICONS.check, 13, f)
    readyIco:SetPoint("TOPRIGHT", f, "TOPRIGHT", -RAIL, -54)
    f.readyIco = readyIco

    local readyFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    readyFS:SetPoint("RIGHT", readyIco, "LEFT", -5, 0)
    readyFS:SetJustifyH("RIGHT")
    readyFS:SetText("")
    f.readyFS = readyFS

    -- 5 Edge-to-edge Mode tabs (5 * 140 + 4 * 6 = 724) + shared sliding underline bar
    local modeLabels = {
        leveling = L["MODE_LEVELING"] or "Leveling",
        budget   = L["MODE_BUDGET"] or "Budget",
        prebis   = L["MODE_PREBIS"] or "Pre-BiS",
        raid     = L["MODE_RAID"] or "Raid BiS",
        resist   = L["MODE_RESIST"] or "Resistance",
    }
    local mx = RAIL
    for i = 1, #VK.MODES do
        local mKey = VK.MODES[i]
        local b = CreateModernBtn(f, {
            w = MODE_W, h = 28,
            text = modeLabels[mKey] or mKey,
            withAccent = false,
            onClick = function()
                if VK:EnsureDB().mode == mKey then return end
                VK:EnsureDB().mode = mKey
                expandedKey = nil
                lastAnimatedExpandKey = nil
                pendingCascade = true
                SlideModeUnderline(mKey, false)
                VK:RefreshMainFrame()
            end,
        })
        b:SetPoint("TOPLEFT", f, "TOPLEFT", mx, -74)
        modeButtons[mKey] = b
        mx = mx + MODE_W + MODE_GAP
    end

    modeSliderDriver = CreateFrame("Frame", nil, f)
    modeSlider = f:CreateTexture(nil, "OVERLAY")
    modeSlider:SetSize(MODE_W - 2, 2)
    modeSlider:SetPoint("TOPLEFT", f, "TOPLEFT", GetModeTabX(db.mode), -99)
    modeSliderCurX = GetModeTabX(db.mode)

    -- 7 Edge-to-edge Category filter chips (7 * 100 + 6 * 4 = 724)
    local catLabels = {
        all          = L["CAT_ALL"] or "All",
        flask_elixir = L["CAT_FLASK_ELIXIR"] or "Flask/Elixir",
        potion       = L["CAT_POTION"] or "Potions",
        food         = L["CAT_FOOD"] or "Food/Tea",
        weapon       = L["CAT_WEAPON"] or "Weapon",
        utility      = L["CAT_UTILITY"] or "Utility",
        resist       = L["CAT_RESIST"] or "Resist",
    }
    local cx = RAIL
    for i = 1, #VK.CATS do
        local cKey = VK.CATS[i]
        local b = CreateModernBtn(f, {
            w = 100, h = 22,
            text = catLabels[cKey] or cKey,
            iconKey = CAT_ICON_KEYS[cKey], iconSize = 12, iconGap = 4,
            onClick = function()
                if VK:EnsureDB().cat == cKey then return end
                VK:EnsureDB().cat = cKey
                expandedKey = nil
                lastAnimatedExpandKey = nil
                pendingCascade = true
                VK:RefreshMainFrame()
            end,
        })
        b:SetPoint("TOPLEFT", f, "TOPLEFT", cx, -109)
        catButtons[cKey] = b
        cx = cx + 104
    end

    -- Enclosed List Card (unified 12px rail -> 724px wide)
    local listCard = CreateFrame("Frame", nil, f, "BackdropTemplate")
    listCard:SetPoint("TOPLEFT", f, "TOPLEFT", RAIL, -138)
    listCard:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -RAIL, 76)
    listCard:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(listCard) })
    f.listCard = listCard

    -- Flush Column Header Bar inside List Card
    local colHdr = CreateFrame("Frame", nil, listCard, "BackdropTemplate")
    colHdr:SetPoint("TOPLEFT", listCard, "TOPLEFT", 1, -1)
    colHdr:SetPoint("TOPRIGHT", listCard, "TOPRIGHT", -1, -1)
    colHdr:SetHeight(22)
    colHdr:SetBackdrop({ bgFile = WHITE_TEX })
    f.colHdr = colHdr

    local colDiv = colHdr:CreateTexture(nil, "ARTWORK")
    colDiv:SetHeight(1)
    colDiv:SetPoint("BOTTOMLEFT", colHdr, "BOTTOMLEFT", 0, 0)
    colDiv:SetPoint("BOTTOMRIGHT", colHdr, "BOTTOMRIGHT", 0, 0)
    f.colDiv = colDiv

    local function AddColLabel(text, x, w, align)
        local fs = colHdr:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", colHdr, "LEFT", x, 0)
        fs:SetWidth(w)
        fs:SetJustifyH(align)
        fs:SetTextColor(0.58, 0.65, 0.76)
        fs:SetText(text)
    end
    AddColLabel(L["COL_CONSUMABLE"] or "Consumable", 51, 258, "LEFT")
    AddColLabel(L["COL_STOCK"] or "Have / Goal", 319, 96, "CENTER")
    AddColLabel(L["COL_ACTION"] or "Action", 421, 84, "CENTER")
    AddColLabel(L["COL_AH_UNIT"] or "AH Unit", 507, 62, "RIGHT")
    AddColLabel(L["COL_SEARCH"] or "Actions", 577, 124, "RIGHT")

    -- Clean ScrollFrame (custom thin scrollbar, no legacy brass template)
    local sf = CreateFrame("ScrollFrame", "VialKitScrollFrame", listCard)
    sf:SetPoint("TOPLEFT", listCard, "TOPLEFT", 4, -27)
    sf:SetPoint("BOTTOMRIGHT", listCard, "BOTTOMRIGHT", -13, 4)
    sf:EnableMouseWheel(true)

    local sc = CreateFrame("Frame", nil, sf)
    sc:SetWidth(ROW_W)
    sc:SetHeight(1)
    sf:SetScrollChild(sc)
    scrollFrame = sf
    scrollChild = sc

    -- Modern thin 6px custom scrollbar
    local track = CreateFrame("Frame", nil, listCard, "BackdropTemplate")
    track:SetWidth(6)
    track:SetPoint("TOPRIGHT", listCard, "TOPRIGHT", -4, -27)
    track:SetPoint("BOTTOMRIGHT", listCard, "BOTTOMRIGHT", -4, 4)
    track:SetBackdrop({ bgFile = WHITE_TEX })
    track:EnableMouse(true)
    scrollTrack = track

    local thumb = CreateFrame("Button", nil, track, "BackdropTemplate")
    thumb:SetWidth(6)
    thumb:SetHeight(40)
    thumb:SetPoint("TOP", track, "TOP", 0, 0)
    thumb:SetBackdrop({ bgFile = WHITE_TEX })
    thumb:EnableMouse(true)
    thumb:SetScript("OnEnter", function(self)
        self._vkHover = true
        PaintScrollbarTheme()
    end)
    thumb:SetScript("OnLeave", function(self)
        self._vkHover = false
        PaintScrollbarTheme()
    end)
    thumb:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        self._vkDragging = true
        local _, cy = GetCursorPosition()
        local eff = self:GetEffectiveScale() or 1
        self._vkDragStartY = cy / eff
        self._vkDragStartScroll = sf:GetVerticalScroll() or 0
        PaintScrollbarTheme()
    end)
    thumb:SetScript("OnMouseUp", function(self)
        self._vkDragging = false
        PaintScrollbarTheme()
    end)
    thumb:SetScript("OnUpdate", function(self)
        if not self._vkDragging then return end
        local _, cy = GetCursorPosition()
        local eff = self:GetEffectiveScale() or 1
        local dy = self._vkDragStartY - (cy / eff)
        local visH = sf:GetHeight() or 1
        local contentH = sc:GetHeight() or 1
        local maxScroll = math.max(0, contentH - visH)
        local trackH = track:GetHeight() or visH
        local thumbH = self:GetHeight() or 26
        local travel = math.max(1, trackH - thumbH)
        local newScroll = self._vkDragStartScroll + (dy / travel) * maxScroll
        if newScroll < 0 then newScroll = 0 elseif newScroll > maxScroll then newScroll = maxScroll end
        sf:SetVerticalScroll(SnapPx(sf, newScroll))
        UpdateCustomScrollbar()
    end)
    scrollThumb = thumb

    track:SetScript("OnMouseDown", function(self, btn)
        if btn ~= "LeftButton" then return end
        local _, cy = GetCursorPosition()
        local eff = self:GetEffectiveScale() or 1
        local top = self:GetTop() or 0
        local trackH = self:GetHeight() or 1
        local ratio = math.max(0, math.min(1, (top - (cy / eff)) / trackH))
        local maxScroll = math.max(0, (sc:GetHeight() or 0) - (sf:GetHeight() or 0))
        sf:SetVerticalScroll(SnapPx(sf, ratio * maxScroll))
        UpdateCustomScrollbar()
    end)

    sf:SetScript("OnMouseWheel", function(self, delta)
        local cur = self:GetVerticalScroll() or 0
        local maxScroll = math.max(0, (sc:GetHeight() or 0) - (self:GetHeight() or 0))
        local nxt = cur - delta * 46
        if nxt < 0 then nxt = 0 elseif nxt > maxScroll then nxt = maxScroll end
        self:SetVerticalScroll(SnapPx(self, nxt))
        UpdateCustomScrollbar()
    end)

    -- Flush 2-tier Footer (724px wide, unified 12px rail)
    local footer = CreateFrame("Frame", nil, f, "BackdropTemplate")
    footer:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", RAIL, RAIL)
    footer:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -RAIL, RAIL)
    footer:SetHeight(58)
    footer:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = CrispEdge(footer) })
    f.footer = footer

    local sumStrip = CreateFrame("Frame", nil, footer, "BackdropTemplate")
    sumStrip:SetPoint("TOPLEFT", footer, "TOPLEFT", 1, -1)
    sumStrip:SetPoint("TOPRIGHT", footer, "TOPRIGHT", -1, -1)
    sumStrip:SetHeight(25)
    sumStrip:SetBackdrop({ bgFile = WHITE_TEX })
    f.sumStrip = sumStrip

    local sumDiv = sumStrip:CreateTexture(nil, "ARTWORK")
    sumDiv:SetHeight(1)
    sumDiv:SetPoint("BOTTOMLEFT", sumStrip, "BOTTOMLEFT", 0, 0)
    sumDiv:SetPoint("BOTTOMRIGHT", sumStrip, "BOTTOMRIGHT", 0, 0)
    f.sumDiv = sumDiv

    local sumFS = sumStrip:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sumFS:SetPoint("LEFT", sumStrip, "LEFT", 12, 0)
    sumFS:SetPoint("RIGHT", sumStrip, "RIGHT", -12, 0)
    sumFS:SetJustifyH("LEFT")
    sumFS:SetText("")
    f.sumFS = sumFS

    local ahPip = footer:CreateTexture(nil, "ARTWORK")
    ahPip:SetSize(7, 7)
    ahPip:SetPoint("BOTTOMLEFT", footer, "BOTTOMLEFT", 12, 12)
    ahPip:SetColorTexture(0.39, 0.45, 0.55, 1.0)
    f.ahPip = ahPip

    local ahStatusFS = footer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ahStatusFS:SetPoint("LEFT", ahPip, "RIGHT", 7, 0)
    ahStatusFS:SetJustifyH("LEFT")
    ahStatusFS:SetText("")
    f.ahStatusFS = ahStatusFS

    local searchAllBtn = CreateModernBtn(footer, {
        w = 166, h = 22,
        text = L["BTN_SEARCH_MISSING"] or "Search Missing on AH",
        iconKey = "search", iconSize = 12, iconGap = 5,
        onClick = function()
            if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(false) end
        end,
    })
    searchAllBtn:SetPoint("BOTTOMRIGHT", footer, "BOTTOMRIGHT", -8, 5)

    local searchMatsBtn = CreateModernBtn(footer, {
        w = 156, h = 22,
        text = L["BTN_SEARCH_MATS"] or "Search Missing Mats",
        iconKey = "mats", iconSize = 12, iconGap = 5,
        onClick = function()
            if VK.SearchMissingKitOnAH then VK:SearchMissingKitOnAH(true) end
        end,
    })
    searchMatsBtn:SetPoint("RIGHT", searchAllBtn, "LEFT", -6, 0)

    f:SetScript("OnHide", function(self)
        expandedKey = nil
        lastAnimatedExpandKey = nil
        self._vkClosing = false
        if self._vkOpenAnim then self._vkOpenAnim:Stop() end
        if self._vkCloseAnim then self._vkCloseAnim:Stop() end
        if self._vkShimmerAnim then self._vkShimmerAnim:Stop() end
        if self._vkShimmer then self._vkShimmer:Hide() end
        self:SetAlpha(1)
        if modeSliderDriver then modeSliderDriver:SetScript("OnUpdate", nil) end
        if scrollThumb then scrollThumb._vkDragging = false end
    end)
    f:Hide()
    mainFrame = f
    ApplyThemeToMainFrame()
    SlideModeUnderline(db.mode, true)
    return f
end

function VK:IsMainFrameShown()
    return mainFrame and mainFrame:IsShown() or false
end

function VK:ToggleMainFrame(dockToAH)
    local f = self:InitMainFrame()
    if f:IsShown() and not f._vkClosing then
        HideAnimated()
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
    pendingCascade = true
    SlideModeUnderline(VK:EnsureDB().mode, true)
    self:RefreshMainFrame()
    ShowAnimated()
    UpdateCustomScrollbar()
end

function VK:RefreshMainFrame()
    if not mainFrame then return end
    local db = VK:EnsureDB()
    local L = VK.L or {}
    local t = CurTheme()
    local cf, specIdx, specName, lvl = self:GetEffectiveProfile()

    local clsHex = GetClassColorHex(cf)
    SetBtnText(mainFrame.clsBtn, "|cff" .. clsHex .. cf .. "|r")
    SetBtnText(mainFrame.specBtn, specName)
    SetBtnText(mainFrame.lvlBtn, (L["LBL_LVL_SHORT"] or "Lv") .. " " .. tostring(lvl))
    mainFrame.profFS:SetText(self:GetProfSummaryText())

    for k, btn in pairs(modeButtons) do
        SetBtnActive(btn, db.mode == k, false)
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

    local doCascade = pendingCascade
    pendingCascade = false
    local rowGap = SnapPx(mainFrame, 5)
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
                r._vkIsAltRow = (shownIdx % 2 == 0)

                if r._vkIsAltRow then
                    r._vkBaseR, r._vkBaseG, r._vkBaseB = t.rowB[1], t.rowB[2], t.rowB[3]
                else
                    r._vkBaseR, r._vkBaseG, r._vkBaseB = t.rowA[1], t.rowA[2], t.rowA[3]
                end
                r:SetBackdropColor(r._vkBaseR, r._vkBaseG, r._vkBaseB, 0.95)
                r:SetBackdropBorderColor(t.borderSoft[1], t.borderSoft[2], t.borderSoft[3], 0.90)

                local st = ACTION_STYLES[info.action] or ACTION_STYLES.BUY
                r.stripe:SetColorTexture(st.stripe[1], st.stripe[2], st.stripe[3], 0.96)
                r.badgeBg:SetBackdropColor(st.bg[1], st.bg[2], st.bg[3], st.bg[4])
                r.badgeBg:SetBackdropBorderColor(st.border[1], st.border[2], st.border[3], st.border[4])

                r.iconTex:SetTexture(VK.GetItemIconSafe(info.itemId))
                local nm = VK.GetItemNameSafe(info.itemId) or info.meta.note or ("Item #" .. info.itemId)
                local qHex, qr, qg, qb = GetQualityColor(info.itemId)
                r.iconFrame:SetBackdropBorderColor(qr, qg, qb, 0.92)
                r.nameFS:SetText("|cff" .. qHex .. nm .. "|r |cff64748B(" .. (L["LBL_LVL_SHORT"] or "Lv") .. (info.meta.minLvl or 1) .. ")|r")

                local textW = hasAlts and 210 or 262
                r.nameFS:SetWidth(textW)
                r.noteFS:SetWidth(textW)

                if hasAlts then
                    for j = 1, #slot.alts do
                        VK.GetItemNameSafe(slot.alts[j])
                    end
                    local pinned = (expandedKey == slot.key) or (activeId ~= slot.alts[1])
                    r.altBtn._vkPinned = pinned
                    SetBtnText(r.altBtn, L["BTN_ALT"] or "Alt")
                    PaintBtnState(r.altBtn)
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

                SetBtnText(r.matsBtn, L["BTN_MATS"] or "Mats")
                r.matsBtn:SetShown(hasMats)
                if r.woBtn then
                    local showWO = (VK.HasGuildLedgerAPI and VK:HasGuildLedgerAPI() and info.profId ~= nil)
                    SetBtnText(r.woBtn, L["BTN_ORDER"] or "WO")
                    r.woBtn:ClearAllPoints()
                    if hasMats then
                        r.woBtn:SetPoint("RIGHT", r.matsBtn, "LEFT", -4, 0)
                    else
                        r.woBtn:SetPoint("RIGHT", r.ahBtn, "LEFT", -4, 0)
                    end
                    r.woBtn:SetShown(showWO)
                end

                local rowH = SnapPx(mainFrame, RenderRowDetail(r, info, slot))
                r:SetHeight(rowH)
                r:ClearAllPoints()
                r:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -SnapPx(mainFrame, y))
                r:Show()

                if doCascade and shownIdx <= 10 and r._vkFadeAnim and r._vkFadeAlpha then
                    r._vkFadeAnim:Stop()
                    r._vkFadeAlpha:SetStartDelay((shownIdx - 1) * 0.016)
                    r:SetAlpha(0)
                    r._vkFadeAnim:Play()
                else
                    if r._vkFadeAnim then r._vkFadeAnim:Stop() end
                    r:SetAlpha(1)
                end

                y = SnapPx(mainFrame, y + rowH + rowGap)
            end
        end
    end
    if scrollChild then
        scrollChild:SetHeight(math.max(1, y))
    end
    UpdateCustomScrollbar()

    local allReady = (totalCount > 0 and readyCount >= totalCount)
    local rCol = allReady and "38D975" or "FBBF24"
    mainFrame.readyFS:SetText(string.format("|cff%s%d / %d %s|r", rCol, readyCount, totalCount, L["LBL_READY_COUNT"] or "Ready"))
    if mainFrame.readyIco then
        if allReady then
            mainFrame.readyIco:SetVertexColor(0.22, 0.85, 0.46, 1.0)
        else
            mainFrame.readyIco:SetVertexColor(0.96, 0.72, 0.16, 1.0)
        end
    end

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
