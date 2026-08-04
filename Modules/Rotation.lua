local addonName, ns = ...
local Rotation = {}
ns.Rotation = Rotation

-- Midnight (11.0.7) a renomme GetQuestsForPlayerByMapID -> GetQuestsOnMap.
local GetQuestsOnMap = C_TaskQuest.GetQuestsOnMap or C_TaskQuest.GetQuestsForPlayerByMapID

-- Trouve la zone active + le timer de bascule.
--  1) scan des POI du continent, match par nom contre ns.DATA.zones (auto-decouverte,
--     pas besoin de connaitre l'ID du POI portail a l'avance)
--  2) fallback : la zone connue qui a des WQ actives est la zone active
--  3) dernier recours : on est physiquement dans une zone connue
function Rotation:Resolve()
    local data, state = ns.DATA, ns.state
    state.activeMapID, state.flipSeconds, state.flipExpiry = nil, nil, nil

    -- Deux entrees par zone : le nom renvoye par l'API (traduit dans la langue
    -- du client, donc le seul qui puisse matcher le POI) et la chaine en dur
    -- de ns.DATA.zones en repli, au cas ou l'API ne reponde pas encore.
    local nameToMap = {}
    for mapID, z in pairs(data.zones) do
        nameToMap[ns:ZoneName(mapID)] = mapID
        if z.name then nameToMap[z.name] = mapID end
    end

    -- 1) POI du continent
    local pois = C_AreaPoiInfo.GetAreaPOIForMap(data.continentMapID) or {}
    for _, poiID in ipairs(pois) do
        local info = C_AreaPoiInfo.GetAreaPOIInfo(data.continentMapID, poiID)
        if info and info.name then
            for zoneName, mapID in pairs(nameToMap) do
                if info.name:find(zoneName, 1, true) then
                    state.activeMapID = mapID
                    state.flipSeconds = C_AreaPoiInfo.GetAreaPOISecondsLeft(poiID)
                    state.flipExpiry = state.flipSeconds and (GetTime() + state.flipSeconds) or nil
                    return
                end
            end
            if ns.debug then
                print("|cff66ccffNalWatch|r POI continent non matche:", poiID, info.name)
            end
        end
    end

    -- 2) fallback WQ
    if GetQuestsOnMap then
        for mapID in pairs(data.zones) do
            local wq = GetQuestsOnMap(mapID)
            if wq and #wq > 0 then
                state.activeMapID = mapID
                return
            end
        end
    end

    -- 3) fallback position
    local here = C_Map.GetBestMapForUnit("player")
    if here and data.zones[here] then
        state.activeMapID = here
    end
end

ns:On("AREA_POIS_UPDATED", function() ns:RequestRefresh() end)
