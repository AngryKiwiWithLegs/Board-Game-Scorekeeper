import SwiftUI

@main
struct Board_Game_ScorekeeperApp: App {
    @State private var store: GameStore

    init() {
        #if DEBUG
        // UI tests start from an empty shelf.
        if ProcessInfo.processInfo.arguments.contains("-resetGames") {
            try? FileManager.default.removeItem(at: GameStore.defaultURL)
        }
        #endif
        _store = State(initialValue: GameStore())
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .environment(store)
                .preferredColorScheme(forcedColorScheme)
        }
    }

    /// UI tests ask for dark mode; otherwise the app follows the device.
    private var forcedColorScheme: ColorScheme? {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-darkMode") { return .dark }
        #endif
        return nil
    }
}
