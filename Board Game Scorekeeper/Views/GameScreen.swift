import SwiftUI

/// One game: scoring while it runs, the result once it is finished.
struct GameScreen: View {
    let gameID: UUID
    @Binding var path: [UUID]

    @Environment(GameStore.self) private var store
    @Environment(\.locale) private var locale
    @AppStorage(Settings.keepAwake) private var keepAwake = true
    @AppStorage(Settings.confetti) private var confetti = true
    @State private var askToFinish = false
    @State private var enterLeftovers = false
    @State private var celebrate = false

    var body: some View {
        if let game = store.game(gameID) {
            content(game)
                .navigationTitle(game.title(in: locale))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { if !game.isFinished { toolbar(game) } }
                .overlay { if celebrate { ConfettiView().allowsHitTesting(false) } }
                .onChange(of: keepAwake && !game.isFinished, initial: true) { _, stayOn in
                    UIApplication.shared.isIdleTimerDisabled = stayOn
                }
                .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
                .sheet(isPresented: $enterLeftovers) {
                    WordEndingSheet(players: game.players) { finish(ending: $0) }
                }
        }
    }

    @ViewBuilder
    private func content(_ game: Game) -> some View {
        if game.isFinished {
            ResultView(game: game) {
                let next = game.rematch()
                store.add(next)
                path = [next.id]
            } onReopen: {
                celebrate = false
                store.update(gameID) { $0.reopen() }
            } onHome: {
                path = []
            }
        } else {
            switch game.kind {
            case .wordTiles, .custom:
                TurnGameView(game: game, change: change)
            case .numberTiles:
                NumberTilesView(game: game, change: change)
            case .fiveDice:
                DiceGameView(game: game, change: change) { finish(ending: nil) }
            }
        }
    }

    @ToolbarContentBuilder
    private func toolbar(_ game: Game) -> some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Button {
                change { $0.undoLast() }
            } label: {
                Label("Undo last entry", systemImage: "arrow.uturn.backward")
            }
            .disabled(game.records.isEmpty)
            .accessibilityIdentifier("undo")

            Button("Finish") {
                if game.kind == .wordTiles { enterLeftovers = true } else { askToFinish = true }
            }
            .disabled(game.records.isEmpty)
            .accessibilityIdentifier("finish")
            // Attached here so the bubble points at this button instead of covering the scores.
            .confirmationDialog(locale.text("Finish this game?"), isPresented: $askToFinish, titleVisibility: .visible) {
                Button(locale.text("Finish Game")) { finish(ending: nil) }
            }
        }
    }

    private func change(_ edit: (inout Game) -> Void) {
        store.update(gameID, edit)
    }

    private func finish(ending: WordTilesEnding?) {
        store.update(gameID) { $0.finish(wordEnding: ending) }
        celebrate = confetti
    }
}

/// Every player with their total, always in seating order so nobody jumps around.
struct Scoreboard: View {
    let game: Game
    var onTap: ((Player) -> Void)?

    var body: some View {
        let leaders = game.leaders
        let next = game.nextPlayer
        ForEach(game.players) { player in
            Group {
                if let onTap {
                    Button { onTap(player) } label: {
                        row(player, isNext: next == player, isLeading: leaders.contains(player.id))
                    }
                    .buttonStyle(.plain)
                } else {
                    row(player, isNext: next == player, isLeading: leaders.contains(player.id))
                }
            }
            .listRowBackground(next == player ? player.color.opacity(0.16) : Color(.secondarySystemGroupedBackground))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("score-\(player.name)")
        }
        .animation(.default, value: game.records)
    }

    private func row(_ player: Player, isNext: Bool, isLeading: Bool) -> some View {
        HStack(spacing: 12) {
            PlayerDot(player: player, isLeading: isLeading)
            Text(player.name)
                .font(.body.weight(isNext ? .semibold : .regular))
                .lineLimit(1)
            if isNext {
                Text("Next")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(player.color, in: .capsule)
            }
            Spacer()
            Text(game.total(for: player.id), format: .number)
                .font(.title2.weight(.bold))
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .contentShape(.rect)
    }
}
