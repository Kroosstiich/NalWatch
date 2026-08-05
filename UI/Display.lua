local addonName, ns = ...
local L = ns.L

local LDB     = LibStub("LibDataBroker-1.1", true)
local LDBIcon = LibStub("LibDBIcon-1.0", true)

local ORB = "Interface\\Icons\\Spell_Arcane_Arcane04"

local C = {
    title  = "ffc77dff",
    header = "ffffcc66",
    accent = "ff9a6cff",
    value  = "ffffffff",
    timer  = "ff66ccff",
    up     = "ff40ff40",
    dead   = "ff808080",
    muted  = "ff909090",
    target = "ffffd100",
}

local ICON = {
    zone  = "Interface\\Icons\\INV_Misc_Map_01",
    quest = "Interface\\GossipFrame\\AvailableQuestIcon",
    rare  = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull",
    coin  = "Interface\\Icons\\INV_Misc_Coin_01",
    achv  = "Interface\\Icons\\Achievement_General",
}

local HEADER_ICON = 26
local ROW_H       = 24
local HEADER_H    = 34
local SECTION_GAP = 10
local PAD_TOP     = 50
local PAD_BOTTOM  = 18

local function clr(code, s) return "|c" .. code .. (s or "") .. "|r" end
local function tex(path, size) size = size or 14; return "|T" .. path .. ":" .. size .. ":" .. size .. "|t " end

local function classColor(class, name)
    name = name or "?"
    local col = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    if col and col.colorStr then return "|c" .. col.colorStr .. name .. "|r" end
    return name
end

local function fmt(sec)
    if not sec or sec <= 0 then return "--" end
    if sec >= 86400 then
        return floor(sec / 86400) .. (L.UNIT_DAY or "d") .. " "
            .. floor((sec % 86400) / 3600) .. (L.UNIT_HOUR or "h")
    elseif sec >= 3600 then
        return floor(sec / 3600) .. (L.UNIT_HOUR or "h") .. " "
            .. string.format("%02d", floor((sec % 3600) / 60))
    end
    -- sous l'heure : M:SS, defile a la seconde
    return floor(sec / 60) .. ":" .. string.format("%02d", floor(sec % 60))
end

-- Actions au clic
local function trackQuest(questID)
    if questID and C_SuperTrack and C_SuperTrack.SetSuperTrackedQuestID then
        C_SuperTrack.SetSuperTrackedQuestID(questID)
    end
end

local function waypointVignette(guid)
    local mapID = ns.state.activeMapID or C_Map.GetBestMapForUnit("player")
    if not (guid and mapID and C_VignetteInfo and C_VignetteInfo.GetVignettePosition) then return end
    local pos = C_VignetteInfo.GetVignettePosition(guid, mapID)
    if not pos then return end
    local x, y = pos.x, pos.y
    if pos.GetXY then x, y = pos:GetXY() end
    if x and y and C_Map.SetUserWaypoint and UiMapPoint then
        C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID, x, y))
        if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
            C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
    end
end

local function trackAchievement(id)
    if C_ContentTracking and C_ContentTracking.StartTracking and Enum and Enum.ContentTrackingType then
        pcall(C_ContentTracking.StartTracking, Enum.ContentTrackingType.Achievement, id)
    elseif AddTrackedAchievement then
        AddTrackedAchievement(id)
    end
end

local function openAchievementDetail(id)
    if OpenAchievementFrameToAchievement then OpenAchievementFrameToAchievement(id) end
end

-- =========================================================================
-- Broker + icone minimap (orbe)
-- =========================================================================
local broker
if LDB then
    broker = LDB:NewDataObject("NalWatch", {
        type = "data source",
        text = "NalWatch",
        icon = ORB,
    })
end

