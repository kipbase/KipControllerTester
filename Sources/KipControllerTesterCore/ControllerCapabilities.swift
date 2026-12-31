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

/// Which adaptive trigger of a DualSense is being configured.
public enum AdaptiveTriggerSide: String, CaseIterable, Sendable, Codable {
    case left
    case right

    public func label(for brand: ControllerBrand) -> String {
        brand.triggerLabel(left: self == .left)
    }
}

/// Adaptive trigger effect applied through `GCDualSenseAdaptiveTrigger`.
/// Position and strength values are normalized to `0...1`.
public enum AdaptiveTriggerEffect: Equatable, Sendable {
    case off
    case feedback(startPosition: Float, resistiveStrength: Float)
    case weapon(startPosition: Float, endPosition: Float, resistiveStrength: Float)
    case vibration(startPosition: Float, amplitude: Float, frequency: Float)
    case slopeFeedback(startPosition: Float, endPosition: Float, startStrength: Float, endStrength: Float)
}

/// RGB lightbar color written to `GCDeviceLight`.
public struct LightbarColor: Equatable, Hashable, Sendable {
    public var red: Float
    public var green: Float
    public var blue: Float

    public init(red: Float, green: Float, blue: Float) {
        self.red = red
        self.green = green
        self.blue = blue
    }
}

/// Capabilities reported by the input provider for one device.
/// UI must be driven by these flags so partial providers (e.g. KipDeck's adapter) degrade gracefully.
public struct ControllerCapabilities: Equatable, Sendable {
    public var buttons: Set<ControllerButton>
    public var rumbleLocations: Set<ControllerRumbleLocation>
    public var hasTouchpad: Bool
    public var hasMotion: Bool
    /// DualSense adaptive trigger resistance (`GCDualSenseAdaptiveTrigger`).
    public var hasAdaptiveTriggers: Bool
    /// Controller lightbar color (`GCDeviceLight`).
    public var hasLightbar: Bool
    /// Additional buttons exposed by `GCPhysicalInputProfile` beyond the standard layout.
    public var extraButtons: [ExtraButton]

    public init(
        buttons: Set<ControllerButton> = [],
        rumbleLocations: Set<ControllerRumbleLocation> = [],
        hasTouchpad: Bool = false,
        hasMotion: Bool = false,
        hasAdaptiveTriggers: Bool = false,
        hasLightbar: Bool = false,
        extraButtons: [ExtraButton] = []
    ) {
        self.buttons = buttons
        self.rumbleLocations = rumbleLocations
        self.hasTouchpad = hasTouchpad
        self.hasMotion = hasMotion
        self.hasAdaptiveTriggers = hasAdaptiveTriggers
        self.hasLightbar = hasLightbar
        self.extraButtons = extraButtons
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

    /// Official Xbox Elite buttons: standard layout, Share (Series 2) and the four paddles.
    public static let xboxElitePaddles: Set<ControllerButton> = [
        .paddle1, .paddle2, .paddle3, .paddle4,
    ]

    /// DualSense buttons exposed by `GCDualSenseGamepad`: face buttons, d-pad, L1/R1, L3/R3,
    /// Options (menu), Create (view), PS (home) and the touchpad click.
    public static let dualSenseButtons: Set<ControllerButton> = [
        .a, .b, .x, .y,
        .dpadUp, .dpadDown, .dpadLeft, .dpadRight,
        .leftShoulder, .rightShoulder,
        .leftThumb, .rightThumb,
        .menu, .view, .home, .touchpad,
    ]

    public static let dualSense = ControllerCapabilities(
        buttons: dualSenseButtons,
        rumbleLocations: [.whole],
        hasTouchpad: true,
        hasMotion: true,
        hasAdaptiveTriggers: true,
        hasLightbar: true
    )
    /// Switch Pro buttons exposed by `GCExtendedGamepad`: face buttons, d-pad, L/R, L3/R3,
    /// Minus (options), Plus (menu), Home, and Capture when reported as the Share button.
    public static let switchProButtons: Set<ControllerButton> = [
        .a, .b, .x, .y,
        .dpadUp, .dpadDown, .dpadLeft, .dpadRight,
        .leftShoulder, .rightShoulder,
        .leftThumb, .rightThumb,
        .menu, .view, .home, .share,
    ]

}
