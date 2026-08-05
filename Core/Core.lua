local addonName, ns = ...

-- =========================================================================
-- Donnees confirmees en jeu. Remplir Val quand il entre en rotation :
-- dump C_Map.GetBestMapForUnit("player") une fois pose dans Val.
-- =========================================================================
ns.DATA = {
    continentMapID = 2405,   -- carte parent, ou s'affiche le portail rotatif
    -- L'ID suffit : le nom affiche vient de C_CurrencyInfo.GetCurrencyInfo,
    -- deja traduit dans la langue du client. Rien a traduire a la main, et
    -- un renommage cote Blizzard est suivi tout seul.
    currencyID     = 3405,   -- "Decoration de terrain" / "Field Accolade"
    zones = {
        -- `name` n'est qu'un REPLI : le nom reellement utilise vient de
        -- l'API (voir ns:ZoneName plus bas), qui le renvoie deja dans la
        -- langue du client.
        [2600] = { key = "naigtal", name = "Naigtal" },
        [2599] = { key = "val",     name = "Val" },
    },
    -- Hauts faits par zone : remplir avec les achievementID.
    -- (Wowhead, ou shift-clic d'un haut fait pour coller son lien dans le chat
    --  et lire achievement:ID.)
    achievements = {
        -- propres a Naigtal + mixtes (disponibles dans les deux zones)
        naigtal = { 62919, 63385, 62904, 62883, 62882,
                    62909, 63348, 62887, 63384, 63383, 62905 },
        -- propres a Val + mixtes
        val     = { 62917, 63386, 63349, 62903, 62881, 62880,
                    62909, 63348, 62887, 63384, 63383, 62905 },
    },
    -- Quetes a ne jamais afficher (doublons de rares, boss, etc.).
    -- Mettre [questID] = true (l'ID se lit via le dump des quetes en zone).
    questBlacklist = {
        -- [12345] = true,
    },
}

ns.debug = false  -- mettre a true pour logguer les POI continent non matches

-- Nom d'une zone suivie, dans la langue du CLIENT.
-- Le jeu renvoie deja les noms de carte traduits, et c'est le seul nom qui
-- puisse correspondre au nom du POI continent renvoye par ce meme client.
-- Comparer contre une chaine en dur ne marche que sur un client anglais ou
-- francais : sur un client allemand, coreen ou russe, plus aucune zone n'est
-- detectee et l'addon n'affiche plus rien.
-- La chaine de ns.DATA.zones ne sert donc que de repli si l'API se tait.
function ns:ZoneName(mapID)
    if not mapID then return "?" end
    local info = C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    local z = ns.DATA.zones[mapID]
    return (info and info.name) or (z and z.name) or "?"
end

-- Version (lue depuis le .toc) pour la fenetre de bienvenue / changelog
ns.VERSION = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(addonName, "Version"))
    or (GetAddOnMetadata and GetAddOnMetadata(addonName, "Version")) or "?"

-- =========================================================================
-- Etat courant, partage entre les modules
-- =========================================================================
ns.state = {
    activeMapID = nil,   -- uiMapID de la zone active (ex. 2600)
    flipSeconds = nil,   -- secondes avant bascule (nil si non expose)
    flipExpiry  = nil,   -- timestamp absolu de bascule (pour timer temps reel)
    expeditions = {},    -- quetes mondiales = evenements chronometres
    quests      = {},    -- autres quetes de zone (journalieres / hebdo)
    rares       = {},    -- { { name, isDead, atlas, id, guid }, ... }
}

-- =========================================================================
-- Bus interne : les modules d'affichage s'abonnent, le refresh les notifie
-- =========================================================================
ns.callbacks = {}
function ns:Register(fn) self.callbacks[#self.callbacks + 1] = fn end
function ns:Fire()
    for _, fn in ipairs(self.callbacks) do pcall(fn) end
end

-- =========================================================================
-- Frame d'events unique + dispatcher (plusieurs handlers par event possibles)
-- =========================================================================
local f = CreateFrame("Frame")
ns.frame = f
local handlers = {}

function ns:On(event, fn)
    if not handlers[event] then
        handlers[event] = {}
        f:RegisterEvent(event)  -- RegisterEvent est idempotent
    end
    local list = handlers[event]
    list[#list + 1] = fn
end

f:SetScript("OnEvent", function(_, event, ...)
    local list = handlers[event]
    if not list then return end
    for _, fn in ipairs(list) do pcall(fn, ...) end
end)

-- =========================================================================
-- Refresh maitre, throttle (les events vignette/POI spamment)
-- =========================================================================
local pending = false
function ns:RequestRefresh()
    if pending then return end
    pending = true
    C_Timer.After(0.5, function()
        pending = false
        local ok, err = pcall(function()
            ns.Rotation:Resolve()                       -- -> activeMapID + flipSeconds
            if ns.state.activeMapID then
                ns.Collectors:ScanAll(ns.state.activeMapID)
            end
        end)
        if not ok and ns.debug then
            print("|cff66ccffNalWatch|r refresh error:", err)
        end
        ns:Fire()
    end)
end

ns:On("PLAYER_ENTERING_WORLD", function() ns:RequestRefresh() end)
ns:On("ZONE_CHANGED_NEW_AREA", function() ns:RequestRefresh() end)

-- La langue est resolue plus tot, sur ADDON_LOADED (voir Core\Locale.lua) :
-- a ce moment-la tous les fichiers du .toc sont executes, donc toutes les
-- langues installees sont enregistrees, et les SavedVariables sont lues.
