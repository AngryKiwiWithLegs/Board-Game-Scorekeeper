# Scoring rules

[中文](scoring-rules.zh-CN.md)

What the app does with each entry. The code is in [`Rules/`](../Board%20Game%20Scorekeeper/Rules).

## All games

- 2 to 6 players.
- A total is never stored. It is worked out from the entries each time, so correcting an old entry corrects everything after it.
- Players on the same total share the place, and the next place is skipped: 1, 1, 3.
- The crown marks everyone in first place. While all players are level, nobody has it.

## Word Tiles

- A turn is worth the points you enter, plus 50 when all seven tiles were used.
- A pass is a turn worth 0.
- When you finish, the app asks who used all their letters and what the others have left. Everyone loses the value of their own leftover letters. Whoever used all of theirs gains the plain sum of the others' leftovers, not double.
- Reopening the game removes this last adjustment. It is asked for again at the next finish.

## Five Dice

| Box | Score |
| --- | --- |
| Ones to sixes | The sum of the dice showing that number |
| 3 of a kind, 4 of a kind | The sum of all five dice |
| Full house | 25 |
| Small straight (four in a row) | 30 |
| Large straight (five in a row) | 40 |
| 5 of a kind | 50 |
| Chance | The sum of all five dice |

- 63 or more in ones to sixes adds 35.
- Each further 5 of a kind adds 100, but only if the 5 of a kind box holds 50. With a 0 there, it adds nothing.
- A further 5 of a kind also counts as a full house, small straight or large straight, once both the 5 of a kind box and the upper box for its number are filled.
- Five equal dice are not a full house by themselves.
- The next player is the one with the fewest filled boxes, in seating order.
- Corrected by hand, a box only offers scores it can hold.

## Number Tiles

- Someone went out: each of the others loses the value of the tiles left in their hand, and the winner gains the sum.
- Nobody went out because the pool ran out: the lowest hand wins. The others lose only the difference between their hand and the lowest one, and the winner gains the sum of those differences.
- If two or more hands are level on the lowest value, the app asks who wins the round, because the rules don't say.
- A joker left in hand counts 30. You add up the tiles yourself; the app takes 1 to 999 per hand.
- Every round adds up to zero.

## Custom

- Highest or lowest score wins, chosen when the game starts.
- Entries can be negative or zero, with up to 7 digits.
