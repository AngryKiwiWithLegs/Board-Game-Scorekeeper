import Foundation

/// One round of number tiles.
///
/// Every loser drops by the value of the tiles left on their rack, and the winner gains all of it.
/// If the pool ran out and nobody went out, the lowest rack wins and the others only lose
/// the difference to it. Either way a round adds up to zero.
struct NumberTilesRound: Codable, Hashable {
    static let maxLeftover = 999

    let winner: UUID
    /// Value left on each rack. A winner who went out has 0.
    let leftovers: [UUID: Int]

    func points(for player: UUID) -> Int {
        let winnersRack = leftovers[winner] ?? 0
        if player == winner {
            return leftovers.reduce(0) { $1.key == winner ? $0 : $0 + $1.value - winnersRack }
        }
        guard let rack = leftovers[player] else { return 0 }
        return winnersRack - rack
    }

    /// The players with the lowest rack: who can win a round when the pool ran out.
    static func lowestRacks(in leftovers: [UUID: Int]) -> Set<UUID> {
        guard let lowest = leftovers.values.min() else { return [] }
        return Set(leftovers.filter { $0.value == lowest }.keys)
    }
}

/// The last adjustment of a word game: everyone loses the value of their unplayed letters,
/// and whoever used all their letters gains what the others lost.
struct WordTilesEnding: Codable, Hashable {
    let wentOut: UUID?
    let leftovers: [UUID: Int]

    func points(for player: UUID) -> Int {
        if player == wentOut {
            return leftovers.reduce(0) { $1.key == player ? $0 : $0 + $1.value }
        }
        return -(leftovers[player] ?? 0)
    }
}
