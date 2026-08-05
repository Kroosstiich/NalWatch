# NalWatch — Translations / Traductions

Thanks for helping translate NalWatch! Adding a language takes about 15 minutes
and requires **no programming knowledge** — you copy one file, translate the text
between the quotes, and add two lines to `NalWatch.toc`.

*Merci de contribuer à la traduction de NalWatch ! Ajouter une langue prend environ
15 minutes et ne demande **aucune connaissance en programmation**.*

---

## 1. Create your file / Créez votre fichier

Copy `lang/enUS.lua` and rename it to your WoW locale code:

| Code | Language | Code | Language |
|------|----------|------|----------|
| `deDE` | Deutsch | `ruRU` | Русский |
| `esES` | Español (EU) | `zhCN` | 简体中文 |
| `esMX` | Español (AL) | `zhTW` | 繁體中文 |
| `itIT` | Italiano | `ptBR` | Português |
| `koKR` | 한국어 | | |

English is the reference language. **Any key you leave out automatically falls
back to English** — a partial translation will never break the addon, so you can
ship what you have and finish later.

## 2. Fill in the header / Remplissez l'en-tête

```lua
ns.locales.deDE = {
    name       = "Deutsch",   -- your language, written in your language
    latinName  = "German",    -- latin-alphabet name (shown as a fallback)
    translator = "YourName",  -- credited in-game, in the Options panel
    order      = 30,          -- position in the language list (next free number)
    slash      = { prefix = {}, commands = {} },   -- see 3b, optional
    strings = {
        ...
    },
}
```

`translator` is displayed in the "thanks to the translators" list of the options
panel — put whatever name you want to be known by.

## 3. Translate / Traduisez

Only translate the text **between the quotes**. Everything else must stay exactly
as it is:

```lua
RARES = "Rares",       -- ✅ translate "Rares"
RARES = "Seltene",     -- ✅ correct
Seltene = "Rares",     -- ❌ never rename the key
```

### Things you must keep

| Code | What it does | Rule |
|------|--------------|------|
| `\|cffffcc66` … `\|r` | Colour codes | Keep them around the same text |
| `\n` | Line break | Keep roughly the same number of lines |
| `%d` | Number inserted by the addon | Keep it — `ACH_REMAINING` breaks without it |
| `/nw help` | Slash commands | **Never translate** — they are typed by the user |

### Keys that need care

- **`UNIT_DAY` / `UNIT_HOUR`** — glued straight after a number (`2d 23h`).
  Keep them to one or two characters.
- **`ACH_REMAINING`** — contains `%d`, replaced by the number of achievements
  left. `"%d to do"` → `"noch %d"` is fine; dropping the `%d` is not.
- **`WELCOME_CHANGELOG`** — the "what's new" text of the current version. It
  changes with every release. A translation still describing the previous version
  is harmless, so translate it when you get to it — never leave it out.

### What you will *not* find here

Zone names, currency names, quest, rare and achievement names are **not** in this
file and never will be. NalWatch reads them from the game, which already returns
them in your client's language — so they are always right, and they follow
Blizzard if something gets renamed. Nothing for you to do.

## 3b. Optional: translate the commands / Traduire les commandes

You can add chat commands in your own language. **The English commands always
keep working** — `/nw`, `/nalwatch` and every English sub-command stay active no
matter what, so the addon page and any English guide stay correct. Aliases are
additions, never replacements.

```lua
slash = {
    prefix   = { "/veille" },                                -- /veille help works
    commands = { help = { "aide" }, refresh = { "actu" } },  -- /nw aide works
},
```

With the example above, all of these do the same thing:

```
/nw help      /nw aide      /veille help      /veille aide
```

Rules and warnings:

- An alias identical to an English command is **ignored**. You cannot break
  `/nw refresh` by defining `refresh` as an alias for something else.
- A chat prefix (`/veille`) is global to the game: if another add-on already uses
  it, one of the two loses. Prefer something distinctive, and test it.
- Sub-command aliases (`/nw aide`) carry no such risk — they are only read
  inside NalWatch.
- Leave both tables empty if you do not want any. That is the default.
- For non-latin scripts, remember that typing a command in your script means
  switching your IME in the middle of the chat box. Latin aliases are often
  more practical. Your call.

