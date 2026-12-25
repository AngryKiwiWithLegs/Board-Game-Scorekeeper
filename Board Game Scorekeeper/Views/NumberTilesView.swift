import SwiftUI

struct NumberTilesView: View {
    let game: Game
    let change: ((inout Game) -> Void) -> Void

    @Environment(\.locale) private var locale
    @State private var addingRound = false
    @State private var editing: Record?

    var body: some View {
        List {
            Section { Scoreboard(game: game) }

            ForEach(Array(game.records.enumerated().reversed()), id: \.element.id) { index, record in
                if case .round(let round) = record.entry {
                    Section("Round \(index + 1)") {
                        Button { editing = record } label: { summary(round) }
                            .buttonStyle(.plain)
                            .swipeActions {
                                Button(locale.text("Delete"), role: .destructive) { change { $0.remove(record.id) } }
                            }
                    }
                }
            }
        }
        .readableList()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            MainButton(title: Text("Score round \(game.records.count + 1)"), tint: game.kind.tint) {
                addingRound = true
            }
        }
        .sheet(isPresented: $addingRound) {
            RoundSheet(players: game.players) { round in
                change { $0.add(.round(round)) }
            }
        }
        .sheet(item: $editing) { record in
            RoundSheet(players: game.players, record: record) { round in
                change { $0.replace(record.id, with: .round(round)) }
            }
        }
    }

    private func summary(_ round: NumberTilesRound) -> some View {
        VStack(spacing: 8) {
            ForEach(game.players) { player in
                HStack {
                    Circle().fill(player.color).frame(width: 10, height: 10)
                    Text(player.name).lineLimit(1)
                    if player.id == round.winner {
                        Image(systemName: "trophy.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                            .accessibilityLabel(Text("Won the round"))
                    }
                    Spacer()
                    Text(round.points(for: player.id).signed)
                        .monospacedDigit()
                        .foregroundStyle(player.id == round.winner ? .primary : .secondary)
                }
            }
        }
        .contentShape(.rect)
    }
}

/// Asks who went out and what the others still hold, then settles the round.
struct RoundSheet: View {
    let players: [Player]
    var record: Record?
    let onSave: (NumberTilesRound) -> Void

    private enum Ending: Hashable {
        case wentOut(UUID)
        case poolEmpty
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var ending: Ending?
    @State private var racks: [UUID: String] = [:]
    @State private var tieWinner: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Section("Who went out?") {
                    ForEach(players) { player in
                        choice(.wentOut(player.id)) {
                            PlayerDot(player: player)
                            Text(player.name).lineLimit(1)
                        }
                        .accessibilityIdentifier("out-\(player.name)")
                    }
                    choice(.poolEmpty) { Text("Nobody, the pool ran out") }
                        .accessibilityIdentifier("out-nobody")
                }

                if ending != nil {
                    LeftoverSection(
                        players: holders,
                        values: $racks,
                        title: "Tiles left in hand",
                        footer: "Add up the numbers on the tiles. A joker counts 30."
                    )
                }

                if tied.count > 1 {
                    Section("Level on the lowest hand. Who wins the round?") {
                        Picker("Winner", selection: $tieWinner) {
                            Text(verbatim: locale.text("Choose")).tag(UUID?.none)
                            ForEach(tied) { Text($0.name).tag(Optional($0.id)) }
                        }
                    }
                }

