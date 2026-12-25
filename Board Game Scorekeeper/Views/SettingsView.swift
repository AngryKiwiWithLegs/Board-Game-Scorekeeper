import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(GameStore.self) private var store
    @AppStorage(Settings.language) private var language = AppLanguage.system
    @AppStorage(Settings.appearance) private var appearance = Appearance.system
    @AppStorage(Settings.keepAwake) private var keepAwake = true
    @AppStorage(Settings.confetti) private var confetti = true
    @State private var askToDelete = false

    var body: some View {
        NavigationStack {
            Form {
                // A switch with two sides. It sits on the page itself; a row would add one more background.
                Section("Language") {
                    Picker("Language", selection: Binding { language.shown } set: { language = $0 }) {
                        Text(verbatim: "中文").tag(AppLanguage.chinese)
                        Text(verbatim: "English").tag(AppLanguage.english)
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("language")
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }

                // Settings of different kinds each get their own card.
                Section {
                    Picker("Appearance", selection: $appearance) {
                        Text(verbatim: locale.text("System")).tag(Appearance.system)
                        Text(verbatim: locale.text("Light")).tag(Appearance.light)
                        Text(verbatim: locale.text("Dark")).tag(Appearance.dark)
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("appearance")
                }

                Section {
                    Toggle("Keep the screen on during games", isOn: $keepAwake)
                }

                Section {
                    Toggle("Confetti for the winner", isOn: $confetti)
                }

                Section {
                    Button("Delete All Games", role: .destructive) { askToDelete = true }
                        .disabled(store.games.isEmpty)
                        .accessibilityIdentifier("deleteAll")
                } header: {
                    Text("Games")
                } footer: {
                    Text("Games are stored only on this device.")
                }

                Section {
                    NavigationLink("Scoring Rules") { RulesView() }
                        .accessibilityIdentifier("rules")
                }

                Section {
                    NavigationLink { AboutView() } label: {
                        LabeledContent("About") { Text(verbatim: AppInfo.version) }
                    }
                    .accessibilityIdentifier("about")
                }
            }
            .listSectionSpacing(.compact)
            .navigationTitle(locale.text("Settings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("done")
                }
            }
            .alert(locale.text("Delete all games?"), isPresented: $askToDelete) {
                Button(locale.text("Delete"), role: .destructive) { store.deleteAll() }
                Button(locale.text("Cancel"), role: .cancel) {}
            } message: {
                Text(verbatim: locale.text("Ongoing and finished games are removed. This can't be undone."))
            }
        }
    }
}

/// How the app reads the rules, so the table can settle an argument on the spot.
struct RulesView: View {
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            Section {
                Text("Using all seven tiles in one turn adds 50 points.")
                Text("At the end, everyone loses the value of their leftover letters. Whoever used all their letters gains what the others lost.")
            } header: {
                Text(GameKind.wordTiles.name)
            }
            Section {
                Text("63 points or more in ones to sixes adds 35.")
                Text("Full house 25, small straight 30, large straight 40, 5 of a kind 50.")
                Text("After scoring 50 for 5 of a kind, each further one adds 100. It can also count as a full house or straight once the box for its number is filled.")
            } header: {
                Text(GameKind.fiveDice.name)
            }
            Section {
                Text("Whoever goes out gains the value of all tiles the others still hold. The others lose their own.")
                Text("If the pool runs out, the lowest hand wins and only the difference to it counts.")
                Text("A joker left in hand counts 30.")
            } header: {
                Text(GameKind.numberTiles.name)
            }
            Section {
                Text("The highest or lowest total wins, as chosen at the start.")
            } header: {
                Text(GameKind.custom.name)
            }
            Section("All Games") {
                Text("Players with the same total share the place.")
            }
        }
        .navigationTitle(locale.text("Scoring Rules"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AboutView: View {
    @Environment(\.locale) private var locale

    var body: some View {
        List {
            Section {
                VStack(spacing: 8) {
                    Image("AppLogo")
                        .resizable()
                        .frame(width: 88, height: 88)
                        .clipShape(.rect(cornerRadius: 20))
                        .accessibilityHidden(true)
                    Text("Scorekeeper")
                        .font(.title2.bold())
                    Text("Version \(AppInfo.version) (\(AppInfo.build))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("version")
                }
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.clear)
            }

            Section {
                Link(destination: AppInfo.source) {
                    Label("Source Code", systemImage: "chevron.left.forwardslash.chevron.right")
                }
                Link(destination: AppInfo.issues) {
                    Label("Report a Problem", systemImage: "exclamationmark.bubble")
                }
                LabeledContent("License") { Text(verbatim: "MIT") }
            }

            Section("Privacy") {
                Text("No account, no network, no tracking. Your games never leave this device.")
            }

            Section {
            } footer: {
                Text("An independent app, not affiliated with the makers of any board game.")
            }
        }
        .navigationTitle(locale.text("About"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum AppInfo {
    static let source = URL(string: "https://github.com/AngryKiwiWithLegs/Board-Game-Scorekeeper")!
    static let issues = source.appending(path: "issues")

    static var version: String { value(for: "CFBundleShortVersionString") }
    static var build: String { value(for: "CFBundleVersion") }

    private static func value(for key: String) -> String {
        Bundle.main.object(forInfoDictionaryKey: key) as? String ?? "–"
    }
}