*Vous pouvez ajouter des commandes dans votre langue. **Les commandes anglaises
restent toujours actives** : les alias s'ajoutent, ils ne remplacent jamais. Un
alias identique à une commande anglaise est ignoré. Attention, un préfixe de
chat (`/veille`) est global au jeu : s'il est déjà pris par un autre addon, l'un
des deux perd — testez-le.*

## 4. Register it / Déclarez-le

Add **one line** to `NalWatch.toc`, next to the other languages:

```
lang\enUS.lua
lang\frFR.lua
lang\deDE.lua      <- your file
```

`lang\enUS.lua` **must stay first** — it is the fallback for every other language.

Then, at the top of the same file, add **one more line** for the description shown
in the game's add-on list:

```
## Notes-deDE: Verfolgt die rotierenden Void-Welten (Naigtal/Val): ...
```

*Ajoutez une ligne dans la liste des langues, puis une ligne `## Notes-xxYY` en
haut du fichier pour la description affichée dans la liste des addons du jeu.*

## 5. Test in game / Testez en jeu

1. Put the addon in `World of Warcraft\_retail_\Interface\AddOns\NalWatch`
2. Launch the game, then type `/reload`
3. Open **Options → AddOns → NalWatch**, pick your language in the dropdown

Your language appears in that list automatically — there is nothing else to code.
The change applies immediately, no reload needed.

Lost in a language you cannot read? Type **`/nw default`** — it switches back to
your game client's language, and confirms in that language. `/nw defaut` and
`/nw reset` do the same thing.

### If the text shows as empty boxes

The WoW client only ships the fonts for its own language. A Korean, Chinese,
Japanese, or Russian translation displays correctly on a client of that language,
but shows as `□□□` on an English or French client. Install a font add-on such as
[UnicodeFont](https://www.curseforge.com/wow/addons/unicode-font) to fix it.

## 6. Send it / Envoyez-le

Any of these works — pick whichever suits you:

- **CurseForge localization page** — translate directly in your browser, phrase
  by phrase, no file to edit at all:
  https://legacy.curseforge.com/wow/addons/nalwatch/localization
  **Use the website, not the CurseForge desktop app** — the app does not offer
  this page. Your translation is collected there and shipped in a later release.
- **Pull request** — the repository is public: fork
  https://github.com/Kroosstiich/NalWatch, add your `lang/<code>.lua` and its two
  `.toc` lines, and open a pull request. Best option if you are comfortable with
  git — your commit carries your name, and later corrections are easy to send.
- **GitHub issue** — open one on https://github.com/Kroosstiich/NalWatch/issues
  and attach your `.lua` file. No git knowledge needed.
- **Discord** — https://discord.com/invite/4BEGpmktK7, post your file there.

Steps 1 to 4 above describe the file route. If you use the CurseForge page
instead, you can skip them — but do read **section 3**, the rules about `%d`,
colour codes and line breaks apply there just the same.

It will be reviewed and included in the next release, with you credited in-game
and on the project page.

Whichever route you take, send the **file itself** — not a screenshot, not text
pasted into a message. The file is what gets shipped, and copy-pasting text
through a chat box is what destroys accented and non-latin characters.

*Au choix : une pull request (le dépôt est public, forkez-le), une issue GitHub
avec le fichier en pièce jointe, ou le Discord. La pull request est le plus
pratique si vous êtes à l'aise avec git : votre commit porte votre nom et les
corrections ultérieures sont simples à envoyer. Dans tous les cas, envoyez bien
**le fichier**, pas une capture d'écran ni du texte collé — c'est le
copier-coller par chat qui casse l'encodage.*

---

## File encoding — important / Encodage — important

Your file **must** be saved as **UTF-8 without BOM**, with no exception.
Notepad, VS Code, and Notepad++ all support this:

- **VS Code**: bottom-right status bar → click the encoding → *Save with Encoding* → *UTF-8*
- **Notepad++**: menu *Encoding* → *UTF-8* (not *UTF-8-BOM*)
- **Windows Notepad**: *Save as…* → *Encoding* dropdown → *UTF-8*

If you save it as UTF-8 **with** BOM, the game shows stray characters at the top
of the screen. If you save it as ANSI/Latin-1, all accented and non-latin
characters are destroyed.

## Current translations / Traductions actuelles

| Locale | Language | Translator |
|--------|----------|------------|
| `enUS` | English | Kroosstii |
| `frFR` | Français | Kroosstii |
