local addonName, ns = ...
local L = ns.L

local PREFIX = "|cffc77dffNalWatch|r: "

local panel = CreateFrame("Frame")
panel.name = "NalWatch"

-- =========================================================================
-- Commandes
-- Une cle de traduction par commande : une commande ajoutee dans une version
-- future reste affichee (en anglais) pour les langues pas encore mises a
-- jour, au lieu de disparaitre de la liste.
-- =========================================================================
local SLASH_COMMANDS = {
    { cmd = "help",    key = "SLASH_CMD_HELP" },
    { cmd = "options", key = "SLASH_CMD_OPTIONS" },
    { cmd = "refresh", key = "SLASH_CMD_REFRESH" },
    { cmd = "welcome", key = "SLASH_CMD_WELCOME" },
    { cmd = "lang",    key = "SLASH_CMD_LANG" },
    { cmd = "default", key = "SLASH_CMD_DEFAULT" },
    { cmd = "version", key = "SLASH_CMD_VERSION" },
}

-- Alias actifs quelle que soit la langue. `default` est la commande de
-- secours, celle qu'on tape justement quand on a force une langue qu'on ne
-- sait plus lire : on accepte ses variantes les plus probables.
-- `auto` etait la commande de la v1.1.0, elle reste valide.
local BASE_ALIASES = {
    defaut = "default",
    reset  = "default",
    auto   = "default",
}

-- Raccourcis historiques de la v1.1.0, documentes sur la page CurseForge.
local LEGACY_LANG = { en = "enUS", fr = "frFR" }

-- ---- applique la langue choisie partout ----
local function setLanguage(pref)
    NalWatchDB = NalWatchDB or {}
    NalWatchDB.locale = pref
    ns:ApplyLocale(ns:ResolveLocale(pref))
    ns:SetupSlashLocalization()
    if ns.RefreshOptionsTexts then ns:RefreshOptionsTexts() end
    ns:RequestRefresh()
end

-- Retrouve un code de langue installe sans tenir compte de la casse :
-- personne ne tape "enUS" avec la bonne casse du premier coup.
local function findLocale(code)
    if not code or code == "" then return nil end
    local lower = code:lower()
    for c in pairs(ns.locales) do
        if c:lower() == lower then return c end
    end
end

-- =========================================================================
-- Widgets
-- =========================================================================
local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("NalWatch")

-- ---- langue ----
local langLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
langLabel:SetPoint("TOPLEFT", 16, -52)

local langDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
langDesc:SetPoint("TOPLEFT", langLabel, "BOTTOMLEFT", 0, -6)
langDesc:SetJustifyH("LEFT")

-- Selecteur : API Blizzard_Menu (11.0+), l'ancien UIDropDownMenu ayant ete
-- retire. Le libelle du bouton est deduit de l'entree radio cochee.
-- Un menu deroulant plutot qu'une liste de boutons : le panneau ne s'allonge
-- plus a chaque langue ajoutee.
local langDropdown = CreateFrame("DropdownButton", nil, panel, "WowStyle1DropdownTemplate")
langDropdown:SetPoint("TOPLEFT", langDesc, "BOTTOMLEFT", 0, -10)
langDropdown:SetSize(220, 30)

local function isLangSelected(key)
    return ((NalWatchDB and NalWatchDB.locale) or "auto") == key
end

langDropdown:SetupMenu(function(_, rootDescription)
    rootDescription:CreateRadio(L.OPT_AUTO, isLangSelected, setLanguage, "auto")
    -- Construite depuis les fichiers installes : une langue deposee dans
    -- lang\ apparait ici toute seule.
    for _, entry in ipairs(ns:GetAvailableLocales()) do
        rootDescription:CreateRadio(ns:GetLocaleLabel(entry.data),
            isLangSelected, setLanguage, entry.code)
    end
end)

-- ---- rafraichissement ----
local refreshBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
refreshBtn:SetSize(170, 24)
refreshBtn:SetPoint("TOPLEFT", langDropdown, "BOTTOMLEFT", 0, -28)
refreshBtn:SetScript("OnClick", function() ns:RequestRefresh() end)

local refreshDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
refreshDesc:SetPoint("LEFT", refreshBtn, "RIGHT", 10, 0)