-- =========================================================================
-- Panneau
-- =========================================================================
local panel = CreateFrame("Frame", "NalWatchPanel", UIParent, "BackdropTemplate")
panel:SetSize(360, 200)
panel:SetPoint("CENTER")
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetMovable(true); panel:EnableMouse(true); panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart", panel.StartMoving)
panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
panel:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 22,
    insets = { left = 6, right = 6, top = 6, bottom = 6 },
})
panel:SetBackdropColor(0.07, 0.04, 0.11, 0.96)
panel:SetBackdropBorderColor(0.55, 0.40, 0.85, 1)
panel:Hide()

local titleIcon = panel:CreateTexture(nil, "OVERLAY")
titleIcon:SetSize(22, 22)
titleIcon:SetPoint("TOP", -52, -10)
titleIcon:SetTexture(ORB)
titleIcon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("LEFT", titleIcon, "RIGHT", 6, 0)
title:SetText(clr(C.title, "NalWatch"))

local divider = panel:CreateTexture(nil, "ARTWORK")
divider:SetColorTexture(0.5, 0.35, 0.8, 0.45)
divider:SetPoint("TOPLEFT", 16, -38)
divider:SetPoint("TOPRIGHT", -16, -38)
divider:SetHeight(1)

local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
close:SetPoint("TOPRIGHT", -4, -4)

-- =========================================================================
-- Pool de lignes (cliquables)
-- =========================================================================
local rows = {}
local function getRow(i)
    local r = rows[i]
    if not r then
        r = CreateFrame("Frame", nil, panel)
        r.hl = r:CreateTexture(nil, "BACKGROUND")
        r.hl:SetAllPoints()
        r.hl:SetColorTexture(0.6, 0.4, 0.9, 0.13)
        r.hl:Hide()
        r.icon = r:CreateTexture(nil, "ARTWORK")
        r.icon:SetPoint("LEFT", 0, 0)
        r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        r.left = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        r.left:SetJustifyH("LEFT"); r.left:SetJustifyV("MIDDLE")
        r.right = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        r.right:SetJustifyH("RIGHT"); r.right:SetJustifyV("MIDDLE")
        r.right:SetPoint("RIGHT", -2, 0)
        r:SetScript("OnEnter", function(self) if self.onClick then self.hl:Show() end end)
        r:SetScript("OnLeave", function(self) self.hl:Hide() end)
        r:SetScript("OnMouseUp", function(self, btn) if self.onClick then self.onClick(btn) end end)
        rows[i] = r
    end
    return r
end

