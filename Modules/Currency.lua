local addonName, ns = ...
local Currency = {}
ns.Currency = Currency

local CID = ns.DATA.currencyID  -- 3405

-- Enregistre le perso courant dans les SavedVariables (nom, montant, classe).
local function record(info)
    if not info or info.isAccountWide then return end  -- pool partage -> pas de tally
    NalWatchDB = NalWatchDB or {}
    NalWatchDB.currency = NalWatchDB.currency or {}
    NalWatchDB.currency[UnitGUID("player")] = {
        name  = UnitName("player") or "?",
        qty   = info.quantity or 0,
        class = select(2, UnitClass("player")),
    }
end

-- Construit la liste par personnage + le total compte.
-- Union : tally SavedVariables + API Warband + perso courant (live), keye par
-- personnage pour eviter tout double comptage.
local function buildAccount(curGUID, curQty)
    local byKey = {}

    if NalWatchDB and NalWatchDB.currency then
        for guid, rec in pairs(NalWatchDB.currency) do
            byKey[guid] = { name = rec.name or "?", qty = rec.qty or 0, class = rec.class }
        end
    end

    local fetch = C_CurrencyInfo.FetchCurrencyDataFromAccountCharacters
    if fetch then
        local list = fetch(CID)
        if list then
            for i, e in ipairs(list) do
                local key = e.characterGUID or e.guid or e.name or ("api" .. i)
                local prev = byKey[key]
                byKey[key] = {
                    name  = (prev and prev.name) or e.characterName or e.name or "?",
                    qty   = e.quantity or e.amount or 0,
                    class = (prev and prev.class) or e.className,
                }
            end
        end
    end

    if curGUID then
        local cur = byKey[curGUID] or {}
        cur.name  = UnitName("player") or cur.name or "?"
        cur.qty   = curQty or 0
        cur.class = select(2, UnitClass("player")) or cur.class
        byKey[curGUID] = cur
    end

    local arr, total = {}, 0
    for guid, rec in pairs(byKey) do
        rec.isCurrent = (guid == curGUID)
        arr[#arr + 1] = rec
        total = total + (rec.qty or 0)
    end
    table.sort(arr, function(a, b)
        if a.isCurrent ~= b.isCurrent then return a.isCurrent end  -- perso courant en tete
        return (a.qty or 0) > (b.qty or 0)
    end)
    return arr, total
end

function Currency:Get()
    local info = C_CurrencyInfo.GetCurrencyInfo(CID)
    if not info then return nil end
    record(info)

    local capped      = info.maxQuantity and info.maxQuantity > 0
    local charQty     = info.quantity
    local accountWide = info.isAccountWide

    local chars, total
    if accountWide then
        total = charQty
    else
        chars, total = buildAccount(UnitGUID("player"), charQty)
    end

    return {
        name        = info.name,
        char        = charQty,
        characters  = chars,            -- liste par perso (nil si account-wide)
        account     = total,
        accountWide = accountWide,
        cap         = capped and info.maxQuantity or nil,
        thisWeek    = info.quantityEarnedThisWeek,
        icon        = info.iconFileID,
    }
end

ns:On("PLAYER_LOGIN", function()
    NalWatchDB = NalWatchDB or {}
    if C_CurrencyInfo.RequestCurrencyDataForAccountCharacters then
        C_CurrencyInfo.RequestCurrencyDataForAccountCharacters()
    end
    record(C_CurrencyInfo.GetCurrencyInfo(CID))
end)
ns:On("ACCOUNT_CHARACTER_CURRENCY_DATA_RECEIVED", function() ns:RequestRefresh() end)
ns:On("CURRENCY_DISPLAY_UPDATE", function() ns:RequestRefresh() end)
