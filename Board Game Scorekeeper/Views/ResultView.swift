import SwiftUI

struct ResultView: View {
    let game: Game
    let onRematch: () -> Void
    let onReopen: () -> Void
    let onHome: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        let standings = game.standings
        let winners = standings.filter { $0.rank == 1 }.map(\.player)
        List {
            Section {
                VStack(spacing: 10) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(.yellow.gradient)
                        .accessibilityHidden(true)
                    headline(winners)
                        .font(.title.bold())
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("winner")
                    if game.lowestWins {
                        Text("Lowest score wins.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }

            Section("Final Scores") {
                ForEach(standings) { standing in
                    HStack(spacing: 12) {
                        Text(standing.rank, format: .number)
                            .font(.headline)
                            .foregroundStyle(.secondary)
                            .frame(minWidth: 20)
                        PlayerDot(player: standing.player, isLeading: standing.rank == 1)
                        Text(standing.player.name).lineLimit(1)
                        Spacer()
                        if let ending = game.wordEnding, ending.points(for: standing.id) != 0 {
                            Text("Letters \(ending.points(for: standing.id).signed)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(standing.total, format: .number)
                            .font(.title2.weight(.bold))
                            .monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("final-\(standing.player.name)")
                }
            }

            Section {
                Button("Back to Home", action: onHome)
                    .accessibilityIdentifier("home")
                Button("Correct the Scores", action: onReopen)
                    .accessibilityIdentifier("reopen")
            }
        }
        .readableList()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MainButton(title: Text("Play Again"), tint: game.kind.tint, action: onRematch)
        }
    }

    private func headline(_ winners: [Player]) -> Text {
        let names = winners.map(\.name).formatted(.list(type: .and).locale(locale))
        return winners.count == 1 ? Text("\(names) wins!") : Text("\(names) share first place")
    }
}

/// A short burst of confetti, skipped when Reduce Motion is on.
struct ConfettiView: View {
    private struct Piece {
        let x = Double.random(in: 0...1)
        let delay = Double.random(in: 0...0.6)
        let speed = Double.random(in: 0.8...1.3)
        let spin = Double.random(in: -6...6)
        let color = Player.colors.randomElement()!
    }

    private static let duration = 2.6

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pieces = (0..<60).map { _ in Piece() }
    @State private var start = Date.now
    @State private var isDone = false

    var body: some View {
        if !reduceMotion && !isDone {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let time = timeline.date.timeIntervalSince(start)
                    for piece in pieces where time > piece.delay {
                        let progress = (time - piece.delay) / Self.duration * piece.speed
                        var copy = context
                        copy.opacity = max(0, 1 - progress)
                        copy.translateBy(x: piece.x * size.width, y: progress * size.height * 1.2 - 20)
                        copy.rotate(by: .radians(piece.spin * time))
                        copy.fill(Path(CGRect(x: -4, y: -7, width: 8, height: 14)), with: .color(piece.color))
                    }
                }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
            .task {
                try? await Task.sleep(for: .seconds(Self.duration + 0.6))
                isDone = true
            }
        }
    }
}
