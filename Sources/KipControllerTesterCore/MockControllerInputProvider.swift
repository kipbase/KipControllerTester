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

    public struct AdaptiveTriggerRequest: Equatable, Sendable {
        public let deviceID: String
        public let side: AdaptiveTriggerSide
        public let effect: AdaptiveTriggerEffect
    }

    public struct LightbarRequest: Equatable, Sendable {
        public let deviceID: String
        public let color: LightbarColor?
    }

    public var devices: [ControllerDeviceInfo]
    public var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
    public var onSnapshot: ((String, ControllerSnapshot) -> Void)?

    public private(set) var rumbleRequests: [RumbleRequest] = []
    public private(set) var stoppedRumbleLocations: [(deviceID: String, location: ControllerRumbleLocation)] = []
    public private(set) var adaptiveTriggerRequests: [AdaptiveTriggerRequest] = []
    public private(set) var lightbarRequests: [LightbarRequest] = []
    public var demoStyle: MockDemoStyle = .none
    private var demoTask: Task<Void, Never>?

    public init(devices: [ControllerDeviceInfo] = []) {
        self.devices = devices
    }

    public func start() {
        guard demoStyle != .none, !devices.isEmpty else { return }
        demoTask?.cancel()
        demoTask = Task { [weak self] in
            guard let self else { return }
            switch self.demoStyle {
            case .none:
                return
            case .allPressed:
                let timestamp = Self.currentMediaTime()
                for device in self.devices {
                    self.send(Self.allPressedSnapshot(for: device, timestamp: timestamp), deviceID: device.id)
                }
            case .animated:
                let device = self.devices[0]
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
        let capabilities = device.capabilities
        return ControllerSnapshot(
            buttons: capabilities.buttons,
            leftStick: SIMD2(0.55, 0.75),
            rightStick: SIMD2(-0.4, -0.6),
            leftTrigger: 0.62,
            rightTrigger: 0.86,
            timestamp: timestamp,
            touchPrimary: capabilities.hasTouchpad ? SIMD2(0.25, 0.15) : nil,
            touchSecondary: capabilities.hasTouchpad ? SIMD2(-0.30, -0.20) : nil,
            gyro: capabilities.hasMotion ? SIMD3(0.8, -0.4, 0.2) : .zero,
            accel: capabilities.hasMotion ? SIMD3(0.10, 0.95, 0.05) : .zero,
            extraButtons: Set(capabilities.extraButtons.map(\.id))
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
            timestamp: timestamp,
            touchPrimary: device.capabilities.hasTouchpad
                ? SIMD2(Float(sin(phase)) * 0.7, Float(cos(phase * 0.8)) * 0.5)
                : nil,
            touchSecondary: device.capabilities.hasTouchpad
                ? SIMD2(Float(cos(phase * 0.5)) * 0.6, Float(sin(phase * 0.9)) * 0.4)
                : nil,
            gyro: device.capabilities.hasMotion
                ? SIMD3(Float(sin(phase) * 1.8), Float(cos(phase * 0.7) * 1.2), Float(sin(phase * 0.4) * 0.6))
                : .zero,
            accel: device.capabilities.hasMotion
                ? SIMD3(Float(cos(phase * 0.6) * 0.6), 0.98, Float(sin(phase) * 0.5))
                : .zero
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

    @discardableResult
    public func setAdaptiveTrigger(
        deviceID: String,
        side: AdaptiveTriggerSide,
        effect: AdaptiveTriggerEffect
    ) -> Bool {
        guard let info = devices.first(where: { $0.id == deviceID }),
              info.capabilities.hasAdaptiveTriggers
        else { return false }
        adaptiveTriggerRequests.append(
            AdaptiveTriggerRequest(deviceID: deviceID, side: side, effect: effect)
        )
        return true
    }

    @discardableResult
    public func setLightbarColor(deviceID: String, color: LightbarColor?) -> Bool {
        guard let info = devices.first(where: { $0.id == deviceID }),
              info.capabilities.hasLightbar
        else { return false }
        lightbarRequests.append(LightbarRequest(deviceID: deviceID, color: color))
        return true
    }

    /// Sample Xbox Series X|S device matching the `xsx.jpg` art, for SwiftUI previews.
    public static func xboxSeriesX(
        rumbleLocations: Set<ControllerRumbleLocation> = [.whole],
        extraButtons: [ExtraButton] = []
    ) -> MockControllerInputProvider {
        let device = ControllerDeviceInfo(
            id: "mock-xsx",
            name: CoreL10n.t("Xbox 无线手柄", "Xbox Wireless Controller"),
            vendorName: "Xbox Wireless Controller",
            brand: .xbox,
            model: .xboxSeriesX,
            transport: .bluetooth,
            battery: ControllerBattery(level: 0.82, state: .discharging),
            capabilities: ControllerCapabilities(
                buttons: ControllerCapabilities.xboxSeriesX.buttons,
                rumbleLocations: rumbleLocations,
                extraButtons: extraButtons
            )
        )
        return MockControllerInputProvider(devices: [device])
    }

    /// Sample DualSense device matching the `dual.jpeg` art, for SwiftUI previews.
    public static func dualSense(rumbleLocations: Set<ControllerRumbleLocation> = [.whole]) -> MockControllerInputProvider {
        let device = ControllerDeviceInfo(
            id: "mock-dualsense",
            name: CoreL10n.t("DualSense 无线手柄", "DualSense Wireless Controller"),
            vendorName: "DualSense Wireless Controller",
            brand: .playStation,
            model: .dualSense,
            transport: .bluetooth,
            battery: ControllerBattery(level: 0.64, state: .discharging),
            capabilities: ControllerCapabilities(
                buttons: ControllerCapabilities.dualSenseButtons,
                rumbleLocations: rumbleLocations,
                hasTouchpad: true,
                hasMotion: true,
                hasAdaptiveTriggers: true,
                hasLightbar: true
            )
        )
        return MockControllerInputProvider(devices: [device])
    }
    /// Sample Switch Pro Controller matching the `nspro.jpeg` art, for SwiftUI previews.
    public static func switchPro(rumbleLocations: Set<ControllerRumbleLocation> = [.whole]) -> MockControllerInputProvider {
        let device = ControllerDeviceInfo(
            id: "mock-switchpro",
            name: CoreL10n.t("Nintendo Switch Pro 手柄", "Nintendo Switch Pro Controller"),
            vendorName: "Pro Controller",
            brand: .switch,
            model: .switchPro,
            transport: .bluetooth,
            battery: ControllerBattery(level: 0.78, state: .discharging),
            capabilities: ControllerCapabilities(
                buttons: ControllerCapabilities.switchProButtons,
                rumbleLocations: rumbleLocations,
                hasTouchpad: false,
                hasMotion: true,
                hasAdaptiveTriggers: false,
                hasLightbar: false
            )
        )
        return MockControllerInputProvider(devices: [device])
    }

}
