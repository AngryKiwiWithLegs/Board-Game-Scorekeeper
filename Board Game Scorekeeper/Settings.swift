import SwiftUI

/// Keys and choices behind the settings screen. Views read them with `@AppStorage`.
enum Settings {
    static let language = "language"
    static let appearance = "appearance"
    static let keepAwake = "keepAwake"
    static let confetti = "confetti"
}

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case chinese = "zh-Hans"
    case english = "en"

    var id: String { rawValue }

    var locale: Locale {
        self == .system ? .current : Locale(identifier: rawValue)
    }

    /// The side of the language switch that is lit. Until someone picks a side, that is the
    /// language the device already shows the app in.
    var shown: AppLanguage {
        guard self == .system else { return self }
        return Bundle.main.preferredLocalizations.first?.hasPrefix("zh") == true ? .chinese : .english
    }
}

enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    /// Set on the windows rather than with `preferredColorScheme`, which can't return
    /// an open sheet to the system look.
    @MainActor
    func apply() {
        let style: UIUserInterfaceStyle = switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.overrideUserInterfaceStyle = style }
        }
    }
}

extension Locale {
    /// A text in the language chosen in the app.
    ///
    /// `Text` follows the environment's locale by itself. Titles, alerts, dialogs and swipe
    /// buttons are drawn by UIKit, which would use the device language, so they take this instead.
    func text(_ resource: LocalizedStringResource) -> String {
        var copy = resource
        copy.locale = self
        return String(localized: copy)
    }
}

/// Applies the settings to everything below it.
struct RootView: View {
    @AppStorage(Settings.language) private var language = AppLanguage.system
    @AppStorage(Settings.appearance) private var appearance = Appearance.system

    var body: some View {
        HomeView()
            .environment(\.locale, language.locale)
            .onAppear { appearance.apply() }
            .onChange(of: appearance) { appearance.apply() }
    }
}
