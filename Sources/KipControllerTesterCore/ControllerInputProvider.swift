import Foundation

/// Abstraction over "where controller input comes from".
///
/// - Standalone app: ``GameControllerInputProvider`` captures `GCController` input.
/// - Embedded in KipDeck: an adapter wraps KipDeck's existing `ControllerHub` / `GamepadStateReading`
///   so both sides never compete for `GCController.valueChangedHandler`.
///
/// All callbacks are delivered on the main actor.
@MainActor
public protocol ControllerInputProvider: AnyObject {
    /// Currently connected devices.
    var devices: [ControllerDeviceInfo] { get }

    /// Called when devices connect, disconnect, or their metadata changes.
    var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)? { get set }

    /// Called for each new input sample of the given device id.
    var onSnapshot: ((String, ControllerSnapshot) -> Void)? { get set }

    func start()
    func stop()

    /// Starts rumble on one actuator location of the device.
    /// Returns `false` when the device is unknown or does not expose that location.
    @discardableResult
    func startRumble(
        deviceID: String,
        location: ControllerRumbleLocation,
        intensity: Float,
        duration: TimeInterval
    ) -> Bool

    /// Stops rumble on one actuator location.
    func stopRumble(deviceID: String, location: ControllerRumbleLocation)

    /// Stops all rumble on the device.
    func stopRumble(deviceID: String)

    /// Applies an adaptive trigger effect (DualSense). Returns `false` when unsupported.
    @discardableResult
    func setAdaptiveTrigger(
        deviceID: String,
        side: AdaptiveTriggerSide,
        effect: AdaptiveTriggerEffect
    ) -> Bool

    /// Sets the lightbar color; `nil` restores the color the controller had before testing.
    /// Returns `false` when the device has no lightbar or the provider cannot control it.
    @discardableResult
    func setLightbarColor(deviceID: String, color: LightbarColor?) -> Bool

    /// Whether the system currently defers Home-button presses to this app.
    /// Providers that cannot inspect the host setting report `.unknown`.
    var homeButtonOverrideStatus: HomeButtonOverrideStatus { get }

    /// Opens the system settings page where the user can add this app to
    /// "Home Button Overrides" so Home presses reach the tester.
    /// Returns `false` when the provider has no settings page to open.
    @discardableResult
    func openHomeButtonOverrideSettings() -> Bool
}

extension ControllerInputProvider {
    /// Default: providers that do not inspect the system Home-button setting.
    public var homeButtonOverrideStatus: HomeButtonOverrideStatus { .unknown }

    /// Default: providers without a system settings link cannot open it.
    @discardableResult
    public func openHomeButtonOverrideSettings() -> Bool { false }

    /// Convenience: whole-controller rumble.
    @discardableResult
    public func startRumble(deviceID: String, intensity: Float, duration: TimeInterval) -> Bool {
        startRumble(deviceID: deviceID, location: .whole, intensity: intensity, duration: duration)
    }

    public func stopRumble(deviceID: String) {
        for location in ControllerRumbleLocation.allCases {
            stopRumble(deviceID: deviceID, location: location)
        }
    }

    /// Default: providers that only expose Xbox-style input do not support adaptive triggers.
    @discardableResult
    public func setAdaptiveTrigger(
        deviceID: String,
        side: AdaptiveTriggerSide,
        effect: AdaptiveTriggerEffect
    ) -> Bool {
        false
    }

    /// Default: providers without lightbar control ignore color changes.
    @discardableResult
    public func setLightbarColor(deviceID: String, color: LightbarColor?) -> Bool {
        false
    }
}
