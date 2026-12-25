import Foundation
import Testing
@testable import Board_Game_Scorekeeper

private let ann = Player(name: "Ann", colorIndex: 0)
private let bo = Player(name: "Bo", colorIndex: 1)
private let cy = Player(name: "Cy", colorIndex: 2)

private func makeGame(_ kind: GameKind, lowestWins: Bool = false) -> Game {
    Game(kind: kind, lowestWins: lowestWins, players: [ann, bo, cy])
}

private func totals(_ game: Game) -> [Int] {
    game.players.map { game.total(for: $0.id) }
}

struct NumberTilesTests {
    @Test func winnerOnlyCollectsThisRound() {
        var game = makeGame(.numberTiles)
        game.add(.round(NumberTilesRound(winner: ann.id, leftovers: [bo.id: 10, cy.id: 20])))
        #expect(totals(game) == [30, -10, -20])
        game.add(.round(NumberTilesRound(winner: ann.id, leftovers: [bo.id: 5, cy.id: 5])))
        #expect(totals(game) == [40, -15, -25])
    }

    @Test func emptyPoolCountsDifferencesToTheLowestRack() {
        let racks = [ann.id: 12, bo.id: 5, cy.id: 30]
        #expect(NumberTilesRound.lowestRacks(in: racks) == [bo.id])
        let round = NumberTilesRound(winner: bo.id, leftovers: racks)
        #expect([ann, bo, cy].map { round.points(for: $0.id) } == [-7, 32, -25])
    }

    @Test func tiedLowestRacksAreAllReported() {
        #expect(NumberTilesRound.lowestRacks(in: [ann.id: 5, bo.id: 5, cy.id: 9]) == [ann.id, bo.id])
    }
}

struct TurnTests {
    @Test func passingScoresZeroAndMovesOn() {
        var game = makeGame(.wordTiles)
        #expect(game.nextPlayer == ann)
        game.add(.turn(player: ann.id, points: 0, usedAllTiles: false))
        #expect(game.nextPlayer == bo)
        #expect(totals(game) == [0, 0, 0])
    }

    @Test func allTilesAddsFifty() {
        var game = makeGame(.wordTiles)
        game.add(.turn(player: ann.id, points: 24, usedAllTiles: true))
        #expect(game.total(for: ann.id) == 74)
    }

    @Test func leftoverLettersMoveToWhoeverWentOut() {
        var game = makeGame(.wordTiles)
        for player in [ann, bo, cy] {
            game.add(.turn(player: player.id, points: 100, usedAllTiles: false))
        }
        game.finish(wordEnding: WordTilesEnding(wentOut: ann.id, leftovers: [bo.id: 8, cy.id: 3]))
        #expect(totals(game) == [111, 92, 97])
        game.reopen()
        #expect(totals(game) == [100, 100, 100])
        #expect(!game.isFinished)
        game.finish(wordEnding: WordTilesEnding(wentOut: nil, leftovers: [ann.id: 1, bo.id: 8, cy.id: 3]))
        #expect(totals(game) == [99, 92, 97])
    }

    @Test func editingRemovingAndUndoingKeepTotalsRight() {
        var game = makeGame(.custom)
        game.add(.turn(player: ann.id, points: 10, usedAllTiles: false))
        game.add(.turn(player: bo.id, points: -4, usedAllTiles: false))
        game.add(.turn(player: cy.id, points: 7, usedAllTiles: false))
        game.replace(game.records[0].id, with: .turn(player: ann.id, points: 12, usedAllTiles: false))
        #expect(totals(game) == [12, -4, 7])
        game.remove(game.records[1].id)
        #expect(totals(game) == [12, 0, 7])
        game.undoLast()
        #expect(totals(game) == [12, 0, 0])
        #expect(game.nextPlayer == bo)
        game.undoLast()
        game.undoLast()
        #expect(game.records.isEmpty)
    }
}

