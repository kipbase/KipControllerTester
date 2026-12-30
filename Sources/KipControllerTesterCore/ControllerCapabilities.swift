import Foundation
import GameController

/// A haptic actuator location the tester can drive independently.
public enum ControllerRumbleLocation: String, CaseIterable, Sendable, Codable {
    /// Whole controller (`GCHapticsLocality.default`).
    case whole
    case leftHandle
    case rightHandle
    case leftTrigger
    case rightTrigger
}

extension ControllerRumbleLocation {
    var locality: GCHapticsLocality {
        switch self {
        case .whole: .default
        case .leftHandle: .leftHandle
        case .rightHandle: .rightHandle
        case .leftTrigger: .leftTrigger
        case .rightTrigger: .rightTrigger
        }
    }

    /// Maps the device's reported haptic localities to tester locations.
    /// Empty input (no `controller.haptics`) means rumble is unavailable on this connection.
    public static func supported(from localities: Set<GCHapticsLocality>) -> Set<ControllerRumbleLocation> {
        guard !localities.isEmpty else { return [] }
        var result: Set<ControllerRumbleLocation> = [.whole]
        if localities.contains(.leftHandle) { result.insert(.leftHandle) }
        if localities.contains(.rightHandle) { result.insert(.rightHandle) }
        if localities.contains(.leftTrigger) { result.insert(.leftTrigger) }
        if localities.contains(.rightTrigger) { result.insert(.rightTrigger) }
        return result
    }
}

/// Capabilities reported by the input provider for one device.
/// UI must be driven by these flags so partial providers (e.g. KipDeck's adapter) degrade gracefully.
public struct ControllerCapabilities: Equatable, Sendable {
    public var buttons: Set<ControllerButton>
    public var rumbleLocations: Set<ControllerRumbleLocation>
    public var hasTouchpad: Bool
    public var hasMotion: Bool

    public init(
        buttons: Set<ControllerButton> = [],
        rumbleLocations: Set<ControllerRumbleLocation> = [],
        hasTouchpad: Bool = false,
        hasMotion: Bool = false
    ) {
        self.buttons = buttons
        self.rumbleLocations = rumbleLocations
        self.hasTouchpad = hasTouchpad
        self.hasMotion = hasMotion
    }

    /// Standard buttons of an extended Xbox profile (no Share / paddles).
    public static let xboxStandardButtons: Set<ControllerButton> = [
        .a, .b, .x, .y,
        .dpadUp, .dpadDown, .dpadLeft, .dpadRight,
        .leftShoulder, .rightShoulder,
        .leftThumb, .rightThumb,
        .menu, .view, .home,
    ]

    /// Xbox Series X|S capabilities: standard buttons + Share.
    public static let xboxSeriesX = ControllerCapabilities(
        buttons: xboxStandardButtons.union([.share]),
        rumbleLocations: [.whole]
    )
}
