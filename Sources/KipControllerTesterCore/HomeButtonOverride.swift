import Foundation

/// Whether macOS hands game-controller Home-button presses to this app, or keeps
/// handling them as a system gesture (which opens Games / the Game Overlay).
///
/// On macOS 27+ the user grants apps access through System Settings →
/// Game Controllers → Home Button Overrides. Until the app is listed there, the
/// system keeps consuming the Home button even though the app has already claimed
/// the element with `preferredSystemGestureState = .disabled`.
public enum HomeButtonOverrideStatus: Sendable, Equatable {
    /// The host cannot tell: embedded hosts, mock providers, macOS < 27, or no
    /// controller currently connected.
    case unknown
    /// The system defers Home-button presses to this app.
    case granted
    /// The system still consumes Home-button presses (opens Games / Game Overlay).
    case systemHandled
}