-- ---- credits ----
local creditsLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
creditsLabel:SetPoint("TOPLEFT", refreshBtn, "BOTTOMLEFT", 0, -28)

local creditsText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
creditsText:SetPoint("TOPLEFT", creditsLabel, "BOTTOMLEFT", 0, -8)
creditsText:SetJustifyH("LEFT")
creditsText:SetSpacing(4)
creditsText:SetWidth(420)

-- ---- remerciements traducteurs ----
local thanksTitle = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
thanksTitle:SetPoint("TOPLEFT", creditsText, "BOTTOMLEFT", 0, -24)
thanksTitle:SetTextColor(1, 0.82, 0, 1)

local thanksList = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
thanksList:SetPoint("TOPLEFT", thanksTitle, "BOTTOMLEFT", 0, -10)
thanksList:SetJustifyH("LEFT")
thanksList:SetSpacing(4)

local translateHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
translateHint:SetPoint("TOPLEFT", thanksList, "BOTTOMLEFT", 0, -14)
translateHint:SetJustifyH("LEFT")
translateHint:SetWidth(420)

-- =========================================================================
-- (re)localise les libelles
-- =========================================================================
function ns:RefreshOptionsTexts()
    langLabel:SetText(L.OPT_LANGUAGE)
    langDesc:SetText(L.OPT_LANG_DESC)
    refreshBtn:SetText(L.OPT_REFRESH)
    refreshDesc:SetText(L.OPT_REFRESH_DESC)
    creditsLabel:SetText(L.OPT_CREDITS)

    -- Pas de ligne "Traduction" ici : la section remerciements juste en
    -- dessous liste deja chaque langue avec son traducteur.
    creditsText:SetText(string.format(
        "|cffffffff%s|r  |cff00dbff%s|r\n|cffffffff%s|r  |cff00dbff%s|r",
        L.OPT_AUTHOR,  "Kroosstii",
        L.OPT_VERSION, ns.VERSION or "?"))

    -- Liste construite depuis les fichiers de langue installes : un nouveau
    -- traducteur y apparait sans une ligne de code a modifier.
    thanksTitle:SetText(L.OPT_LANG_THANKS)
    local lines = {}
    for _, entry in ipairs(ns:GetAvailableLocales()) do
        lines[#lines + 1] = string.format("|cffffffff%s|r  -  |cff00dbff%s|r",
            entry.data.name or entry.code, entry.data.translator or "?")
    end
    thanksList:SetText(table.concat(lines, "\n"))
    translateHint:SetText(L.OPT_TRANSLATE_ME)

    -- Le libelle du bouton vient de l'entree radio cochee : on regenere pour
    -- qu'il suive la langue. Differe d'une frame, parce qu'on peut arriver
    -- ici depuis le callback du menu lui-meme.
    if langDropdown.GenerateMenu then
        C_Timer.After(0, function() langDropdown:GenerateMenu() end)
    end
end

panel:SetScript("OnShow", function() ns:RefreshOptionsTexts() end)

