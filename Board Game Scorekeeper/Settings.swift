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

extension LocalizedStringResource {
    /// The text in the language chosen in the app, for places that need a plain `String`.
    func string(in locale: Locale) -> String {
        var copy = self
        copy.locale = locale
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
