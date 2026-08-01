local addonName, ns = ...

ns:RegisterLocale("enUS", {
    -- panel sections
    ZONE_ACTIVE    = "Active zone",
    EXPEDITIONS    = "Expeditions",
    QUESTS         = "Quests",
    QUEST_EXPE     = "Quests & expeditions",
    CACHED         = "cached",
    ACH_ALL_DONE   = "all completed",
    ACH_REMAINING  = "%d to do",
    RARES          = "Rares",
    CURRENCY       = "Currency",
    ACHIEVEMENTS   = "Achievements",

    -- panel values
    NONE           = "none",
    NONE_ACTIVE    = "none active",
    FLIP           = "swaps",          -- "swaps 2d 23h"
    ACCOUNT_SHARED = "Account (shared)",
    TOTAL_ACCOUNT  = "Account total",
    THIS_WEEK      = "This week",
    UNAVAILABLE    = "unavailable",
    UP             = "up",
    DEAD           = "dead",
    COMPLETED      = "completed",
    ACH_FILL       = "(fill IDs in Core.lua)",
    CLICK_HINT     = "Click an expedition/rare to track it",

    -- minimap tooltip
    TT_NO_ZONE     = "no active zone",
    TT_CLICK       = "Left-click: summary",
    TT_RIGHT       = "Right-click: options",

    -- time units
    UNIT_DAY       = "d",
    UNIT_HOUR      = "h",

    -- options
    OPT_LANGUAGE     = "Language",
    OPT_AUTO         = "Auto (game language)",
    OPT_REFRESH      = "Refresh now",
    OPT_REFRESH_DESC = "Force a manual refresh if something looks stuck.",
    OPT_CREDITS      = "Credits",
    OPT_CREDITS_TEXT = "Author: Kroosstii\nTranslations: the community (see the Locales folder).",

    -- welcome
    WELCOME_TITLE   = "Welcome to NalWatch",
    WELCOME_INTRO   = "NalWatch tracks the rotating Void worlds: active zone and swap timer, expeditions, rares, currency per character and zone achievements. Click the minimap orb to open the summary; click any expedition or rare to track it.",
    WELCOME_CHANGES = "What's new",
    WELCOME_CHANGELOG = "Val is now supported, now that it has joined the rotation. Its quests, expeditions, rares, currency and achievements all show up just like Naigtal.",
    WELCOME_CLOSE   = "Got it",
})
