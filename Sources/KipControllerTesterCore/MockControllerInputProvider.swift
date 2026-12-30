import Foundation

/// In-memory provider for previews, tests, and host adapters that want to feed fake data.
@MainActor
public final class MockControllerInputProvider: ControllerInputProvider {
    public struct RumbleRequest: Equatable, Sendable {
        public let deviceID: String
        public let location: ControllerRumbleLocation
        public let intensity: Float
        public let duration: TimeInterval
    }

    public var devices: [ControllerDeviceInfo]
    public var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
    public var onSnapshot: ((String, ControllerSnapshot) -> Void)?

    public private(set) var rumbleRequests: [RumbleRequest] = []
    public private(set) var stoppedRumbleLocations: [(deviceID: String, location: ControllerRumbleLocation)] = []

    public init(devices: [ControllerDeviceInfo] = []) {
        self.devices = devices
    }

    public func start() {}
    public func stop() {}

    public func setDevices(_ newDevices: [ControllerDeviceInfo]) {
        devices = newDevices
        onDevicesChanged?(newDevices)
    }

    public func send(_ snapshot: ControllerSnapshot, deviceID: String) {
        onSnapshot?(deviceID, snapshot)
    }

    @discardableResult
    public func startRumble(
        deviceID: String,
        location: ControllerRumbleLocation,
        intensity: Float,
        duration: TimeInterval
    ) -> Bool {
        guard let info = devices.first(where: { $0.id == deviceID }),
              info.capabilities.rumbleLocations.contains(location)
        else { return false }
        rumbleRequests.append(
            RumbleRequest(deviceID: deviceID, location: location, intensity: intensity, duration: duration)
        )
        return true
    }

    public func stopRumble(deviceID: String, location: ControllerRumbleLocation) {
        stoppedRumbleLocations.append((deviceID, location))
    }

    /// Sample Xbox Series X|S device matching the `xsx.jpg` art, for SwiftUI previews.
    public static func xboxSeriesX(rumbleLocations: Set<ControllerRumbleLocation> = [.whole]) -> MockControllerInputProvider {
        let device = ControllerDeviceInfo(
            id: "mock-xsx",
            name: "Xbox 无线手柄",
            vendorName: "Xbox Wireless Controller",
            brand: .xbox,
            model: .xboxSeriesX,
            transport: .bluetooth,
            battery: ControllerBattery(level: 0.82, state: .discharging),
            capabilities: ControllerCapabilities(
                buttons: ControllerCapabilities.xboxSeriesX.buttons,
                rumbleLocations: rumbleLocations
            )
        )
        return MockControllerInputProvider(devices: [device])
    }
}
