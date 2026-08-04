-- ============================================================
--  NalWatch — Français (frFR)
--  Traduction : Kroosstii
--
--  Toute clé absente de ce fichier retombe automatiquement sur
--  lang/enUS.lua, clé par clé.
--
--  Vous voulez ajouter une langue ? Lisez lang/README.md.
-- ============================================================

local _, ns = ...

ns.locales = ns.locales or {}

ns.locales.frFR = {
    name       = "Français",
    latinName  = "French",
    translator = "Kroosstii",
    order      = 20,

    slash = {
        prefix   = {},
        commands = {},
    },

    strings = {
        -- ---- sections du panneau ----
        ZONE_ACTIVE    = "Zone active",
        QUEST_EXPE     = "Quêtes et expéditions",
        CACHED         = "en cache",
        RARES          = "Rares",
        CURRENCY       = "Monnaie",
        ACHIEVEMENTS   = "Hauts faits",
        ACH_ALL_DONE   = "tous terminés",
        ACH_REMAINING  = "%d à faire",

        CURRENCY_NAME  = "Décoration de terrain",

        -- ---- valeurs du panneau ----
        NONE           = "aucune",
        NONE_ACTIVE    = "aucune en cours",
        FLIP           = "bascule",
        ACCOUNT_SHARED = "Compte (partagé)",
        TOTAL_ACCOUNT  = "Total compte",
        THIS_WEEK      = "Cette semaine",
        UNAVAILABLE    = "indisponible",
        UP             = "up",
        DEAD           = "mort",
        ACH_FILL       = "(IDs à remplir dans Core/Core.lua)",
        CLICK_HINT     = "Clic sur une expédition/rare pour le suivre",

        -- ---- infobulle minimap ----
        TT_NO_ZONE     = "aucune zone active",
        TT_CLICK       = "Clic gauche : récapitulatif",
        TT_RIGHT       = "Clic droit : options",

        -- ---- unités de temps ----
        UNIT_DAY       = "j",
        UNIT_HOUR      = "h",

        -- ---- options ----
        OPT_LANGUAGE     = "Langue",
        OPT_LANG_DESC    = "Remplace la langue du jeu. Appliqué immédiatement, sans rechargement.",
        OPT_AUTO         = "Auto (langue du jeu)",
        OPT_REFRESH      = "Rafraîchir maintenant",
        OPT_REFRESH_DESC = "Force un rafraîchissement manuel si quelque chose semble bloqué.",
        OPT_CREDITS      = "Crédits",
        OPT_AUTHOR       = "Auteur",
        OPT_VERSION      = "Version",
        OPT_LANG_THANKS  = "Merci aux contributeurs qui ont traduit l'addon",
        OPT_TRANSLATE_ME = "NalWatch n'existe pas dans votre langue ? Tout est dans le dossier lang.",

        -- ---- fenêtre de bienvenue ----
        WELCOME_TITLE   = "Bienvenue dans NalWatch",
        WELCOME_INTRO   = "NalWatch suit les mondes Void rotatifs : zone active et timer de bascule, expéditions, rares, monnaie par personnage et hauts faits de zone. Clique sur l'orbe minimap pour ouvrir le récapitulatif ; clique sur une expédition ou un rare pour le suivre.",
        WELCOME_CHANGES = "Nouveautés",
        WELCOME_CHANGELOG = "NalWatch est désormais entièrement traduisible par la communauté : ajouter une langue se résume à déposer un fichier dans le dossier lang, avec un guide pas à pas dans lang/README.md. Le panneau d'options gagne un menu déroulant construit depuis les fichiers installés, ainsi que les crédits des traducteurs. La détection de zone ne dépend plus de la langue de votre client.",
        WELCOME_CLOSE   = "Compris",

        -- ---- commandes de chat ----
        SLASH_HELP_TITLE   = "|cffffd100=== NalWatch — Commandes ===|r",
        SLASH_CMD_HELP     = "afficher cette aide",
        SLASH_CMD_OPTIONS  = "ouvrir le panneau d'options",
        SLASH_CMD_REFRESH  = "forcer un rafraîchissement manuel",
        SLASH_CMD_WELCOME  = "réafficher la fenêtre de bienvenue",
        SLASH_CMD_LANG     = "changer de langue, ex. /nw lang frFR",
        SLASH_CMD_DEFAULT  = "revenir à la langue du client de jeu",
        SLASH_CMD_VERSION  = "afficher la version de l'addon",

        SLASH_VERSION      = "Version",
        SLASH_REFRESH_DONE = "rafraîchissement demandé.",
        SLASH_LANG_DONE    = "Langue réglée sur",
        SLASH_LANG_LIST    = "Langue inconnue. Installées :",
        SLASH_DEFAULT_DONE = "Langue réinitialisée sur celle du client de jeu.",
        SLASH_UNKNOWN      = "Commande inconnue. Tapez /nw help",
    },
}
