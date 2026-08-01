local addonName, ns = ...

ns:RegisterLocale("frFR", {
    ZONE_ACTIVE    = "Zone active",
    EXPEDITIONS    = "Expéditions",
    QUESTS         = "Quêtes",
    QUEST_EXPE     = "Quêtes et expéditions",
    CACHED         = "en cache",
    ACH_ALL_DONE   = "tous terminés",
    ACH_REMAINING  = "%d à faire",
    RARES          = "Rares",
    CURRENCY       = "Monnaie",
    ACHIEVEMENTS   = "Hauts faits",

    NONE           = "aucune",
    NONE_ACTIVE    = "aucune en cours",
    FLIP           = "bascule",
    ACCOUNT_SHARED = "Compte (partagé)",
    TOTAL_ACCOUNT  = "Total compte",
    THIS_WEEK      = "Cette semaine",
    UNAVAILABLE    = "indisponible",
    UP             = "up",
    DEAD           = "mort",
    COMPLETED      = "terminé",
    ACH_FILL       = "(IDs à remplir dans Core.lua)",
    CLICK_HINT     = "Clic sur une expédition/rare pour le suivre",

    TT_NO_ZONE     = "aucune zone active",
    TT_CLICK       = "Clic gauche : récapitulatif",
    TT_RIGHT       = "Clic droit : options",

    UNIT_DAY       = "j",
    UNIT_HOUR      = "h",

    OPT_LANGUAGE     = "Langue",
    OPT_AUTO         = "Auto (langue du jeu)",
    OPT_REFRESH      = "Rafraîchir maintenant",
    OPT_REFRESH_DESC = "Force un rafraîchissement manuel si quelque chose semble bloqué.",
    OPT_CREDITS      = "Crédits",
    OPT_CREDITS_TEXT = "Auteur : Kroosstii\nTraductions : la communauté (voir le dossier Locales).",

    WELCOME_TITLE   = "Bienvenue dans NalWatch",
    WELCOME_INTRO   = "NalWatch suit les mondes Void rotatifs : zone active et timer de bascule, expéditions, rares, monnaie par personnage et hauts faits de zone. Clique sur l'orbe minimap pour ouvrir le récapitulatif ; clique sur une expédition ou un rare pour le suivre.",
    WELCOME_CHANGES = "Nouveautés",
    WELCOME_CHANGELOG = "Val est désormais pris en charge, maintenant qu'il est entré en rotation. Ses quêtes, expéditions, rares, monnaie et hauts faits s'affichent comme pour Naigtal.",
    WELCOME_CLOSE   = "Compris",
})

-- Toutes les langues sont enregistrees : on applique la langue resolue au chargement.
-- (PLAYER_LOGIN reappliquera la preference sauvegardee une fois la DB chargee.)
ns:ApplyLocale(ns:ResolveLocale("auto"))
