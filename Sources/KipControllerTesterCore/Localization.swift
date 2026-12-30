import Foundation
import Observation

/// User-selectable application language. Persisted under `appLanguage` in UserDefaults.
public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    public var id: String { rawValue }

    /// Language currently stored by the settings window.
    public static var selected: AppLanguage {
        guard let raw = UserDefaults.standard.string(forKey: "appLanguage"),
              let value = AppLanguage(rawValue: raw) else {
            return .system
        }
        return value
    }

    /// Resolves `.system` from the user's preferred languages (Chinese → zh-Hans, otherwise English).
    public static var isEnglish: Bool {
        switch selected {
        case .english:
            return true
        case .simplifiedChinese:
            return false
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "en"
            return !preferred.lowercased().hasPrefix("zh")
        }
    }
}

/// Observable revision bumped whenever the app language changes. Reading it inside a
/// SwiftUI body makes every localized label re-evaluate immediately.
@Observable
public final class LanguageRevision: @unchecked Sendable {
    public static let shared = LanguageRevision()
    public var revision = 0
    private init() {}
}

/// Lightweight string lookup shared by Core labels and UI views.
public enum CoreL10n {
    public static func t(_ zh: String, _ en: String) -> String {
        _ = LanguageRevision.shared.revision
        return AppLanguage.isEnglish ? en : zh
    }
}
