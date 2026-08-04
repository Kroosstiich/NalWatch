local addonName, ns = ...

local frame

local function build()
    frame = CreateFrame("Frame", "NalWatchWelcome", UIParent, "BackdropTemplate")
    frame:SetSize(440, 360)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 24,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    frame:SetBackdropColor(0.07, 0.04, 0.11, 0.97)
    frame:SetBackdropBorderColor(0.55, 0.40, 0.85, 1)

    frame.orb = frame:CreateTexture(nil, "OVERLAY")
    frame.orb:SetSize(26, 26)
    frame.orb:SetPoint("TOPLEFT", 18, -16)
    frame.orb:SetTexture("Interface\\Icons\\Spell_Arcane_Arcane04")
    frame.orb:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    frame.title:SetPoint("LEFT", frame.orb, "RIGHT", 8, 0)

    frame.close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    frame.close:SetPoint("TOPRIGHT", -4, -4)

    frame.intro = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.intro:SetPoint("TOPLEFT", 18, -52)
    frame.intro:SetPoint("TOPRIGHT", -18, -52)
    frame.intro:SetJustifyH("LEFT")
    frame.intro:SetSpacing(3)

    frame.changesHead = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    frame.changesHead:SetPoint("TOPLEFT", frame.intro, "BOTTOMLEFT", 0, -16)

    frame.changes = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.changes:SetPoint("TOPLEFT", frame.changesHead, "BOTTOMLEFT", 4, -8)
    frame.changes:SetPoint("RIGHT", frame, "RIGHT", -18, 0)
    frame.changes:SetJustifyH("LEFT")
    frame.changes:SetSpacing(3)

    frame.ok = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.ok:SetSize(120, 24)
    frame.ok:SetPoint("BOTTOM", 0, 16)
    frame.ok:SetScript("OnClick", function() frame:Hide() end)
end

local function populate()
    local L = ns.L
    frame.title:SetText("|cffc77dff" .. (L.WELCOME_TITLE or "Welcome to NalWatch") .. "|r")
    frame.intro:SetText(L.WELCOME_INTRO or "")
    frame.changesHead:SetText("|cffffcc66" .. (L.WELCOME_CHANGES or "What's new")
        .. "  |cff909090v" .. (ns.VERSION or "?") .. "|r")
    frame.changes:SetText(L.WELCOME_CHANGELOG or "")
    frame.ok:SetText(L.WELCOME_CLOSE or "Got it")
end

function ns:ShowWelcome()
    if not frame then build() end
    populate()
    frame:Show()
end

ns:On("PLAYER_LOGIN", function()
    NalWatchDB = NalWatchDB or {}
    if NalWatchDB.lastVersion ~= ns.VERSION then
        NalWatchDB.lastVersion = ns.VERSION
        C_Timer.After(1, function() ns:ShowWelcome() end)  -- laisse l'UI se poser
    end
end)