local render  -- forward declaration (les onClick l'utilisent)

local function buildEntries()
    local s = ns.state
    local E = {}
    local function head(icon, text, onClick, right)
        E[#E + 1] = { kind = "header", icon = icon, text = text, onClick = onClick, right = right }
    end
    local function row(l, rr, onClick, timer)
        E[#E + 1] = { kind = "item", left = l, right = rr, onClick = onClick, timer = timer }
    end

    local zone = s.activeMapID and ns.DATA.zones[s.activeMapID]

    -- Zone active (+ bascule en timer vivant)
    head(ICON.zone, L.ZONE_ACTIVE)
    row(zone and ns:ZoneName(s.activeMapID) or L.NONE, "", nil,
        s.flipExpiry and { expiry = s.flipExpiry, prefix = L.FLIP .. " " } or nil)

    -- Quetes et expeditions (liste unique, avec marqueur si donnees en cache)
    head(ICON.quest, L.QUEST_EXPE, nil, ns.state.questsCached and clr(C.muted, L.CACHED) or nil)
    if #s.expeditions > 0 then
        for _, e in ipairs(s.expeditions) do
            local label = e.name or "?"
            if e.target and e.target > 0 then
                local ic = e.rewardIcon and tex(e.rewardIcon, 13) or ""
                label = clr(C.target, label) .. "  " .. ic .. clr(C.accent, "+" .. e.target)
            end
            local qid = e.questID
            row(label, "", qid and function() trackQuest(qid) end or nil,
                e.expiry and { expiry = e.expiry, prefix = "" } or nil)
        end
    else
        row(clr(C.muted, L.NONE_ACTIVE), "")
    end

    -- Rares
    if #s.rares > 0 then
        head(ICON.rare, L.RARES)
        for _, r in ipairs(s.rares) do
            local n = r.isDead and clr(C.dead, r.name or "?") or (r.name or "?")
            local guid = r.guid
            row(n, r.isDead and clr(C.dead, L.DEAD) or clr(C.up, L.UP),
                (guid and not r.isDead) and function() waypointVignette(guid) end or nil)
        end
    end

    -- Monnaie : repliee par defaut (perso connecte + total), bouton +/- pour deplier
    local c = ns.Currency:Get()
    local canToggle = c and not c.accountWide
    local expanded = NalWatchDB and NalWatchDB.currencyExpanded
    local indicator = canToggle and clr(C.muted, expanded and "[-]" or "[+]") or nil
    -- Nom de la monnaie : celui de l'API, jamais une traduction.
    -- C'est un nom propre du jeu, que le joueur lit deja dans son onglet
    -- monnaie ; et dans ce panneau il cotoie des noms de quetes, de rares et
    -- de hauts faits qui viennent tous de l'API, donc tous dans la langue du
    -- client. Le traduire en ferait la seule exception au milieu des autres,
    -- et un renommage cote Blizzard rendrait la traduction fausse.
    local curName = (c and c.name) or L.CURRENCY
    head((c and c.icon) or ICON.coin, curName,
        canToggle and function()
            NalWatchDB.currencyExpanded = not NalWatchDB.currencyExpanded
            render()
        end or nil,
        indicator)
    if c then
        if c.accountWide then
            row(L.ACCOUNT_SHARED, clr(C.value, c.cap and (c.char .. "/" .. c.cap) or tostring(c.char)))
        else
            for _, ch in ipairs(c.characters or {}) do
                if expanded or ch.isCurrent then
                    local nm = classColor(ch.class, ch.name)
                    if ch.isCurrent then nm = nm .. clr(C.muted, "  *") end
                    row(nm, tostring(ch.qty or 0))
                end
            end
            row(clr(C.accent, L.TOTAL_ACCOUNT), clr(C.value, tostring(c.account or 0)))
        end
        if c.cap then row(L.THIS_WEEK, tostring(c.thisWeek or 0)) end
    else
        row(clr(C.muted, L.UNAVAILABLE), "")
    end

    -- Hauts faits : repliable (comme la monnaie), non termines, tries alpha.
    -- Clic gauche = suivre, clic droit = ouvrir en detail.
    local achs = zone and ns.Achievements:GetForZone(zone.key) or {}
    local todo = {}
    for _, a in ipairs(achs) do if not a.completed then todo[#todo + 1] = a end end
    local achExp = NalWatchDB and NalWatchDB.achExpanded
    local achInd = (#achs > 0) and clr(C.muted, achExp and "[-]" or "[+]") or nil
    head(ICON.achv, L.ACHIEVEMENTS, (#achs > 0) and function()
        NalWatchDB.achExpanded = not NalWatchDB.achExpanded
        render()
    end or nil, achInd)
    if #achs == 0 then
        row(clr(C.muted, L.ACH_FILL), "")
    elseif #todo == 0 then
        row(clr(C.up, L.ACH_ALL_DONE), "")
    elseif not achExp then
        row(clr(C.muted, string.format(L.ACH_REMAINING, #todo)), "")
    else
        for _, a in ipairs(todo) do
            local id = a.id
            row(a.name, (a.need and a.need > 0) and (a.have .. "/" .. a.need) or "--",
                id and function(btn)
                    if btn == "RightButton" then openAchievementDetail(id)
                    else trackAchievement(id) end
                end or nil)
        end
    end

    row(clr(C.muted, L.CLICK_HINT), "")
    return E
end

local function setTimerCell(r, now)
    r.right:SetText(clr(C.timer, (r.timerPrefix or "") .. fmt(r.expiry - now)))
end

local function layout(E)
    for _, r in ipairs(rows) do r:Hide() end
    local now = GetTime()
    local y = -PAD_TOP
    for i, e in ipairs(E) do
        if e.kind == "header" and i > 1 then y = y - SECTION_GAP end
        local r = getRow(i)
        local h = (e.kind == "header") and HEADER_H or ROW_H
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", panel, "TOPLEFT", 16, y)
        r:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -16, y)
        r:SetHeight(h)
        r.onClick = e.onClick
        r:EnableMouse(e.onClick ~= nil)
        r.expiry = e.timer and e.timer.expiry or nil
        r.timerPrefix = e.timer and e.timer.prefix or nil

        if e.kind == "header" then
            r.icon:Show()
            r.icon:SetTexture(e.icon)
            r.icon:SetSize(HEADER_ICON, HEADER_ICON)
            r.left:ClearAllPoints()
            r.left:SetPoint("LEFT", r.icon, "RIGHT", 8, 0)
            r.left:SetPoint("RIGHT", r, "RIGHT", -24, 0)
            r.left:SetFontObject("GameFontNormalLarge")
            r.left:SetText(clr(C.header, e.text))
            r.right:SetText(e.right or "")
        else
            r.icon:Hide()
            r.left:ClearAllPoints()
            r.left:SetPoint("LEFT", 6, 0)
            r.left:SetPoint("RIGHT", r, "RIGHT", -70, 0)
            r.left:SetFontObject("GameFontHighlight")
            r.left:SetText(e.left)
            if r.expiry then setTimerCell(r, now) else r.right:SetText(e.right or "") end
        end
        r:Show()
        y = y - h
    end
    panel:SetHeight(-y + PAD_BOTTOM)
end

render = function() layout(buildEntries()) end
panel:SetScript("OnShow", render)
ns.TogglePanel = function() if panel:IsShown() then panel:Hide() else render(); panel:Show() end end

-- Timers vivants : on rafraichit uniquement les cellules timer ~2x/s
panel:SetScript("OnUpdate", function(self, elapsed)
    self._t = (self._t or 0) + elapsed
    if self._t < 0.2 then return end
    self._t = 0
    local now = GetTime()
    for _, r in ipairs(rows) do
        if r.expiry and r:IsShown() then setTimerCell(r, now) end
    end
end)

-- =========================================================================
-- Interactions de l'icone
-- =========================================================================
if broker then
    function broker.OnClick(self, button)
        if button == "LeftButton" then
            ns.TogglePanel()
        elseif button == "RightButton" and ns.OpenOptions then
            ns.OpenOptions()
        end
    end

    function broker.OnEnter(self)
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:SetPoint("TOPLEFT", self, "BOTTOMLEFT")
        local s = ns.state
        local zone = s.activeMapID and ns.DATA.zones[s.activeMapID]
        GameTooltip:AddLine(clr(C.title, "NalWatch"))
        GameTooltip:AddLine(
            (zone and ns:ZoneName(s.activeMapID) or L.TT_NO_ZONE)
            .. (s.flipSeconds and (" - " .. L.FLIP .. " " .. fmt(s.flipSeconds)) or ""), 1, 1, 1)
        GameTooltip:AddLine(L.TT_CLICK, .6, .6, .6)
        GameTooltip:AddLine(L.TT_RIGHT, .6, .6, .6)
        GameTooltip:Show()
    end

    function broker.OnLeave(self) GameTooltip:Hide() end
end

-- =========================================================================
-- Refresh
-- =========================================================================
local function refresh()
    if broker then
        local s = ns.state
        local zone = s.activeMapID and ns.DATA.zones[s.activeMapID]
        broker.text = string.format("%s . %s",
            zone and ns:ZoneName(s.activeMapID) or "-", fmt(s.flipSeconds))
    end
    if panel:IsShown() then render() end
end
ns:Register(refresh)

ns:On("PLAYER_LOGIN", function()
    NalWatchDB = NalWatchDB or {}
    NalWatchDB.minimap = NalWatchDB.minimap or {}
    if LDBIcon and broker then
        LDBIcon:Register("NalWatch", broker, NalWatchDB.minimap)
    end
    ns:RequestRefresh()
end)
