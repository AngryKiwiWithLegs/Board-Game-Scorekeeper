import SwiftUI

@main
struct Board_Game_ScorekeeperApp: App {
    @State private var store: GameStore

    init() {
        #if DEBUG
        // UI tests start from an empty shelf.
        if ProcessInfo.processInfo.arguments.contains("-resetGames") {
            try? FileManager.default.removeItem(at: GameStore.defaultURL)
            for key in [Settings.language, Settings.appearance, Settings.keepAwake, Settings.confetti] {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        #endif
        // The language switch: the chosen side is lit, the other one dimmed.
        let segments = UISegmentedControl.appearance()
        segments.selectedSegmentTintColor = .systemBlue
        segments.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        segments.setTitleTextAttributes([.foregroundColor: UIColor.secondaryLabel], for: .normal)

        _store = State(initialValue: GameStore())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}
