-- ============================================================
--  NalWatch — English (enUS)
--  Translator: Kroosstii
--
--  REFERENCE LOCALE. Every other language falls back to this
--  file for any key it does not define, so this file must
--  always stay complete.
--
--  Adding a new language? Read lang/README.md first.
-- ============================================================

local _, ns = ...

ns.locales = ns.locales or {}

ns.locales.enUS = {
    name       = "English",   -- shown in the language selector
    latinName  = "English",   -- latin fallback, always readable
    translator = "Kroosstii",
    order      = 10,          -- position in the language selector

    -- OPTIONAL: localized slash aliases. English stays canonical —
    -- /nw, /nalwatch and every English sub-command always keep
    -- working, so the addon page and any guide written in English
    -- stay correct. Nothing to add here: this file IS the English one.
    slash = {
        prefix   = {},   -- extra chat commands, e.g. { "/watch" }
        commands = {},   -- extra sub-commands, e.g. { refresh = { "reload" } }
    },

    strings = {
        -- ---- panel sections ----
        ZONE_ACTIVE    = "Active zone",
        QUEST_EXPE     = "Quests & expeditions",
        CACHED         = "cached",
        RARES          = "Rares",
        CURRENCY       = "Currency",
        ACHIEVEMENTS   = "Achievements",
        ACH_ALL_DONE   = "all completed",
        ACH_REMAINING  = "%d to do",

        -- In-game name of the currency the addon tracks. Copy it exactly
        -- as it appears in your client — this is what lets the panel stay
        -- readable when the addon language differs from the game language.
        CURRENCY_NAME  = "Field Accolade",

        -- ---- panel values ----
        NONE           = "none",
        NONE_ACTIVE    = "none active",
        FLIP           = "swaps",          -- "swaps 2d 23h"
        ACCOUNT_SHARED = "Account (shared)",
        TOTAL_ACCOUNT  = "Account total",
        THIS_WEEK      = "This week",
        UNAVAILABLE    = "unavailable",
        UP             = "up",
        DEAD           = "dead",
        ACH_FILL       = "(fill IDs in Core/Core.lua)",
        CLICK_HINT     = "Click an expedition/rare to track it",

        -- ---- minimap tooltip ----
        TT_NO_ZONE     = "no active zone",
        TT_CLICK       = "Left-click: summary",
        TT_RIGHT       = "Right-click: options",

        -- ---- time units ----
        -- Glued to a number: "2d 23h". Keep them short.
        UNIT_DAY       = "d",
        UNIT_HOUR      = "h",

        -- ---- options ----
        OPT_LANGUAGE     = "Language",
        OPT_LANG_DESC    = "Overrides the game language. Applies immediately, no reload needed.",
        OPT_AUTO         = "Auto (game language)",
        OPT_REFRESH      = "Refresh now",
        OPT_REFRESH_DESC = "Force a manual refresh if something looks stuck.",
        OPT_CREDITS      = "Credits",
        OPT_AUTHOR       = "Author",
        OPT_VERSION      = "Version",
        OPT_LANG_THANKS  = "Thanks to the contributors who translated the addon",
        OPT_TRANSLATE_ME = "NalWatch missing in your language? Everything you need is in the lang folder.",

        -- ---- welcome window ----
        -- WELCOME_CHANGELOG changes with every release. A translation that
        -- still describes the previous version is harmless — translate it
        -- when you get to it.
        WELCOME_TITLE   = "Welcome to NalWatch",
        WELCOME_INTRO   = "NalWatch tracks the rotating Void worlds: active zone and swap timer, expeditions, rares, currency per character and zone achievements. Click the minimap orb to open the summary; click any expedition or rare to track it.",
        WELCOME_CHANGES = "What's new",
        WELCOME_CHANGELOG = "NalWatch is now fully community-translatable: adding a language is one file to drop into the lang folder, with a step-by-step guide in lang/README.md. The options panel gained a language dropdown that builds itself from the installed files, plus translator credits. Zone detection no longer depends on your client language.",
        WELCOME_CLOSE   = "Got it",

        -- ---- chat commands ----
        -- One key per command: a command added in a later version still
        -- shows up (in English) for languages that have not been updated
        -- yet, instead of vanishing from the list.
        -- Never translate the commands themselves — they are typed by the
        -- user. Only these descriptions.
        SLASH_HELP_TITLE   = "|cffffd100=== NalWatch — Commands ===|r",
        SLASH_CMD_HELP     = "show this help",
        SLASH_CMD_OPTIONS  = "open the options panel",
        SLASH_CMD_REFRESH  = "force a manual refresh",
        SLASH_CMD_WELCOME  = "show the welcome window again",
        SLASH_CMD_LANG     = "switch language, e.g. /nw lang enUS",
        SLASH_CMD_DEFAULT  = "go back to the game client language",
        SLASH_CMD_VERSION  = "show the addon version",

        SLASH_VERSION      = "Version",
        SLASH_REFRESH_DONE = "refresh requested.",
        SLASH_LANG_DONE    = "Language set to",
        SLASH_LANG_LIST    = "Unknown language. Installed:",
        SLASH_DEFAULT_DONE = "Language reset to the game client language.",
        SLASH_UNKNOWN      = "Unknown command. Type /nw help",
    },
}
