import Foundation

/// Combines several input providers into one device list, e.g. mock controllers alongside
/// real GameController devices. Snapshots and control requests are routed by device id.
@MainActor
public final class CompositeControllerInputProvider: ControllerInputProvider {
    private let providers: [any ControllerInputProvider]

    public var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
    public var onSnapshot: ((String, ControllerSnapshot) -> Void)?

    public init(providers: [any ControllerInputProvider]) {
        self.providers = providers
    }

    public var devices: [ControllerDeviceInfo] {
        providers.flatMap(\.devices)
    }

    public func start() {
        for provider in providers {
            provider.onDevicesChanged = { [weak self] _ in
                guard let self else { return }
                self.onDevicesChanged?(self.devices)
            }
            provider.onSnapshot = { [weak self] deviceID, snapshot in
                self?.onSnapshot?(deviceID, snapshot)
            }
        }
        for provider in providers {
            provider.start()
        }
        onDevicesChanged?(devices)
    }

    public func stop() {
        for provider in providers {
            provider.stop()
        }
    }

    @discardableResult
    public func startRumble(
        deviceID: String,
        location: ControllerRumbleLocation,
        intensity: Float,
        duration: TimeInterval
    ) -> Bool {
        provider(for: deviceID)?.startRumble(
            deviceID: deviceID,
            location: location,
            intensity: intensity,
            duration: duration
        ) ?? false
    }

    public func stopRumble(deviceID: String, location: ControllerRumbleLocation) {
        provider(for: deviceID)?.stopRumble(deviceID: deviceID, location: location)
    }

    public func stopRumble(deviceID: String) {
        provider(for: deviceID)?.stopRumble(deviceID: deviceID)
    }

    @discardableResult
    public func setAdaptiveTrigger(
        deviceID: String,
        side: AdaptiveTriggerSide,
        effect: AdaptiveTriggerEffect
    ) -> Bool {
        provider(for: deviceID)?.setAdaptiveTrigger(
            deviceID: deviceID,
            side: side,
            effect: effect
        ) ?? false
    }

    @discardableResult
    public func setLightbarColor(deviceID: String, color: LightbarColor?) -> Bool {
        provider(for: deviceID)?.setLightbarColor(deviceID: deviceID, color: color) ?? false
    }

    public var homeButtonOverrideStatus: HomeButtonOverrideStatus {
        providers.map(\.homeButtonOverrideStatus).first { $0 != .unknown } ?? .unknown
    }

    @discardableResult
    public func openHomeButtonOverrideSettings() -> Bool {
        for provider in providers where provider.openHomeButtonOverrideSettings() {
            return true
        }
        return false
    }

    private func provider(for deviceID: String) -> (any ControllerInputProvider)? {
        providers.first { provider in
            provider.devices.contains { $0.id == deviceID }
        }
    }
}
