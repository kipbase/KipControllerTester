import Observation
import SwiftUI

/// Colors for the locked calm dark Liquid Glass design
/// (see `docs/design/ui-mockup-calm.png`). Keep every color here; don't hard-code
/// colors in individual views.
public enum KipTheme {
    public static let backgroundTop = Color(red: 0.19, green: 0.195, blue: 0.205)
    public static let backgroundBottom = Color(red: 0.105, green: 0.108, blue: 0.115)

    public static let cardFill = Color.white.opacity(0.055)
    public static let cardStroke = Color.white.opacity(0.085)
    public static let raisedFill = Color.white.opacity(0.09)
    public static let raisedStroke = Color.white.opacity(0.22)
    public static let cardCornerRadius: CGFloat = 16

    public static let textPrimary = Color.white.opacity(0.92)
    public static let textSecondary = Color.white.opacity(0.56)
    public static let textTertiary = Color.white.opacity(0.34)

    /// Restrained cool accent used for progress fills and stick markers.
    public static let accent = Color(red: 0.66, green: 0.73, blue: 0.82)
    public static let controlFill = Color.white.opacity(0.08)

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
        case .electricBlue: "电光青蓝"
        case .teal: "湖水青"
        case .green: "荧光绿"
        case .amber: "琥珀橙"
        case .violet: "亮紫"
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
