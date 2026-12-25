# Contributing

Bug reports, corrections to the rules and pull requests are welcome.

## Set up

Open `Board Game Scorekeeper.xcodeproj` in Xcode 16.2 or later. The app needs iOS 18.2 and has no dependencies. To run it on your own device, choose your team under Signing & Capabilities, and leave that change out of your pull request.

## Where things are

| Path | What it does |
| --- | --- |
| `Board Game Scorekeeper/Rules/` | Scoring rules and the game record. Foundation only, no interface. |
| `Board Game Scorekeeper/GameStore.swift` | All games, written to `Application Support/games.json` after each change. |
| `Board Game Scorekeeper/Settings.swift` | Language, appearance and the other choices, applied to the whole app. |
| `Board Game Scorekeeper/Views/` | The screens. |
| `Board Game Scorekeeper/Localizable.xcstrings` | Chinese texts. The English text is the key. |

A game keeps a list of entries and works everything else out from it. Don't store totals.

If `games.json` can't be read, the app sets it aside under a new name and starts empty. It is never overwritten.

## Texts

Every text needs English and Simplified Chinese. `Text("…")` follows the language chosen in the app. Titles, alerts, dialogs, menus and swipe buttons are drawn by the system and would follow the device instead, so pass them `locale.text("…")`.

## Tests

Run them with <kbd>⌘U</kbd>. Unit tests cover the rules and saving; UI tests play a short game of each kind and switch the language and appearance. GitHub Actions runs all of them on an iPhone and an iPad simulator for each pull request.

When you change a rule, change its test, [docs/scoring-rules.md](docs/scoring-rules.md) with its Chinese version, and the rules page in `SettingsView.swift`.
