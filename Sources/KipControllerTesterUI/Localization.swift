import AppKit
import Observation
import SwiftUI
import KipControllerTesterCore

/// String lookup used by UI views. Core labels follow the same persisted language.
public enum L10n {
    public static func t(_ zh: String, _ en: String) -> String {
        CoreL10n.t(zh, en)
    }
}

/// Mock devices keep a stable stored name; localize those known names live when the language changes.
public func localizedDeviceName(_ name: String) -> String {
    let lower = name.lowercased()
    if lower.contains("xbox elite") || name.contains("Elite 无线手柄") {
        if lower.contains("series 1") || name.contains("1 代") {
            return L10n.t("Xbox Elite 无线手柄 1 代", "Xbox Elite Wireless Controller Series 1")
        }
        return L10n.t("Xbox Elite 无线手柄 2 代", "Xbox Elite Wireless Controller Series 2")
    }
    return switch name {
    case "Xbox 无线手柄", "Xbox Wireless Controller":
        L10n.t("Xbox 无线手柄", "Xbox Wireless Controller")
    case "DualSense 无线手柄", "DualSense Wireless Controller":
        L10n.t("DualSense 无线手柄", "DualSense Wireless Controller")
    case "Nintendo Switch Pro 手柄", "Nintendo Switch Pro Controller":
        L10n.t("Nintendo Switch Pro 手柄", "Nintendo Switch Pro Controller")
    default:
        name
    }
}

/// Appearance modes offered in the settings window (order matches the segmented control).
public enum AppAppearance: String, CaseIterable, Identifiable, Sendable {
    case light
    case dark
    case system

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .light: L10n.t("明亮", "Light")
        case .dark: L10n.t("暗黑", "Dark")
        case .system: L10n.t("跟随系统", "System")
        }
    }

    public var nsAppearance: NSAppearance? {
        switch self {
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        case .system: nil
        }
    }
}

extension AppLanguage {
    public var title: String {
        switch self {
        case .system: L10n.t("系统默认", "System Default")
        case .simplifiedChinese: "简体中文"
        case .english: "English"
        }
    }
}

/// Persisted language + appearance preferences. Used by the standalone app windows.
@MainActor
@Observable
public final class AppSettings {
    public static let shared = AppSettings()

    private static let languageKey = "appLanguage"
    private static let appearanceKey = "appAppearance"

    public var language: AppLanguage {
        didSet {
            guard language != oldValue else { return }
            UserDefaults.standard.set(language.rawValue, forKey: Self.languageKey)
            LanguageRevision.shared.revision += 1
        }
    }

    public var appearance: AppAppearance {
        didSet {
            guard appearance != oldValue else { return }
            UserDefaults.standard.set(appearance.rawValue, forKey: Self.appearanceKey)
            applyAppearance()
        }
    }

    private init() {
        let defaults = UserDefaults.standard
        language = AppLanguage(rawValue: defaults.string(forKey: Self.languageKey) ?? "") ?? .system
        appearance = AppAppearance(rawValue: defaults.string(forKey: Self.appearanceKey) ?? "") ?? .system
    }

    /// Drives AppKit appearance directly (never via `.preferredColorScheme`) so switching back
    /// to "System" takes effect immediately across every open window.
    public func applyAppearance() {
        let nsAppearance = appearance.nsAppearance
        NSApp?.appearance = nsAppearance
        for window in NSApp?.windows ?? [] {
            window.appearance = nsAppearance
        }
    }
}

// MARK: - Settings UI

public struct SettingsView: View {
    @Bindable var settings = AppSettings.shared

    public init() {}

    public var body: some View {
        Form {
            Picker(L10n.t("应用语言", "Application Language"), selection: $settings.language) {
                ForEach(AppLanguage.allCases) { language in
                    Text(language.title).tag(language)
                }
            }
            .pickerStyle(.menu)

            Picker(L10n.t("外观", "Appearance"), selection: $settings.appearance) {
                ForEach(AppAppearance.allCases) { appearance in
                    Text(appearance.title).tag(appearance)
                }
            }
            .pickerStyle(.segmented)
        }
        .formStyle(.grouped)
        .frame(width: 540, height: 155)
        .background(SettingsWindowBridge())
    }
}

/// Keeps the hosting window's title in sync with the selected app language.
struct WindowTitleBridge: NSViewRepresentable {
    let title: String

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { view.window?.title = title }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { nsView.window?.title = title }
    }
}

private struct SettingsWindowBridge: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { syncWindow(for: view) }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { syncWindow(for: nsView) }
    }

    private func syncWindow(for view: NSView) {
        guard let window = view.window else { return }
        window.title = L10n.t("设置", "Settings")
        AppSettings.shared.applyAppearance()
    }
}

/// Small standalone settings window opened by the gear button in the main top bar.
@MainActor
public final class SettingsWindowController {
    public static let shared = SettingsWindowController()

    private var window: NSWindow?

    private init() {}

    public func show() {
        if window == nil {
            let hosting = NSHostingView(rootView: SettingsView())
            let panel = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 540, height: 155),
                styleMask: [.titled, .closable, .miniaturizable],
                backing: .buffered,
                defer: false
            )
            panel.title = L10n.t("设置", "Settings")
            panel.contentView = hosting
            panel.isReleasedWhenClosed = false
            panel.center()
            window = panel
        }
        AppSettings.shared.applyAppearance()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}


