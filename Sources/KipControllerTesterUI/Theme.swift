import Observation
import SwiftUI

/// Adaptive Liquid Glass colors for both dark and light appearances.
/// Dynamic NSColors resolve from the window's effective NSAppearance, so switching
/// System / Light / Dark refreshes every view immediately. Keep colors here.
public enum KipTheme {
    private static func adaptive(
        light: NSColor,
        dark: NSColor
    ) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
        })
    }

    private static func rgba(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat) -> NSColor {
        NSColor(srgbRed: r, green: g, blue: b, alpha: a)
    }

    public static let backgroundTop = adaptive(
        light: rgba(0.965, 0.973, 0.988, 1),
        dark: rgba(0.19, 0.195, 0.205, 1)
    )
    public static let backgroundBottom = adaptive(
        light: rgba(0.905, 0.925, 0.955, 1),
        dark: rgba(0.105, 0.108, 0.115, 1)
    )

    public static let cardFill = adaptive(
        light: rgba(1, 1, 1, 0.68),
        dark: NSColor.white.withAlphaComponent(0.055)
    )
    public static let cardStroke = adaptive(
        light: NSColor.black.withAlphaComponent(0.09),
        dark: NSColor.white.withAlphaComponent(0.085)
    )
    public static let raisedFill = adaptive(
        light: rgba(1, 1, 1, 0.92),
        dark: NSColor.white.withAlphaComponent(0.09)
    )
    public static let raisedStroke = adaptive(
        light: NSColor.black.withAlphaComponent(0.16),
        dark: NSColor.white.withAlphaComponent(0.22)
    )
    public static let cardCornerRadius: CGFloat = 16

    public static let textPrimary = adaptive(
        light: rgba(0.07, 0.09, 0.13, 0.90),
        dark: NSColor.white.withAlphaComponent(0.92)
    )
    public static let textSecondary = adaptive(
        light: rgba(0.09, 0.11, 0.16, 0.58),
        dark: NSColor.white.withAlphaComponent(0.56)
    )
    public static let textTertiary = adaptive(
        light: rgba(0.11, 0.13, 0.18, 0.38),
        dark: NSColor.white.withAlphaComponent(0.34)
    )

    /// Restrained cool accent used for progress fills and stick markers.
    public static let accent = adaptive(
        light: rgba(0.24, 0.37, 0.55, 1),
        dark: rgba(0.66, 0.73, 0.82, 1)
    )
    public static let controlFill = adaptive(
        light: NSColor.black.withAlphaComponent(0.055),
        dark: NSColor.white.withAlphaComponent(0.08)
    )
    public static let subtleFill = adaptive(
        light: NSColor.black.withAlphaComponent(0.035),
        dark: NSColor.white.withAlphaComponent(0.03)
    )
    public static let diagramFill = adaptive(
        light: NSColor.black.withAlphaComponent(0.025),
        dark: NSColor.white.withAlphaComponent(0.035)
    )
    public static let diagramStroke = adaptive(
        light: NSColor.black.withAlphaComponent(0.12),
        dark: NSColor.white.withAlphaComponent(0.10)
    )
    public static let diagramGrid = adaptive(
        light: NSColor.black.withAlphaComponent(0.075),
        dark: NSColor.white.withAlphaComponent(0.055)
    )
    public static let diagramLine = adaptive(
        light: NSColor.black.withAlphaComponent(0.24),
        dark: NSColor.white.withAlphaComponent(0.22)
    )
    public static let pressedFill = adaptive(
        light: NSColor.black.withAlphaComponent(0.10),
        dark: NSColor.white.withAlphaComponent(0.16)
    )
    public static let pressedStroke = adaptive(
        light: NSColor.black.withAlphaComponent(0.24),
        dark: NSColor.white.withAlphaComponent(0.32)
    )
    public static let selectionRing = adaptive(
        light: NSColor.black.withAlphaComponent(0.74),
        dark: NSColor.white.withAlphaComponent(0.92)
    )
    public static let glassSelectionTint = adaptive(
        light: rgba(0.24, 0.37, 0.55, 0.12),
        dark: rgba(0.66, 0.73, 0.82, 0.12)
    )
    public static let calibrationOutline = adaptive(
        light: NSColor.black.withAlphaComponent(0.48),
        dark: NSColor.white.withAlphaComponent(0.55)
    )
    public static let swatchStroke = adaptive(
        light: NSColor.black.withAlphaComponent(0.24),
        dark: NSColor.white.withAlphaComponent(0.25)
    )

    /// Default highlight for pressed buttons on the controller artwork.
    public static let pressedHighlight = HighlightColor.electricBlue.color
}

/// Selectable accent colors for pressed-button outlines and calibration selection.
public enum HighlightColor: String, CaseIterable, Identifiable, Sendable {
    case electricBlue
    case teal
    case green
    case amber
    case violet

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .electricBlue: L10n.t("电光青蓝", "Electric Blue")
        case .teal: L10n.t("湖水青", "Lake Teal")
        case .green: L10n.t("荧光绿", "Neon Green")
        case .amber: L10n.t("琥珀橙", "Amber")
        case .violet: L10n.t("亮紫", "Violet")
        }
    }

    public var color: Color {
        switch self {
        case .electricBlue: Color(red: 0.122, green: 0.635, blue: 1.0)
        case .teal: Color(red: 0.078, green: 0.722, blue: 0.651)
        case .green: Color(red: 0.18, green: 0.84, blue: 0.48)
        case .amber: Color(red: 0.941, green: 0.541, blue: 0.0)
        case .violet: Color(red: 0.663, green: 0.439, blue: 1.0)
        }
    }
}

/// Shared, persisted highlight color. Read through an `@Observable` store so every tester
/// window (browser, embedded panel, calibration editor) updates immediately.
@MainActor
@Observable
public final class HighlightPalette {
    public static let shared = HighlightPalette()

    private static let storageKey = "controllerHighlightColor"

    public var selection: HighlightColor {
        didSet {
            guard selection != oldValue else { return }
            UserDefaults.standard.set(selection.rawValue, forKey: Self.storageKey)
        }
    }

    public var color: Color { selection.color }

    private init() {
        let saved = UserDefaults.standard.string(forKey: Self.storageKey)
        selection = HighlightColor(rawValue: saved ?? "") ?? .electricBlue
    }
}
