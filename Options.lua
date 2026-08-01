local addonName, ns = ...

local panel = CreateFrame("Frame")
panel.name = "NalWatch"

-- ---- applique la langue choisie partout ----
local function setLanguage(pref)
    NalWatchDB = NalWatchDB or {}
    NalWatchDB.locale = pref
    ns:ApplyLocale(ns:ResolveLocale(pref))
    if ns.RefreshOptionsTexts then ns:RefreshOptionsTexts() end
    ns:RequestRefresh()
end

-- ---- widgets ----
local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
title:SetPoint("TOPLEFT", 16, -16)
title:SetText("NalWatch")

local langLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
langLabel:SetPoint("TOPLEFT", 16, -52)

local LANGS = { { "auto", "OPT_AUTO" }, { "enUS", "English" }, { "frFR", "Français" } }
local langButtons = {}
local prev
for i, def in ipairs(LANGS) do
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(150, 22)
    if prev then b:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -6)
    else b:SetPoint("TOPLEFT", langLabel, "BOTTOMLEFT", 0, -8) end
    b.code = def[1]; b.lkey = def[2]
    b:SetScript("OnClick", function() setLanguage(def[1]) end)
    langButtons[i] = b
    prev = b
end

local refreshBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
refreshBtn:SetSize(170, 24)
refreshBtn:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -24)
refreshBtn:SetScript("OnClick", function() ns:RequestRefresh() end)

local refreshDesc = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
refreshDesc:SetPoint("LEFT", refreshBtn, "RIGHT", 10, 0)

local creditsLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
creditsLabel:SetPoint("TOPLEFT", refreshBtn, "BOTTOMLEFT", 0, -28)

local creditsText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
creditsText:SetPoint("TOPLEFT", creditsLabel, "BOTTOMLEFT", 0, -8)
creditsText:SetJustifyH("LEFT")
creditsText:SetWidth(420)

-- ---- (re)localise les libelles + surligne la langue active ----
function ns:RefreshOptionsTexts()
    local L = ns.L
    langLabel:SetText(L.OPT_LANGUAGE or "Language")
    local pref = (NalWatchDB and NalWatchDB.locale) or "auto"
    for _, b in ipairs(langButtons) do
        local txt = (b.lkey == "OPT_AUTO") and (L.OPT_AUTO or "Auto") or b.lkey
        b:SetText(txt)
        if b.code == pref then
            b:LockHighlight()
        else
            b:UnlockHighlight()
        end
    end
    refreshBtn:SetText(L.OPT_REFRESH or "Refresh now")
    refreshDesc:SetText(L.OPT_REFRESH_DESC or "")
    creditsLabel:SetText(L.OPT_CREDITS or "Credits")
    creditsText:SetText(L.OPT_CREDITS_TEXT or "")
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

-- ---- slash commands ----
SLASH_NALWATCH1 = "/nalwatch"
SLASH_NALWATCH2 = "/nw"
SlashCmdList["NALWATCH"] = function(msg)
    msg = (msg or ""):lower():gsub("%s+", "")
    if msg == "refresh" then
        ns:RequestRefresh()
        print("|cffc77dffNalWatch|r: refresh")
    elseif msg == "welcome" and ns.ShowWelcome then
        ns:ShowWelcome()
    elseif msg == "en" then setLanguage("enUS")
    elseif msg == "fr" then setLanguage("frFR")
    elseif msg == "auto" then setLanguage("auto")
    else
        openOptions()
    end
end