-- ---- enregistrement (API Settings moderne, fallback ancien) ----
local function openOptions()
    if Settings and Settings.OpenToCategory and ns._settingsCat then
        Settings.OpenToCategory(ns._settingsCat:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(panel)
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end
ns.OpenOptions = openOptions

ns:On("PLAYER_LOGIN", function()
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local cat = Settings.RegisterCanvasLayoutCategory(panel, "NalWatch")
        Settings.RegisterAddOnCategory(cat)
        ns._settingsCat = cat
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
    ns:RefreshOptionsTexts()
end)

-- =========================================================================
-- Alias de commandes localisables
-- Un fichier de langue peut declarer un champ `slash` (voir lang\README.md).
-- Les commandes anglaises restent canoniques et toujours actives : la page
-- de l'addon et les guides ecrits en anglais restent justes.
-- =========================================================================
local commandAliases = {}   -- alias tape -> commande canonique
local aliasDisplay   = {}   -- commande -> alias, pour l'affichage de l'aide

local function buildCommandAliases()
    wipe(commandAliases)
    wipe(aliasDisplay)
    for alias, canonical in pairs(BASE_ALIASES) do
        commandAliases[alias] = canonical
    end

    local loc  = ns.locales[ns.activeLocale]
    local defs = loc and loc.slash and loc.slash.commands
    if type(defs) ~= "table" then return end

    for canonical, aliases in pairs(defs) do
        if type(aliases) == "table" then
            for _, alias in ipairs(aliases) do
                if type(alias) == "string" and alias ~= "" then
                    alias = alias:lower()
                    -- Un alias ne peut jamais masquer une commande canonique :
                    -- impossible de casser /nw refresh depuis une traduction.
                    local isCanonical = false
                    for _, entry in ipairs(SLASH_COMMANDS) do
                        if entry.cmd == alias then isCanonical = true end
                    end
                    if not isCanonical then
                        commandAliases[alias] = canonical
                        aliasDisplay[canonical] = aliasDisplay[canonical] or {}
                        table.insert(aliasDisplay[canonical], alias)
                    end
                end
            end
        end
    end
end

-- Prefixes localises (/veille, /guardia...). /nw et /nalwatch restent
-- toujours actifs : ils occupent les slots 1 et 2.
local function registerSlashPrefixes()
    local loc      = ns.locales[ns.activeLocale]
    local prefixes = loc and loc.slash and loc.slash.prefix
    if type(prefixes) ~= "table" then return end

    local slot = 2
    for _, prefix in ipairs(prefixes) do
        if type(prefix) == "string" and prefix:sub(1, 1) == "/" and #prefix > 1 then
            slot = slot + 1
            _G["SLASH_NALWATCH" .. slot] = prefix:lower()
        end
    end
end

-- Appele depuis Core\Locale.lua (ADDON_LOADED) et a chaque changement de langue.
function ns:SetupSlashLocalization()
    buildCommandAliases()
    registerSlashPrefixes()
end

-- =========================================================================
-- Slash commands
-- =========================================================================
local function printHelp()
    print(L.SLASH_HELP_TITLE)
    -- Pas d'alignement par espaces : la fenetre de chat utilise une police
    -- proportionnelle, compter les caracteres n'aligne rien. C'est la couleur
    -- qui separe la commande de sa description.
    for _, entry in ipairs(SLASH_COMMANDS) do
        local line = string.format("|cffffd100/nw %s|r  |cffaaaaaa%s|r",
            entry.cmd, L[entry.key] or "")
        local alt = aliasDisplay[entry.cmd]
        if alt then
            line = line .. string.format("  |cff888888(/nw %s)|r",
                table.concat(alt, ", /nw "))
        end
        print(line)
    end
end

SLASH_NALWATCH1 = "/nalwatch"
SLASH_NALWATCH2 = "/nw"

SlashCmdList["NALWATCH"] = function(msg)
    local cmd, arg = strsplit(" ", strtrim(msg or ""), 2)
    cmd = (cmd or ""):lower()
    arg = arg and strtrim(arg) or nil
    cmd = commandAliases[cmd] or cmd

    if cmd == "" or cmd == "options" then
        openOptions()

    elseif cmd == "help" then
        printHelp()

    elseif cmd == "refresh" then
        ns:RequestRefresh()
        print(PREFIX .. L.SLASH_REFRESH_DONE)

    elseif cmd == "welcome" then
        if ns.ShowWelcome then ns:ShowWelcome() end

    elseif cmd == "default" then
        setLanguage("auto")
        -- Confirmation dans la langue du CLIENT : c'est la commande qu'on
        -- tape quand on ne sait plus lire l'interface.
        print(PREFIX .. ns:ClientString("SLASH_DEFAULT_DONE"))

    elseif cmd == "version" then
        print(PREFIX .. L.SLASH_VERSION .. " " .. (ns.VERSION or "?"))

    elseif cmd == "lang" then
        local code = findLocale(arg)
        if code then
            setLanguage(code)
            print(PREFIX .. L.SLASH_LANG_DONE .. " " .. ns:GetLocaleLabel(ns.locales[code]))
        else
            local codes = {}
            for _, entry in ipairs(ns:GetAvailableLocales()) do
                codes[#codes + 1] = entry.code
            end
            print(PREFIX .. L.SLASH_LANG_LIST .. " " .. table.concat(codes, ", "))
        end

    elseif LEGACY_LANG[cmd] then
        setLanguage(LEGACY_LANG[cmd])

    else
        print(PREFIX .. L.SLASH_UNKNOWN)
    end
end
