local addonName, ns = ...
local Collectors = {}
ns.Collectors = Collectors

local TARGET_CID = ns.DATA.currencyID  -- 3405

-- Midnight (11.0.7) a renomme GetQuestsForPlayerByMapID -> GetQuestsOnMap.
local GetQuestsOnMap = C_TaskQuest.GetQuestsOnMap or C_TaskQuest.GetQuestsForPlayerByMapID

local function questCurrencyReward(questID, cid)
    local getNum  = GetNumQuestLogRewardCurrencies
    local getInfo = GetQuestLogRewardCurrencyInfo
    if not (getNum and getInfo) then return nil end
    local n = getNum(questID) or 0
    for i = 1, n do
        local _, texture, qty, rcid = getInfo(i, questID)
        if rcid == cid then return qty, texture end
    end
end

-- Entree mise en cache : expiry stockee en HEURE SERVEUR (persiste entre
-- sessions / reloads, contrairement a GetTime).
local function buildEntry(id)
    C_TaskQuest.RequestPreloadRewardData(id)
    local sec = C_TaskQuest.GetQuestTimeLeftSeconds(id)
    local tgtQty, tgtIcon = questCurrencyReward(id, TARGET_CID)
    return {
        name         = C_QuestLog.GetTitleForQuestID(id),
        questID      = id,
        target       = tgtQty,
        rewardIcon   = tgtIcon,
        serverExpiry = (sec and sec > 0) and (GetServerTime() + sec) or nil,
    }
end

-- Transforme la liste cache en entrees d'affichage : recalcule un expiry local
-- (GetTime, pour le tick fluide) depuis l'heure serveur, et retire les expirees.
local function materialize(list, out)
    local nowS, nowT = GetServerTime(), GetTime()
    for _, e in ipairs(list) do
        local rem = e.serverExpiry and (e.serverExpiry - nowS) or nil
        if (not e.serverExpiry) or (rem and rem > 0) then
            out[#out + 1] = {
                name       = e.name,
                questID    = e.questID,
                target     = e.target,
                rewardIcon = e.rewardIcon,
                expiry     = rem and (nowT + rem) or nil,
            }
        end
    end
end

local function prunePersisted(mapID)
    local cached = NalWatchDB.questCache[mapID]
    if not cached then return end
    local nowS, kept = GetServerTime(), {}
    for _, e in ipairs(cached) do
        if (not e.serverExpiry) or e.serverExpiry > nowS then kept[#kept + 1] = e end
    end
    NalWatchDB.questCache[mapID] = kept
end

-- Quetes et expeditions. En zone (ou carte ouverte) on lit en direct et on met
-- en cache persistant ; hors zone, le client n'a plus les donnees, on sert le
-- cache (timers toujours justes via l'heure serveur).
local function scanTaskQuests(mapID, out, rareNames)
    wipe(out)
    ns.state.questsCached = false
    if not mapID then return end
    NalWatchDB = NalWatchDB or {}
    NalWatchDB.questCache = NalWatchDB.questCache or {}

    local bl = ns.DATA.questBlacklist or {}
    local fresh = {}
    if GetQuestsOnMap then
        for _, q in ipairs(GetQuestsOnMap(mapID) or {}) do
            local id = q.questID or q.questId
            if id and not bl[id] then
                local name = C_QuestLog.GetTitleForQuestID(id)
                if not (name and rareNames and rareNames[name]) then
                    fresh[#fresh + 1] = buildEntry(id)
                end
            end
        end
    end

    if #fresh > 0 then
        NalWatchDB.questCache[mapID] = fresh         -- derniere vue valide (persistee)
        materialize(fresh, out)
    else
        prunePersisted(mapID)
        local cached = NalWatchDB.questCache[mapID]
        if cached then
            materialize(cached, out)
            ns.state.questsCached = (#out > 0)
        end
    end

    -- tri : timer le plus long en haut, le plus court en bas ; sans timer en dernier
    table.sort(out, function(a, b)
        local ae, be = a.expiry, b.expiry
        if ae and be then return ae > be end
        if ae then return true end
        if be then return false end
        return (a.name or "") < (b.name or "")
    end)
end

-- Rares = vignettes, filtrees sur la zone (impossible a tracker hors zone).
local function scanRares(mapID, out)
    wipe(out)
    if not mapID then return end
    local inZone = (C_Map.GetBestMapForUnit("player") == mapID)
    local getPos = C_VignetteInfo and C_VignetteInfo.GetVignettePosition
    for _, guid in ipairs(C_VignetteInfo.GetVignettes() or {}) do
        local onZoneMap = getPos and (getPos(guid, mapID) ~= nil)
        if onZoneMap or inZone then
            local v = C_VignetteInfo.GetVignetteInfo(guid)
            if v then
                out[#out + 1] = {
                    name   = v.name,
                    isDead = v.isDead,
                    atlas  = v.atlasName,
                    id     = v.vignetteID,
                    guid   = guid,
                }
            end
        end
    end
end

function Collectors:ScanAll(mapID)
    local s = ns.state
    scanRares(mapID, s.rares)
    local rareNames = {}
    for _, r in ipairs(s.rares) do
        if r.name then rareNames[r.name] = true end
    end
    scanTaskQuests(mapID, s.expeditions, rareNames)
end

ns:On("VIGNETTES_UPDATED", function() ns:RequestRefresh() end)
ns:On("VIGNETTE_MINIMAP_UPDATED", function() ns:RequestRefresh() end)
ns:On("QUEST_LOG_UPDATE", function() ns:RequestRefresh() end)

-- Amorcage en zone : a l'arrivee les donnees ne sont pas chargees instantanement.
-- On relance quelques fois (borne) jusqu'a ce qu'elles arrivent, sans dependre
-- de l'ouverture de la carte.
local warmTries = 0
local function warmUp()
    if warmTries <= 0 then return end
    warmTries = warmTries - 1
    local mapID = ns.state.activeMapID
    if mapID and C_Map.GetBestMapForUnit("player") == mapID then
        local loaded = GetQuestsOnMap and (#(GetQuestsOnMap(mapID) or {}) > 0)
        ns:RequestRefresh()
        if not loaded then C_Timer.After(2, warmUp) end
    end
end
local function startWarmUp() warmTries = 6; C_Timer.After(1, warmUp) end
ns:On("ZONE_CHANGED_NEW_AREA", startWarmUp)
ns:On("PLAYER_ENTERING_WORLD", startWarmUp)

-- Carte : refresh UNIQUEMENT quand la carte affichee est une zone suivie.
ns:On("PLAYER_LOGIN", function()
    if not WorldMapFrame then return end
    local function mapIsTracked()
        local id = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
        return id and ns.DATA.zones[id] ~= nil
    end
    WorldMapFrame:HookScript("OnShow", function()
        if mapIsTracked() then ns:RequestRefresh() end
    end)
    if WorldMapFrame.OnMapChanged then
        hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
            if mapIsTracked() then ns:RequestRefresh() end
        end)
    end
end)
