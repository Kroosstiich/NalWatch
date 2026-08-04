local addonName, ns = ...

-- =========================================================================
-- LOCALISATION
--
-- Les langues vivent dans lang\<code>.lua et s'enregistrent elles-memes
-- dans ns.locales (voir lang\README.md).
--
-- Ajouter une langue = deposer un fichier + une ligne dans le .toc.
-- Aucune modification de ce fichier n'est necessaire.
--
-- Toute cle absente d'une traduction retombe automatiquement sur
-- l'anglais, cle par cle : une traduction partielle ou pas a jour ne
-- casse jamais l'addon et n'affiche jamais de libelle vide.
-- =========================================================================

ns.locales = ns.locales or {}

-- Cle inconnue des DEUX langues -> renvoie le nom de la cle au lieu de nil.
-- Filet de securite : un oubli s'affiche comme "MA_CLE" a l'ecran, ce qui se
-- voit tout de suite, plutot que de planter une concatenation.
ns.L = setmetatable({}, { __index = function(_, k) return k end })

-- Reconstruit ns.L en mutant la table EN PLACE : les modules qui ont fait
-- `local L = ns.L` a leur chargement gardent une reference valide.
-- Base enUS (complete par definition) + surcouche de la langue demandee :
-- c'est ce qui produit le repli par cle.
function ns:ApplyLocale(code)
    local base = ns.locales.enUS and ns.locales.enUS.strings
    local over = code and ns.locales[code] and ns.locales[code].strings

    wipe(ns.L)
    if base then
        for k, v in pairs(base) do ns.L[k] = v end
    end
    if over and over ~= base then
        for k, v in pairs(over) do ns.L[k] = v end
    end

    ns.activeLocale = (code and ns.locales[code]) and code or "enUS"
end

-- Resout une preference ("auto" / "enUS" / "frFR" / ...) en code reellement
-- installe. Une langue desinstallee retombe sur l'anglais.
function ns:ResolveLocale(pref)
    if pref == nil or pref == "auto" then
        local g = GetLocale()
        return ns.locales[g] and g or "enUS"
    end
    return ns.locales[pref] and pref or "enUS"
end

-- Liste des langues installees, triee pour le selecteur des options.
function ns:GetAvailableLocales()
    local list = {}
    for code, data in pairs(ns.locales) do
        list[#list + 1] = { code = code, data = data }
    end
    table.sort(list, function(a, b)
        local oa, ob = a.data.order or 999, b.data.order or 999
        if oa ~= ob then return oa < ob end
        return a.code < b.code
    end)
    return list
end

-- Libelle d'une langue : endonyme + nom latin en repli.
-- Sur un client FR ou EN, "한국어" s'affiche en carres vides faute de police ;
-- le suffixe latin garantit que l'entree reste identifiable.
function ns:GetLocaleLabel(data)
    if not data then return "?" end
    if data.latinName and data.latinName ~= data.name then
        return (data.name or "?") .. " (" .. data.latinName .. ")"
    end
    return data.name or "?"
end

-- Renvoie une chaine dans la langue du CLIENT, quelle que soit la langue
-- forcee dans l'addon. Sert a /nw default : c'est la commande de secours,
-- celle qu'on tape justement quand on a force une langue qu'on ne sait plus
-- lire. Confirmer dans la langue vers laquelle on rebascule est la seule
-- chose surement utile.
function ns:ClientString(key)
    local loc = ns.locales[GetLocale()] or ns.locales.enUS
    local s = loc and loc.strings and loc.strings[key]
    return s or ns.L[key] or ""
end

-- Amorcage. ADDON_LOADED plutot que la fin du dernier fichier de langue :
-- l'event ne se declenche qu'une fois TOUS les fichiers du .toc executes,
-- donc une langue ajoutee en derniere ligne est prise en compte comme les
-- autres. Les SavedVariables sont deja disponibles a ce moment-la.
ns:On("ADDON_LOADED", function(name)
    if name ~= addonName then return end
    NalWatchDB = NalWatchDB or {}
    ns:ApplyLocale(ns:ResolveLocale(NalWatchDB.locale))
    if ns.SetupSlashLocalization then ns:SetupSlashLocalization() end
end)
