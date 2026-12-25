# Board Game Scorekeeper

[简体中文](README.zh-CN.md)

An iPhone and iPad app that keeps score at the table and knows the rules: it settles each round, adds the bonuses and handles the leftovers, so nobody has to argue about the arithmetic.

<p align="center">
  <img src="docs/images/home-en.png" width="200" alt="Start page with an unfinished game">
  <img src="docs/images/dice-en.png" width="200" alt="Five dice tapped in, with the score each box would give">
  <img src="docs/images/tiles-en.png" width="200" alt="Number tiles after two settled rounds">
  <img src="docs/images/result-en.png" width="200" alt="Final scores of a word game">
</p>

## What it scores

| Game | What the app works out |
| --- | --- |
| **Word Tiles** | Turn totals, 50 points for using all seven tiles, passes, and the leftover letters at the end. |
| **Five Dice** | Tap the five dice you rolled and every open box shows what it would score. Adds the 35-point bonus and 100 points for each further 5 of a kind. |
| **Number Tiles** | Say who went out and what the others still hold, and the round is settled. It also handles a round where the pool ran out. |
| **Custom** | Any other game, with the highest or the lowest score winning, and zero or negative points. |

2 to 6 players. [All the rules in detail](docs/scoring-rules.md)

## At the table

- **Saved as you go.** Every entry is stored straight away. Close the app and the game is still there.
- **Nothing is final.** Undo the last entry, change or delete any earlier one, or reopen a finished game. The totals follow.
- **Ties are ties.** Players on the same score share the place.
- **Play again** with the same people and rules in one tap.
- **English and Simplified Chinese**, light and dark: follow the device or choose in Settings.
- **Settings** also hold keeping the screen on during a game, confetti, deleting all games, the scoring rules and the version number.

Nothing leaves the device: no account, no network, no tracking.

## Install

The app is not in the App Store. Build it with Xcode 16.2 or later for a device or simulator with iOS 18.2 or later:

1. Clone this repository and open `Board Game Scorekeeper.xcodeproj`.
2. For your own device, choose your team under Signing & Capabilities.
3. Run.

## More

- [Changelog](CHANGELOG.md)
- [Contributing](CONTRIBUTING.md): how the code is laid out, texts and tests
- [Report a problem or suggest a game](https://github.com/AngryKiwiWithLegs/Board-Game-Scorekeeper/issues/new/choose)

## License

[MIT](LICENSE). This is an independent project, not affiliated with or endorsed by the makers of any board game.