struct StandingsTests {
    @Test func tiedPlayersShareFirstPlace() {
        var game = makeGame(.custom)
        game.add(.turn(player: ann.id, points: 3, usedAllTiles: false))
        game.add(.turn(player: bo.id, points: 9, usedAllTiles: false))
        game.add(.turn(player: cy.id, points: 9, usedAllTiles: false))
        #expect(game.standings.map(\.player) == [bo, cy, ann])
        #expect(game.standings.map(\.rank) == [1, 1, 3])
        #expect(game.leaders == [bo.id, cy.id])
    }

    @Test func lowestCanWin() {
        var game = makeGame(.custom, lowestWins: true)
        game.add(.turn(player: ann.id, points: 72, usedAllTiles: false))
        game.add(.turn(player: bo.id, points: 68, usedAllTiles: false))
        game.add(.turn(player: cy.id, points: 80, usedAllTiles: false))
        #expect(game.standings.map(\.player) == [bo, ann, cy])
    }

    @Test func nobodyLeadsWhileLevel() {
        #expect(makeGame(.custom).leaders.isEmpty)
    }

    @Test func rematchKeepsPeopleAndRules() {
        var game = makeGame(.custom, lowestWins: true)
        game.add(.turn(player: ann.id, points: 5, usedAllTiles: false))
        game.finish()
        let next = game.rematch()
        #expect(next.players == game.players)
        #expect(next.lowestWins)
        #expect(next.records.isEmpty)
        #expect(!next.isFinished)
        #expect(next.id != game.id)
    }
}

struct DiceTests {
    private func score(_ dice: [Int], _ box: DiceBox, on card: DiceCard = DiceCard()) -> Int {
        card.mark(for: dice, in: box).score
    }

    @Test func readsScoresFromDice() {
        #expect(score([3, 3, 3, 5, 6], .threes) == 9)
        #expect(score([3, 3, 3, 5, 6], .fours) == 0)
        #expect(score([3, 3, 3, 5, 6], .threeAlike) == 20)
        #expect(score([3, 3, 3, 5, 6], .fourAlike) == 0)
        #expect(score([3, 3, 3, 3, 6], .fourAlike) == 18)
        #expect(score([2, 2, 5, 5, 5], .fullHouse) == 25)
        #expect(score([2, 2, 5, 5, 6], .fullHouse) == 0)
        #expect(score([1, 2, 3, 4, 6], .smallStraight) == 30)
        #expect(score([3, 4, 4, 5, 6], .smallStraight) == 30)
        #expect(score([1, 2, 3, 5, 6], .smallStraight) == 0)
        #expect(score([2, 3, 4, 5, 6], .largeStraight) == 40)
        #expect(score([1, 2, 3, 4, 6], .largeStraight) == 0)
        #expect(score([4, 4, 4, 4, 4], .fiveAlike) == 50)
        #expect(score([1, 2, 2, 5, 6], .chance) == 16)
        #expect(score([4, 4, 4, 4, 4], .fullHouse) == 0)
    }

    @Test func dicesNeverScoreSomethingTheBoxForbids() {
        for number in 0..<7776 {
            let dice = (0..<5).map { number / Int(pow(6.0, Double($0))) % 6 + 1 }
            for box in DiceBox.allCases {
                #expect(box.possibleScores.contains(score(dice, box)))
            }
        }
    }

    @Test func upperBonusStartsAtSixtyThree() {
        var card = DiceCard()
        for box in DiceBox.upper { card.marks[box] = DiceMark(score: box.face! * 3) }
        #expect(card.upperSum == 63)
        #expect(card.total == 98)
        card.marks[.ones] = DiceMark(score: 2)
        #expect(card.total == 62)
    }

