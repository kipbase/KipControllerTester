import Foundation
import Observation

/// User-selectable application language. Persisted under `appLanguage` in UserDefaults.
public enum AppLanguage: String, CaseIterable, Identifiable, Sendable {
    case system
    case simplifiedChinese = "zh-Hans"
    case english = "en"

    public var id: String { rawValue }

    /// Language currently in effect. A host-provided override (embedded usage, see
    /// `LanguageRevision.override`) wins over the persisted settings value.
    public static var selected: AppLanguage {
        if let override = LanguageRevision.shared.override {
            return override
        }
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

    /// Language forced by the host app when the tester UI is embedded (e.g. KipDeck passes its
    /// own settings language so both apps look identical). `nil` restores the standalone behavior
    /// of reading the persisted `appLanguage` setting. Changing it bumps `revision` so every
    /// visible tester view re-evaluates its labels immediately.
    public var override: AppLanguage? {
        didSet {
            guard override != oldValue else { return }
            revision += 1
        }
    }

    private init() {}
}

extension AppLanguage {
    /// Sets or clears the host language override. Call from the main actor when embedding.
    @MainActor
    public static func setOverride(_ language: AppLanguage?) {
        LanguageRevision.shared.override = language
    }
}

/// Lightweight string lookup shared by Core labels and UI views.
public enum CoreL10n {
    public static func t(_ zh: String, _ en: String) -> String {
        _ = LanguageRevision.shared.revision
        return AppLanguage.isEnglish ? en : zh
    }
}
