# Board Game Scorekeeper

An iPhone and iPad app that keeps score at the table and knows the rules: it settles each round, adds the bonuses and handles the leftovers, so nobody has to argue about the arithmetic.

一个懂规则的桌游计分器，支持 iPhone 和 iPad：每一轮怎么结算、奖励分怎么加、剩余的牌怎么扣，都由它来算。

## What it scores

| Game | What the app works out |
| --- | --- |
| **Word Tiles** 拼字 | Turn totals, the 50-point bonus for using all seven tiles, passes, and the leftover letters at the end: everyone loses theirs, and whoever used them all gains the rest. |
| **Five Dice** 五骰 | Tap the five dice you rolled and every open box shows what it would score. Adds the 35-point bonus at 63 and 100 points for each further five of a kind, which can also stand in for a full house or straight. |
| **Number Tiles** 数字牌 | Say who went out and what the others still hold. The winner gains exactly what the others lost in that round. If the pool ran out, the lowest hand wins and only the differences count. |
| **Custom** 自定义 | Any other game, with the highest or the lowest score winning, and zero or negative points. |

2 to 6 players.

## At the table

- **Saved as you go.** Every entry is stored on the device straight away. Close the app and the game is still there.
- **Nothing is final.** Undo the last entry, change or delete any earlier one, or reopen a finished game. Totals are always recalculated from the entries.
- **Ties are ties.** Players on the same score share the place.
- **Play again** with the same people and rules in one tap.
- **English and Simplified Chinese**, light and dark: start like the device, change either in Settings.
- **Settings** also hold the scoring rules, keeping the screen on during a game, confetti, deleting all games and the version number.

Nothing leaves the device: no account, no network, no tracking.

## How the rules are read

- A further five of a kind only earns 100 points if the five-of-a-kind box already holds 50. It stands in for a full house or straight only once the upper box for its number is filled.
- If two hands are level on the lowest total after the pool runs out, the app asks who wins the round, because the rules don't say.
- A player who used all their letters gains the plain value of the others' letters, not double.

## Project layout

| Path | What it does |
| --- | --- |
| `Rules/` | Scoring rules and the game record. Foundation only, no interface. |
| `GameStore.swift` | All games, written to `Application Support/games.json` after each change. |
| `Settings.swift` | Language, appearance and the other choices, applied to the whole app. |
| `Views/` | The screens. |
| `Localizable.xcstrings` | Chinese texts. The English text is the key. |

## Building and testing

Open `Board Game Scorekeeper.xcodeproj` in Xcode 16.2 or later (iOS 18.2+). Unit tests cover the rules and saving; UI tests play a short game of each kind. GitHub Actions runs both on an iPhone and an iPad simulator.

## Changelog

- **1.2** Settings: language, appearance, keep the screen on, confetti, delete all games; scoring rules and about pages.
- **1.1** Rules-aware scoring for all games; number tiles settle each round separately; dice entry; saved games; edit, delete and undo; lowest score wins; shared places; play again; Chinese; dark mode; iPad layout; app icon.
- **1.0** First version.

## License

[MIT](LICENSE). This is an independent project, not affiliated with or endorsed by the makers of any board game.
