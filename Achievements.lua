local addonName, ns = ...
local Achievements = {}
ns.Achievements = Achievements

-- Renvoie la liste des hauts faits d'une zone avec leur etat.
-- zoneKey : "naigtal" / "val" (cle de ns.DATA.zones).
-- Pas d'API "hauts faits d'une carte" cote Blizzard : on travaille a partir
-- d'une table d'IDs (ns.DATA.achievements[zoneKey]).
function Achievements:GetForZone(zoneKey)
    local out = {}
    local ids = zoneKey and ns.DATA.achievements[zoneKey]
    if not ids then return out end

    for _, id in ipairs(ids) do
        local _, name, _, completed = GetAchievementInfo(id)
        if name then
            local num = GetAchievementNumCriteria(id) or 0
            local done = 0
            for i = 1, num do
                local _, _, critDone = GetAchievementCriteriaInfo(id, i)
                if critDone then done = done + 1 end
            end
            out[#out + 1] = {
                id        = id,
                name      = name,
                completed = completed,
                have      = done,
                need      = num,
            }
        end
    end
    table.sort(out, function(a, b) return (a.name or "") < (b.name or "") end)
    return out
end
