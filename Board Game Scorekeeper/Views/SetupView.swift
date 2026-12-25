import SwiftUI

struct SetupView: View {
    let kind: GameKind
    let onStart: (Game) -> Void

    private struct Seat: Identifiable {
        let id = UUID()
        var name = ""
        let colorIndex: Int
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @State private var gameName = ""
    @State private var lowestWins = false
    @State private var seats = [Seat(colorIndex: 0), Seat(colorIndex: 1)]
    @FocusState private var focus: UUID?

    var body: some View {
        NavigationStack {
            Form {
                if kind == .custom {
                    Section("Game") {
                        TextField(locale.text("Game name"), text: $gameName)
                            .accessibilityIdentifier("gameName")
                        Picker("Who wins", selection: $lowestWins) {
                            Text(verbatim: locale.text("Highest score")).tag(false)
                            Text(verbatim: locale.text("Lowest score")).tag(true)
                        }
                        .pickerStyle(.menu)
                        .accessibilityIdentifier("whoWins")
                    }
                }

                Section {
                    ForEach($seats) { $seat in
                        HStack(spacing: 12) {
                            Circle()
                                .fill(Player.colors[seat.colorIndex])
                                .frame(width: 24, height: 24)
                            TextField(placeholder(for: seat), text: $seat.name)
                                .focused($focus, equals: seat.id)
                                .submitLabel(.next)
                                .onSubmit { focusNext(after: seat.id) }
                                .accessibilityIdentifier("player-\(index(of: seat))")
                            if seats.count > Game.playerRange.lowerBound {
                                Button {
                                    seats.removeAll { $0.id == seat.id }
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.borderless)
                                .accessibilityLabel(Text("Remove player"))
                            }
                        }
                    }
                    .onMove { seats.move(fromOffsets: $0, toOffset: $1) }

                    if seats.count < Game.playerRange.upperBound {
                        Button {
                            addSeat()
                        } label: {
                            Label("Add player", systemImage: "plus.circle.fill")
                        }
                        .accessibilityIdentifier("addPlayer")
                    }
                } header: {
                    Text("Players")
                } footer: {
                    Text("Seat them in turn order. Touch and hold a player to move them.")
                }
            }
            .navigationTitle(locale.text(kind.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") { start() }
                        .accessibilityIdentifier("start")
                }
            }
        }
    }

    private func index(of seat: Seat) -> Int {
        seats.firstIndex { $0.id == seat.id } ?? 0
    }

    private func placeholder(for seat: Seat) -> String {
        locale.text("Player \(index(of: seat) + 1)")
    }

    private func addSeat() {
        let used = Set(seats.map(\.colorIndex))
        let free = Player.colors.indices.first { !used.contains($0) } ?? 0
        let seat = Seat(colorIndex: free)
        seats.append(seat)
        focus = seat.id
    }

    private func focusNext(after id: UUID) {
        guard let seat = seats.firstIndex(where: { $0.id == id }) else { return }
        focus = seat + 1 < seats.count ? seats[seat + 1].id : nil
    }

    private func start() {
        let players = seats.map { seat in
            let name = seat.name.trimmingCharacters(in: .whitespacesAndNewlines)
            return Player(name: name.isEmpty ? placeholder(for: seat) : name, colorIndex: seat.colorIndex)
        }
        let title = gameName.trimmingCharacters(in: .whitespacesAndNewlines)
        onStart(Game(
            kind: kind,
            customName: title.isEmpty ? locale.text("Custom Game") : title,
            lowestWins: kind == .custom && lowestWins,
            players: players
        ))
    }
}
