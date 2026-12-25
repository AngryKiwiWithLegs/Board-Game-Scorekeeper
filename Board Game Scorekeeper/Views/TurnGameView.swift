import SwiftUI

/// Word tiles and custom games: points are added turn by turn.
struct TurnGameView: View {
    let game: Game
    let change: ((inout Game) -> Void) -> Void

    private struct Editing: Identifiable {
        let id = UUID()
        let player: Player
        var record: Record?
    }

    @Environment(\.locale) private var locale
    @State private var editing: Editing?

    var body: some View {
        List {
            Section {
                Scoreboard(game: game) { editing = Editing(player: $0) }
            } footer: {
                if game.records.isEmpty {
                    Text("Playing out of turn? Tap any player to add points for them.")
                } else if game.lowestWins {
                    Text("Lowest score wins.")
                }
            }

            if !game.records.isEmpty {
                Section("Turns") {
                    ForEach(game.records.reversed()) { record in
                        row(record)
                    }
                }
            }
        }
        .readableList()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let next = game.nextPlayer {
                MainButton(title: Text("Add points for \(next.name)"), tint: game.kind.tint) {
                    editing = Editing(player: next)
                }
            }
        }
        .sheet(item: $editing) { editing in
            PointsSheet(game: game, player: editing.player, record: editing.record) { entry in
                change { game in
                    if let record = editing.record {
                        game.replace(record.id, with: entry)
                    } else {
                        game.add(entry)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ record: Record) -> some View {
        if case .turn(let id, let points, let usedAllTiles) = record.entry, let player = game.player(id) {
            Button { editing = Editing(player: player, record: record) } label: {
                HStack {
                    Circle().fill(player.color).frame(width: 10, height: 10)
                    Text(player.name).lineLimit(1)
                    if usedAllTiles {
                        Text("All tiles")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if points == 0 && !usedAllTiles {
                        Text("Pass").foregroundStyle(.secondary)
                    } else {
                        Text(game.points(in: record, for: id).signed).monospacedDigit()
                    }
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .swipeActions {
                Button(locale.text("Delete"), role: .destructive) { change { $0.remove(record.id) } }
            }
        }
    }
}

/// The keypad. It only appears while a score is being entered.
struct PointsSheet: View {
    let game: Game
    let player: Player
    let record: Record?
    let onSave: (Record.Entry) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var digits = ""
    @State private var isNegative = false
    @State private var usedAllTiles = false

    private var maxDigits: Int { game.kind == .custom ? 7 : 4 }
    private var points: Int { (Int(digits) ?? 0) * (isNegative ? -1 : 1) }
    private var turnTotal: Int { points + (usedAllTiles ? Game.allTilesBonus : 0) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                HStack {
                    PlayerDot(player: player)
                    Text(player.name).font(.headline).lineLimit(1)
                    Spacer()
                    Button("Cancel") { dismiss() }
                }

                Text(turnTotal, format: .number)
                    .font(.system(size: 52, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("entry")

                if game.kind == .wordTiles {
                    Toggle("Used all seven tiles, +50", isOn: $usedAllTiles)
                        .accessibilityIdentifier("allTiles")
                }

                Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                    ForEach([[1, 2, 3], [4, 5, 6], [7, 8, 9]], id: \.self) { numbers in
                        GridRow { ForEach(numbers, id: \.self) { digitKey($0) } }
                    }
                    GridRow {
                        if game.kind == .custom {
                            key(id: "sign", action: { isNegative.toggle() }) {
                                Image(systemName: "plus.forwardslash.minus")
                            }
                            .accessibilityLabel(Text("Plus or minus"))
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                        digitKey(0)
                        key(id: "delete", action: { _ = digits.popLast() }) {
                            Image(systemName: "delete.left")
                        }
                        .accessibilityLabel(Text("Delete digit"))
                    }
                }

                HStack(spacing: 10) {
                    Button {
                        save(points: 0, usedAllTiles: false)
                    } label: {
                        Text("Pass, 0 points").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("pass")

                    Button {
                        save(points: points, usedAllTiles: usedAllTiles)
                    } label: {
                        Text("Save").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(game.kind.tint)
                    .disabled(digits.isEmpty)
                    .accessibilityIdentifier("save")
                }
                .controlSize(.large)
            }
            .padding(20)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(game.kind == .wordTiles ? 540 : 495), .large])
        .onAppear(perform: loadRecord)
    }

    private func digitKey(_ digit: Int) -> some View {
        key(id: "\(digit)") {
            let next = digits == "0" ? "\(digit)" : digits + "\(digit)"
            if next.count <= maxDigits { digits = next }
        } label: {
            Text(digit, format: .number)
        }
    }

    private func key(id: String, action: @escaping () -> Void, @ViewBuilder label: () -> some View) -> some View {
        Button(action: action) {
            label()
                .font(.title2.weight(.medium))
                .frame(maxWidth: .infinity)
                .frame(height: 36)
        }
        .buttonStyle(.bordered)
        .tint(.primary)
        .accessibilityIdentifier("key-\(id)")
    }

    private func loadRecord() {
        guard case .turn(_, let points, let allTiles)? = record?.entry else { return }
        digits = "\(abs(points))"
        isNegative = points < 0
        usedAllTiles = allTiles
    }

    private func save(points: Int, usedAllTiles: Bool) {
        onSave(.turn(player: player.id, points: points, usedAllTiles: usedAllTiles))
        dismiss()
    }
}
