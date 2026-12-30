import Foundation

/// Abstraction over "where controller input comes from".
///
/// - Standalone app: ``GameControllerInputProvider`` (in a later milestone) captures `GCController` input.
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

    /// Starts rumble on the device. Returns `false` when the device or rumble is unavailable.
    @discardableResult
    func startRumble(deviceID: String, intensity: Float, duration: TimeInterval) -> Bool

    func stopRumble(deviceID: String)
}
