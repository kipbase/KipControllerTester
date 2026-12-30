import Foundation

public enum MockDemoStyle: Sendable {
    case none
    /// Emits a single snapshot with every supported button pressed and sticks/triggers deflected.
    case allPressed
    /// Emits a continuous animated demo snapshot for previewing the UI.
    case animated
}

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
    public var demoStyle: MockDemoStyle = .none
    private var demoTask: Task<Void, Never>?

    public init(devices: [ControllerDeviceInfo] = []) {
        self.devices = devices
    }

    public func start() {
        guard demoStyle != .none, let device = devices.first else { return }
        demoTask?.cancel()
        demoTask = Task { [weak self] in
            guard let self else { return }
            switch self.demoStyle {
            case .none:
                return
            case .allPressed:
                self.send(Self.allPressedSnapshot(for: device, timestamp: Self.currentMediaTime()), deviceID: device.id)
            case .animated:
                var phase: Double = 0
                while !Task.isCancelled {
                    let snapshot = Self.animatedSnapshot(for: device, phase: phase, timestamp: Self.currentMediaTime())
                    self.send(snapshot, deviceID: device.id)
                    phase += 0.35
                    try? await Task.sleep(for: .milliseconds(120))
                }
            }
        }
    }

    public func stop() {
        demoTask?.cancel()
        demoTask = nil
    }

    private static func allPressedSnapshot(for device: ControllerDeviceInfo, timestamp: TimeInterval) -> ControllerSnapshot {
        ControllerSnapshot(
            buttons: device.capabilities.buttons,
            leftStick: SIMD2(0.55, 0.75),
            rightStick: SIMD2(-0.4, -0.6),
            leftTrigger: 0.62,
            rightTrigger: 0.86,
            timestamp: timestamp
        )
    }

    private static func animatedSnapshot(for device: ControllerDeviceInfo, phase: Double, timestamp: TimeInterval) -> ControllerSnapshot {
        let ordered = ControllerButton.allCases.filter { device.capabilities.buttons.contains($0) }
        var buttons: Set<ControllerButton> = []
        if !ordered.isEmpty {
            buttons.insert(ordered[Int(phase.rounded()) % ordered.count])
        }
        let left = SIMD2(Float(sin(phase)), Float(cos(phase)))
        let right = SIMD2(Float(cos(phase * 0.7)), Float(sin(phase * 0.7)))
        return ControllerSnapshot(
            buttons: buttons,
            leftStick: left,
            rightStick: right,
            leftTrigger: Float((sin(phase) + 1) / 2),
            rightTrigger: Float((cos(phase * 0.6) + 1) / 2),
            timestamp: timestamp
        )
    }

    /// Adds an import for CACurrentMediaTime without exposing QuartzCore to callers.
    private static func currentMediaTime() -> TimeInterval {
        ProcessInfo.processInfo.systemUptime
    }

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