                if let round {
                    Section("This round") {
                        ForEach(players) { player in
                            LabeledContent(player.name) {
                                Text(round.points(for: player.id).signed)
                                    .monospacedDigit()
                                    .foregroundStyle(player.id == round.winner ? .primary : .secondary)
                            }
                            .accessibilityElement(children: .combine)
                            .accessibilityIdentifier("delta-\(player.name)")
                        }
                    }
                }
            }
            .navigationTitle(locale.text("Score the Round"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let round { onSave(round) }
                        dismiss()
                    }
                    .disabled(round == nil)
                    .accessibilityIdentifier("save")
                }
            }
            .onAppear(perform: loadRecord)
        }
    }

    private func choice(_ value: Ending, @ViewBuilder label: () -> some View) -> some View {
        Button { ending = value } label: {
            HStack(spacing: 12) {
                label()
                Spacer()
                if ending == value {
                    Image(systemName: "checkmark").foregroundStyle(.tint)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(ending == value ? .isSelected : [])
    }

    /// Players who still have tiles to count.
    private var holders: [Player] {
        guard case .wentOut(let winner) = ending else { return players }
        return players.filter { $0.id != winner }
    }

    /// Everyone's leftovers, once all of them are filled in. A player who still holds tiles has at least 1.
    private var leftovers: [UUID: Int]? {
        guard ending != nil else { return nil }
        var result: [UUID: Int] = [:]
        for player in holders {
            guard let value = Int(racks[player.id] ?? ""), 1...NumberTilesRound.maxLeftover ~= value else { return nil }
            result[player.id] = value
        }
        return result
    }

    private var tied: [Player] {
        guard ending == .poolEmpty, let leftovers else { return [] }
        let lowest = NumberTilesRound.lowestRacks(in: leftovers)
        return players.filter { lowest.contains($0.id) }
    }

    private var round: NumberTilesRound? {
        guard let ending, let leftovers else { return nil }
        switch ending {
        case .wentOut(let winner):
            return NumberTilesRound(winner: winner, leftovers: leftovers)
        case .poolEmpty:
            let winner = tied.count == 1 ? tied[0].id : tieWinner
            guard let winner, tied.contains(where: { $0.id == winner }) else { return nil }
            return NumberTilesRound(winner: winner, leftovers: leftovers)
        }
    }

    private func loadRecord() {
        guard ending == nil, case .round(let round)? = record?.entry else { return }
        racks = round.leftovers.mapValues(String.init)
        if round.leftovers[round.winner] == nil {
            ending = .wentOut(round.winner)
        } else {
            ending = .poolEmpty
            tieWinner = round.winner
        }
    }
}

/// One number field per player.
struct LeftoverSection: View {
    let players: [Player]
    @Binding var values: [UUID: String]
    let title: LocalizedStringKey
    let footer: LocalizedStringKey

    var body: some View {
        Section {
            ForEach(players) { player in
                HStack(spacing: 12) {
                    PlayerDot(player: player)
                    Text(player.name).lineLimit(1)
                    Spacer()
                    TextField("0", text: text(for: player.id))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                        .frame(width: 90)
                        .accessibilityLabel(Text(player.name))
                        .accessibilityIdentifier("left-\(player.name)")
                }
            }
        } header: {
            Text(title)
        } footer: {
            Text(footer)
        }
    }

    private func text(for id: UUID) -> Binding<String> {
        Binding {
            values[id] ?? ""
        } set: { new in
            values[id] = String(new.filter { "0"..."9" ~= $0 }.prefix(3))
        }
    }
}

/// The last step of a word game: unplayed letters.
struct WordEndingSheet: View {
    let players: [Player]
    let onFinish: (WordTilesEnding) -> Void

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var wentOut: UUID?
    @State private var letters: [UUID: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Used all their letters", selection: $wentOut) {
                        Text(verbatim: locale.text("Nobody")).tag(UUID?.none)
                        ForEach(players) { Text($0.name).tag(Optional($0.id)) }
                    }
                    .accessibilityIdentifier("wentOut")
                } footer: {
                    Text("They gain the value of everyone else's leftover letters.")
                }

                LeftoverSection(
                    players: players.filter { $0.id != wentOut },
                    values: $letters,
                    title: "Letters left over",
                    footer: "Add up the values on the letters. Leave it empty if nothing is left."
                )
            }
            .navigationTitle(locale.text("Finish Game"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Finish") {
                        let leftovers = letters
                            .filter { $0.key != wentOut }
                            .compactMapValues(Int.init)
                        dismiss()
                        onFinish(WordTilesEnding(wentOut: wentOut, leftovers: leftovers))
                    }
                    .accessibilityIdentifier("confirmFinish")
                }
            }
        }
    }
}