    @Test func furtherFiveAlikeEarnsHundredAndActsAsJoker() {
        var card = DiceCard()
        card.marks[.fiveAlike] = DiceMark(score: 50)
        let fours = [4, 4, 4, 4, 4]
        #expect(card.mark(for: fours, in: .fours) == DiceMark(score: 20, extraFiveAlike: true))
        #expect(card.mark(for: fours, in: .largeStraight).score == 0)
        card.marks[.fours] = DiceMark(score: 12)
        #expect(card.mark(for: fours, in: .largeStraight) == DiceMark(score: 40, extraFiveAlike: true))
        card.marks[.largeStraight] = card.mark(for: fours, in: .largeStraight)
        #expect(card.total == 50 + 12 + 40 + 100)
    }

    @Test func noHundredAfterMissingFiveAlike() {
        var card = DiceCard()
        card.marks[.fiveAlike] = DiceMark(score: 0)
        card.marks[.fours] = DiceMark(score: 12)
        #expect(card.mark(for: [4, 4, 4, 4, 4], in: .fullHouse) == DiceMark(score: 25))
    }

    @Test func correctingTheFiveAlikeBoxDropsItsBonuses() {
        var game = makeGame(.fiveDice)
        game.add(.box(player: ann.id, box: .fiveAlike, mark: DiceMark(score: 50)))
        game.add(.box(player: ann.id, box: .sixes, mark: DiceMark(score: 30, extraFiveAlike: true)))
        #expect(game.total(for: ann.id) == 180)
        game.add(.box(player: ann.id, box: .fiveAlike, mark: DiceMark(score: 0)))
        #expect(game.total(for: ann.id) == 30)
        game.undoLast()
        #expect(game.total(for: ann.id) == 180)
        game.add(.box(player: ann.id, box: .sixes, mark: nil))
        #expect(game.total(for: ann.id) == 50)
        #expect(game.diceCard(for: ann.id).filledCount == 1)
    }

    @Test func turnsPassToWhoeverHasFewestBoxes() {
        var game = makeGame(.fiveDice)
        #expect(game.nextPlayer == ann)
        game.add(.box(player: ann.id, box: .ones, mark: DiceMark(score: 3)))
        #expect(game.nextPlayer == bo)
        for player in [ann, bo, cy] {
            for box in DiceBox.allCases {
                game.add(.box(player: player.id, box: box, mark: DiceMark(score: 0)))
            }
        }
        #expect(game.isDiceComplete)
    }
}

struct StoreTests {
    private func temporaryURL() -> URL {
        FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString)/games.json")
    }

    @Test func everyKindSurvivesARelaunch() {
        let url = temporaryURL()
        let store = GameStore(url: url)
        var word = makeGame(.wordTiles)
        word.add(.turn(player: ann.id, points: 12, usedAllTiles: true))
        word.finish(wordEnding: WordTilesEnding(wentOut: ann.id, leftovers: [bo.id: 4]))
        var dice = makeGame(.fiveDice)
        dice.add(.box(player: bo.id, box: .chance, mark: DiceMark(score: 22, extraFiveAlike: true)))
        var tiles = makeGame(.numberTiles)
        tiles.add(.round(NumberTilesRound(winner: cy.id, leftovers: [ann.id: 3, bo.id: 9])))
        for game in [word, dice, tiles, makeGame(.custom, lowestWins: true)] { store.add(game) }
        store.update(tiles.id) { $0.undoLast() }

        let reopened = GameStore(url: url)
        #expect(!store.saveFailed)
        #expect(reopened.games == store.games)
        #expect(reopened.finished.map(\.id) == [word.id])
        #expect(reopened.ongoing.count == 3)
        reopened.delete(word.id)
        #expect(GameStore(url: url).games.count == 3)
        reopened.deleteAll()
        #expect(GameStore(url: url).games.isEmpty)
    }

    @Test func unreadableFileIsKeptAside() throws {
        let url = temporaryURL()
        let folder = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: url)
        let store = GameStore(url: url)
        #expect(store.games.isEmpty)
        store.add(makeGame(.custom))
        #expect(try FileManager.default.contentsOfDirectory(atPath: folder.path).count == 2)
    }
}
