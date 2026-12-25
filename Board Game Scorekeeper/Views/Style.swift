import SwiftUI

extension GameKind {
    var name: LocalizedStringResource {
        switch self {
        case .wordTiles: "Word Tiles"
        case .fiveDice: "Five Dice"
        case .numberTiles: "Number Tiles"
        case .custom: "Custom"
        }
    }

    var summary: LocalizedStringResource {
        switch self {
        case .wordTiles: "All-tiles bonus and leftover letters"
        case .fiveDice: "Enter the dice, see every box"
        case .numberTiles: "Each round settled for you"
        case .custom: "Highest or lowest wins"
        }
    }

    var symbol: String {
        switch self {
        case .wordTiles: "character.book.closed.fill"
        case .fiveDice: "dice.fill"
        case .numberTiles: "square.grid.3x3.fill"
        case .custom: "slider.horizontal.3"
        }
    }

    var tint: Color {
        switch self {
        case .wordTiles: Color(red: 0.76, green: 0.27, blue: 0.27)
        case .fiveDice: Color(red: 0.20, green: 0.46, blue: 0.76)
        case .numberTiles: Color(red: 0.80, green: 0.40, blue: 0.13)
        case .custom: Color(red: 0.48, green: 0.32, blue: 0.70)
        }
    }
}

extension Game {
    func title(in locale: Locale) -> String {
        kind == .custom ? customName : kind.name.string(in: locale)
    }
}

extension Player {
    static let colors: [Color] = [
        Color(red: 0.20, green: 0.50, blue: 0.80),
        Color(red: 0.86, green: 0.36, blue: 0.28),
        Color(red: 0.24, green: 0.60, blue: 0.36),
        Color(red: 0.80, green: 0.52, blue: 0.10),
        Color(red: 0.58, green: 0.34, blue: 0.70),
        Color(red: 0.14, green: 0.58, blue: 0.60),
    ]

    var color: Color { Self.colors[colorIndex % Self.colors.count] }
}

extension DiceBox {
    var name: LocalizedStringResource {
        switch self {
        case .ones: "Ones"
        case .twos: "Twos"
        case .threes: "Threes"
        case .fours: "Fours"
        case .fives: "Fives"
        case .sixes: "Sixes"
        case .threeAlike: "3 of a Kind"
        case .fourAlike: "4 of a Kind"
        case .fullHouse: "Full House"
        case .smallStraight: "Small Straight"
        case .largeStraight: "Large Straight"
        case .fiveAlike: "5 of a Kind"
        case .chance: "Chance"
        }
    }
}

extension Int {
    /// "+12", "−5" or "0".
    var signed: String {
        formatted(.number.sign(strategy: .always(includingZero: false)))
    }
}

/// The coloured dot that stands for a player everywhere.
struct PlayerDot: View {
    let player: Player
    var isLeading = false

    var body: some View {
        Circle()
            .fill(player.color)
            .frame(width: 30, height: 30)
            .overlay {
                if isLeading {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                        .foregroundStyle(.white)
                        .accessibilityLabel(Text("Leading"))
                }
            }
    }
}

/// The wide button at the bottom of a game.
struct MainButton: View {
    let title: Text
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            title
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .tint(tint)
        .frame(maxWidth: 640)
        .padding(.horizontal)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(.bar)
        .accessibilityIdentifier("mainButton")
    }
}

extension View {
    /// Keeps lists readable on iPad without leaving a differently coloured gutter.
    func readableList() -> some View {
        frame(maxWidth: 720)
            .frame(maxWidth: .infinity)
            .background(Color(.systemGroupedBackground))
    }
}
