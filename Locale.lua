local addonName, ns = ...

-- Systeme de localisation minimal.
-- Chaque fichier de langue appelle ns:RegisterLocale("xxYY", { CLE = "texte" }).
-- ns.L est reconstruit = base enUS (prioritaire/complete) + surcouche de la
-- langue choisie, donc toute cle manquante retombe sur l'anglais.

ns.locales = {}
-- Cle manquante -> renvoie le nom de la cle au lieu de nil, pour ne JAMAIS
-- planter sur une traduction incomplete ou un fichier de langue desynchronise.
ns.L = setmetatable({}, { __index = function(_, k) return k end })

function ns:RegisterLocale(code, tbl)
    ns.locales[code] = tbl
end

-- resout une preference ("auto" / "enUS" / "frFR" / ...) en code reel dispo
function ns:ResolveLocale(pref)
    if pref == nil or pref == "auto" then
        local g = GetLocale()
        return ns.locales[g] and g or "enUS"
    end
    return ns.locales[pref] and pref or "enUS"
end

-- (re)construit ns.L en mutant la table en place (les references restent valides)
function ns:ApplyLocale(code)
    local base = ns.locales.enUS or {}
    local over = (code and ns.locales[code]) or {}
    wipe(ns.L)
    for k, v in pairs(base) do ns.L[k] = v end
    for k, v in pairs(over) do ns.L[k] = v end
    ns.activeLocale = (code and ns.locales[code]) and code or "enUS"
end
