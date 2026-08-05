# NalWatch

A World of Warcraft addon that tracks the rotating Void worlds
(Naigtal / Val): expeditions, rares, currency and achievements.

## Features

- Rotation tracking for the Void worlds
- Expedition and rare monitoring
- Currency tracking
- Achievement progress
- Minimap button (LibDBIcon)
- English and French, auto-detected from the game client

## Installation

Copy the `NalWatch` folder into `World of Warcraft\_retail_\Interface\AddOns\`,
then restart the game client.

## Slash commands

- `/nalwatch`
- `/nw`

Both open the options. Run `/nw help` in game for the full list of sub-commands.

## Translations

NalWatch ships in English and French, and any missing key falls back to English
automatically — a partial translation can never break the addon.

Adding a language is one file to drop into [lang/](lang/) plus one line in the
`.toc`; no code to touch. The step-by-step guide is in
[lang/README.md](lang/README.md).

Pull requests are welcome — fork, add your `lang/<code>.lua`, open a PR. If you
would rather not use git, attach the file to an issue instead. Contributions are
credited in-game, in the options panel.

## Layout

```
Core/      addon core, shared state, event bus, localization engine
Modules/   zone rotation, quest & rare collectors, currency, achievements
UI/        summary panel, options panel, welcome window
lang/      translations (one file per language) + translator guide
Libs/      bundled third-party libraries
```

## Development

NalWatch's Lua code is written with AI assistance (Claude Opus 5, by Anthropic).
Every change is reviewed and tested in game by the author before it is released.

## License

NalWatch is released under the **GNU General Public License v3.0** — see
[LICENSE](LICENSE).

Bundled third-party libraries keep their own licenses; see
[THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt).
