import Foundation

enum DiceBox: String, Codable, CaseIterable, Identifiable {
    case ones, twos, threes, fours, fives, sixes
    case threeAlike, fourAlike, fullHouse, smallStraight, largeStraight, fiveAlike, chance

    var id: String { rawValue }

    static let upper: [DiceBox] = [.ones, .twos, .threes, .fours, .fives, .sixes]
    static let lower: [DiceBox] = [.threeAlike, .fourAlike, .fullHouse, .smallStraight, .largeStraight, .fiveAlike, .chance]

    /// The face an upper box counts, 1 to 6.
    var face: Int? {
        Self.upper.firstIndex(of: self).map { $0 + 1 }
    }

    /// Boxes that are worth the same whenever they are hit.
    var fixedScore: Int? {
        switch self {
        case .fullHouse: 25
        case .smallStraight: 30
        case .largeStraight: 40
        case .fiveAlike: 50
        default: nil
        }
    }

    /// Every score the rules allow in this box, lowest first.
    var possibleScores: [Int] {
        if let face { return (0...5).map { $0 * face } }
        if let fixedScore { return [0, fixedScore] }
        return [0] + Array(5...30)
    }
}

/// What is written in one box.
struct DiceMark: Codable, Hashable {
    var score: Int
    /// The roll was another five of a kind, worth an extra 100.
    var extraFiveAlike = false
}

struct DiceCard: Hashable {
    static let upperTarget = 63
    static let upperBonusPoints = 35
    static let extraFiveAlikePoints = 100

    var marks: [DiceBox: DiceMark] = [:]

    var filledCount: Int { marks.count }

    var upperSum: Int {
        DiceBox.upper.reduce(0) { $0 + (marks[$1]?.score ?? 0) }
    }

    var upperBonus: Int {
        upperSum >= Self.upperTarget ? Self.upperBonusPoints : 0
    }

    /// The extra 100s only count for a player who has 50 in the five-of-a-kind box.
    var earnsExtraFiveAlike: Bool {
        marks[.fiveAlike]?.score == DiceBox.fiveAlike.fixedScore
    }

    var extraFiveAlikeBonus: Int {
        guard earnsExtraFiveAlike else { return 0 }
        return marks.filter { $0.key != .fiveAlike && $0.value.extraFiveAlike }.count * Self.extraFiveAlikePoints
    }

    var total: Int {
        marks.values.reduce(0) { $0 + $1.score } + upperBonus + extraFiveAlikeBonus
    }

    /// What five dice would score in a box on this card.
    func mark(for dice: [Int], in box: DiceBox) -> DiceMark {
        let counts = Dictionary(grouping: dice, by: { $0 }).mapValues(\.count)
        let most = counts.values.max() ?? 0
        let sum = dice.reduce(0, +)
        let isFiveAlike = dice.count == 5 && most == 5
        let isExtra = isFiveAlike && box != .fiveAlike && marks[.fiveAlike] != nil

        // A further five of a kind stands in for a full house or straight,
        // once the upper box for its number is taken.
        let isJoker = isExtra && marks[DiceBox.upper[dice[0] - 1]] != nil

        let hit: Bool
        switch box {
        case .ones, .twos, .threes, .fours, .fives, .sixes:
            let face = box.face!
            return DiceMark(score: (counts[face] ?? 0) * face, extraFiveAlike: isExtra && earnsExtraFiveAlike)
        case .threeAlike:
            hit = most >= 3
        case .fourAlike:
            hit = most >= 4
        case .fullHouse:
            hit = isJoker || counts.values.sorted() == [2, 3]
        case .smallStraight:
            hit = isJoker || Self.longestRun(in: dice) >= 4
        case .largeStraight:
            hit = isJoker || Self.longestRun(in: dice) >= 5
        case .fiveAlike:
            hit = isFiveAlike
        case .chance:
            hit = true
        }
        return DiceMark(score: hit ? box.fixedScore ?? sum : 0, extraFiveAlike: isExtra && earnsExtraFiveAlike)
    }

    private static func longestRun(in dice: [Int]) -> Int {
        let faces = Set(dice)
        var longest = 0
        var run = 0
        for face in 1...6 {
            run = faces.contains(face) ? run + 1 : 0
            longest = max(longest, run)
        }
        return longest
    }
}
