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

    /// Green highlight for pressed buttons on the controller artwork. Reads clearly on both
    /// the white DualSense shell and the dark Xbox shell.
    public static let pressedHighlight = Color(red: 0.18, green: 0.84, blue: 0.48)
}
