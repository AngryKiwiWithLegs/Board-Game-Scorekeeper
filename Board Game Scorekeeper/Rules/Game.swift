import Foundation

/// Which scoring rules a game uses.
enum GameKind: String, Codable, CaseIterable, Identifiable {
    case wordTiles
    case fiveDice
    case numberTiles
    case custom

    var id: String { rawValue }
}

struct Player: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var colorIndex: Int
}

/// One thing written on the score sheet.
struct Record: Codable, Identifiable, Hashable {
    enum Entry: Codable, Hashable {
        /// Points for one turn. Zero is a pass.
        case turn(player: UUID, points: Int, usedAllTiles: Bool)
        /// A settled round of number tiles.
        case round(NumberTilesRound)
        /// A box on a dice card. `nil` empties the box again.
        case box(player: UUID, box: DiceBox, mark: DiceMark?)
    }

    var id = UUID()
    var entry: Entry
}

struct Standing: Identifiable, Hashable {
    let player: Player
    let total: Int
    /// Tied players share a rank: 1, 1, 3.
    let rank: Int

    var id: UUID { player.id }
}

/// A whole game. Totals are never stored: they are always worked out from the records,
/// so changing or removing any record can't leave a wrong total behind.
struct Game: Codable, Identifiable, Hashable {
    static let playerRange = 2...6
    static let allTilesBonus = 50

    var id = UUID()
    let kind: GameKind
    /// Only custom games have a name of their own.
    var customName = ""
    var lowestWins = false
    let players: [Player]
    private(set) var records: [Record] = []
    private(set) var wordEnding: WordTilesEnding?
    let startedAt: Date
    var updatedAt: Date
    private(set) var finishedAt: Date?

    init(kind: GameKind, customName: String = "", lowestWins: Bool = false, players: [Player], now: Date = .now) {
        self.kind = kind
        self.customName = customName
        self.lowestWins = lowestWins
        self.players = players
        startedAt = now
        updatedAt = now
    }

    var isFinished: Bool { finishedAt != nil }

    func player(_ id: UUID) -> Player? {
        players.first { $0.id == id }
    }

    // MARK: Totals

    func total(for player: UUID) -> Int {
        if kind == .fiveDice { return diceCard(for: player).total }
        let recorded = records.reduce(0) { $0 + points(in: $1, for: player) }
        return recorded + (wordEnding?.points(for: player) ?? 0)
    }

    /// What a turn or round gave a player. Dice boxes are added up by `DiceCard` instead.
    func points(in record: Record, for player: UUID) -> Int {
        switch record.entry {
        case .turn(let scorer, let points, let usedAllTiles):
            guard scorer == player else { return 0 }
            return points + (usedAllTiles ? Self.allTilesBonus : 0)
        case .round(let round):
            return round.points(for: player)
        case .box:
            return 0
        }
    }

    func diceCard(for player: UUID) -> DiceCard {
        var card = DiceCard()
        for record in records {
            if case .box(player, let box, let mark) = record.entry {
                card.marks[box] = mark
            }
        }
        return card
    }

    /// Best first. Players on the same total keep their seating order.
    var standings: [Standing] {
        let totals = players.map { ($0, total(for: $0.id)) }
        return totals
            .map { player, total in
                let ahead = totals.filter { lowestWins ? $0.1 < total : $0.1 > total }.count
                return Standing(player: player, total: total, rank: ahead + 1)
            }
            .enumerated()
            .sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }
            .map(\.element)
    }

    /// Everyone in first place, or nobody while all players are level.
    var leaders: Set<UUID> {
        let first = standings.filter { $0.rank == 1 }
        return first.count == players.count ? [] : Set(first.map(\.id))
    }

    // MARK: Turns

    /// Whose turn it is. Number tiles are scored by round, so nobody is "next" there.
    var nextPlayer: Player? {
        switch kind {
        case .numberTiles:
            return nil
        case .fiveDice:
            let filled = players.map { diceCard(for: $0.id).filledCount }
            guard let fewest = filled.min(), fewest < DiceBox.allCases.count else { return nil }
            return players[filled.firstIndex(of: fewest)!]
        case .wordTiles, .custom:
            for record in records.reversed() {
                if case .turn(let last, _, _) = record.entry,
                   let seat = players.firstIndex(where: { $0.id == last }) {
                    return players[(seat + 1) % players.count]
                }
            }
            return players.first
        }
    }

    /// Dice games end by themselves once every box is filled.
    var isDiceComplete: Bool {
        kind == .fiveDice && nextPlayer == nil
    }

    // MARK: Changes

    mutating func add(_ entry: Record.Entry) {
        records.append(Record(entry: entry))
    }

    mutating func replace(_ id: UUID, with entry: Record.Entry) {
        guard let index = records.firstIndex(where: { $0.id == id }) else { return }
        records[index].entry = entry
    }

    mutating func remove(_ id: UUID) {
        records.removeAll { $0.id == id }
    }

    mutating func undoLast() {
        _ = records.popLast()
    }

    mutating func finish(wordEnding: WordTilesEnding? = nil, now: Date = .now) {
        self.wordEnding = kind == .wordTiles ? wordEnding : nil
        finishedAt = now
    }

    /// Goes back to scoring. Leftover letters are asked for again at the next finish.
    mutating func reopen() {
        wordEnding = nil
        finishedAt = nil
    }

    /// Same people, same rules, empty sheet.
    func rematch(now: Date = .now) -> Game {
        Game(kind: kind, customName: customName, lowestWins: lowestWins, players: players, now: now)
    }
}
