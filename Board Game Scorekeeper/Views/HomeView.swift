import SwiftUI

struct HomeView: View {
    @Environment(GameStore.self) private var store
    @Environment(\.locale) private var locale
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var path: [UUID] = []
    @State private var setup: GameKind?
    @State private var showSettings = false

    /// One row of four where there is room, otherwise two by two.
    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: 12), count: sizeClass == .regular ? 4 : 2)
    }

    var body: some View {
        @Bindable var store = store
        NavigationStack(path: $path) {
            List {
                if !store.ongoing.isEmpty {
                    Section("Continue") { rows(store.ongoing) }
                }

                Section("New Game") {
                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(GameKind.allCases) { kind in
                            Button { setup = kind } label: { KindCard(kind: kind) }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("new-\(kind.rawValue)")
                        }
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                if !store.finished.isEmpty {
                    Section("Finished") { rows(store.finished) }
                }
            }
            .navigationTitle(locale.text("Scorekeeper"))
            .navigationDestination(for: UUID.self) { id in
                GameScreen(gameID: id, path: $path)
            }
            .toolbar {
                Button { showSettings = true } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .accessibilityIdentifier("settings")
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(item: $setup) { kind in
                SetupView(kind: kind) { game in
                    store.add(game)
                    setup = nil
                    path = [game.id]
                }
            }
            .alert(locale.text("Couldn't save"), isPresented: $store.saveFailed) {
                Button(locale.text("OK"), role: .cancel) {}
            } message: {
                Text(verbatim: locale.text("The latest change is not stored yet. Free up some space on this device and make another change to try again."))
            }
        }
    }

    private func rows(_ games: [Game]) -> some View {
        ForEach(games) { game in
            NavigationLink(value: game.id) { GameRow(game: game) }
                .swipeActions {
                    Button(locale.text("Delete"), role: .destructive) { store.delete(game.id) }
                }
        }
    }
}

private struct KindCard: View {
    let kind: GameKind

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: kind.symbol)
                .font(.title)
                .frame(height: 34)
            Spacer(minLength: 4)
            Text(kind.name)
                .font(.headline)
            Text(kind.summary)
                .font(.caption)
                .opacity(0.9)
                .lineLimit(2, reservesSpace: true)
        }
        .multilineTextAlignment(.leading)
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(kind.tint.gradient, in: .rect(cornerRadius: 16))
        .contentShape(.rect(cornerRadius: 16))
    }
}

private struct GameRow: View {
    let game: Game

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: game.kind.symbol)
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(game.kind.tint.gradient, in: .rect(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(game.title(in: locale))
                    .font(.headline)
                    .lineLimit(1)
                Text(scores)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text(game.updatedAt, format: .dateTime.month().day())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var scores: String {
        game.standings.map { "\($0.player.name) \($0.total)" }.joined(separator: " · ")
    }
}
