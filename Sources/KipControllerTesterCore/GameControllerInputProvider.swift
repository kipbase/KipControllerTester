import CoreHaptics
import Foundation
import GameController
import QuartzCore
import os

/// Standalone input provider backed by Apple's GameController framework.
///
/// Owns `GCController.valueChangedHandler` while the tester runs as a standalone app.
/// Never use this provider alongside KipDeck's `ControllerHub`; embedded mode must inject
/// KipDeck's own adapter instead.
@MainActor
public final class GameControllerInputProvider: ControllerInputProvider {
    public private(set) var devices: [ControllerDeviceInfo] = []
    public var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
    public var onSnapshot: ((String, ControllerSnapshot) -> Void)?

    private var controllers: [String: GCController] = [:]
    private var rumbleEngines: [String: RumbleEngine] = [:]
    private var observers: [NSObjectProtocol] = []
    private var isStarted = false
    private let log = Logger(subsystem: "com.kipbase.KipControllerTester", category: "input")

    public init() {}

    // MARK: - Lifecycle

    public func start() {
        guard !isStarted else { return }
        isStarted = true
        GCController.shouldMonitorBackgroundEvents = true

        let center = NotificationCenter.default
        let names: [Notification.Name] = [.GCControllerDidConnect, .GCControllerDidDisconnect]
        for name in names {
            let observer = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.syncControllers()
                }
            }
            observers.append(observer)
        }

        syncControllers()
        GCController.startWirelessControllerDiscovery {}
    }

    public func stop() {
        guard isStarted else { return }
        isStarted = false

        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers.removeAll()

        for controller in controllers.values {
            controller.extendedGamepad?.valueChangedHandler = nil
        }
        for engine in rumbleEngines.values {
            engine.stopAll()
        }
        rumbleEngines.removeAll()
        controllers.removeAll()
        GCController.stopWirelessControllerDiscovery()

        if !devices.isEmpty {
            devices = []
            onDevicesChanged?([])
        }
    }

    // MARK: - Device sync

    private func syncControllers() {
        let current = GCController.controllers()
        let currentIDs = Set(current.map(Self.id(for:)))

        for (id, controller) in controllers where !currentIDs.contains(id) {
            controller.extendedGamepad?.valueChangedHandler = nil
            rumbleEngines[id]?.stopAll()
            rumbleEngines[id] = nil
            controllers[id] = nil
        }

        for controller in current {
            let id = Self.id(for: controller)
            if controllers[id] == nil {
                attach(controller, id: id)
            }
        }

        let infos = current.map(Self.deviceInfo(for:))
        devices = infos
        onDevicesChanged?(infos)
    }

    private func attach(_ controller: GCController, id: String) {
        controllers[id] = controller
        controller.handlerQueue = .main
        controller.extendedGamepad?.valueChangedHandler = { [weak self] gamepad, _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                let snapshot = Self.snapshot(from: gamepad, timestamp: CACurrentMediaTime())
                self.onSnapshot?(id, snapshot)
            }
        }
        if let engine = RumbleEngine(controller: controller) {
            rumbleEngines[id] = engine
        }
    }

    // MARK: - Rumble

    @discardableResult
    public func startRumble(
        deviceID: String,
        location: ControllerRumbleLocation,
        intensity: Float,
        duration: TimeInterval
    ) -> Bool {
        guard let info = devices.first(where: { $0.id == deviceID }),
              info.capabilities.rumbleLocations.contains(location),
              let engine = rumbleEngines[deviceID]
        else { return false }
        return engine.play(location: location, intensity: intensity, duration: duration)
    }

    public func stopRumble(deviceID: String, location: ControllerRumbleLocation) {
        rumbleEngines[deviceID]?.stop(location: location)
    }

    public func stopRumble(deviceID: String) {
        rumbleEngines[deviceID]?.stopAll()
    }

    // MARK: - Device info

    static func id(for controller: GCController) -> String {
        "gc-\(UInt(bitPattern: ObjectIdentifier(controller)))"
    }

    static func deviceInfo(for controller: GCController) -> ControllerDeviceInfo {
        let brand = brand(for: controller)
        let gamepad = controller.extendedGamepad
        let xbox = gamepad as? GCXboxGamepad
        let hasPaddles = xbox?.paddleButton1 != nil
        let hasShare = xbox?.buttonShare != nil

        let model: ControllerModel = brand == .xbox
            ? .xbox(hasPaddles: hasPaddles, hasShare: hasShare)
            : .generic

        var buttons: Set<ControllerButton> = []
        if let gamepad {
            buttons = availableButtons(for: gamepad)
        }

        let rumbleLocations: Set<ControllerRumbleLocation> = controller.haptics
            .map { ControllerRumbleLocation.supported(from: $0.supportedLocalities) } ?? []

        let capabilities = ControllerCapabilities(
            buttons: buttons,
            rumbleLocations: rumbleLocations,
            hasTouchpad: (controller.extendedGamepad is GCDualSenseGamepad)
                || (controller.extendedGamepad is GCDualShockGamepad),
            hasMotion: controller.motion != nil
        )

        return ControllerDeviceInfo(
            id: id(for: controller),
            name: controller.vendorName ?? model.displayName,
            vendorName: controller.vendorName,
            brand: brand,
            model: model,
            // GameController exposes no transport field; keep unknown until a reliable source is added.
            transport: .unknown,
            battery: battery(for: controller),
            capabilities: capabilities
        )
    }

    static func brand(for controller: GCController) -> ControllerBrand {
        switch controller.productCategory {
        case GCProductCategoryXboxOne: .xbox
        case GCProductCategoryDualSense, GCProductCategoryDualShock4: .playStation
        default: .generic
        }
    }

    static func availableButtons(for gamepad: GCExtendedGamepad) -> Set<ControllerButton> {
        var buttons: Set<ControllerButton> = [
            .a, .b, .x, .y,
            .dpadUp, .dpadDown, .dpadLeft, .dpadRight,
            .leftShoulder, .rightShoulder,
            .menu, .view, .home,
        ]
        if gamepad.leftThumbstickButton != nil { buttons.insert(.leftThumb) }
        if gamepad.rightThumbstickButton != nil { buttons.insert(.rightThumb) }
        if let xbox = gamepad as? GCXboxGamepad {
            if xbox.buttonShare != nil { buttons.insert(.share) }
            if xbox.paddleButton1 != nil { buttons.insert(.paddle1) }
            if xbox.paddleButton2 != nil { buttons.insert(.paddle2) }
            if xbox.paddleButton3 != nil { buttons.insert(.paddle3) }
            if xbox.paddleButton4 != nil { buttons.insert(.paddle4) }
        }
        return buttons
    }

    static func battery(for controller: GCController) -> ControllerBattery? {
        guard let battery = controller.battery else { return nil }
        let state: ControllerBatteryState = switch battery.batteryState {
        case .charging: .charging
        case .full: .full
        case .discharging: .discharging
        default: .unknown
        }
        return ControllerBattery(level: battery.batteryLevel, state: state)
    }

    // MARK: - Snapshot

    static func snapshot(from gamepad: GCExtendedGamepad, timestamp: TimeInterval) -> ControllerSnapshot {
        var buttons: Set<ControllerButton> = []

        let elementMap: [(ControllerButton, GCControllerButtonInput?)] = [
            (.a, gamepad.buttonA),
            (.b, gamepad.buttonB),
            (.x, gamepad.buttonX),
            (.y, gamepad.buttonY),
            (.leftShoulder, gamepad.leftShoulder),
            (.rightShoulder, gamepad.rightShoulder),
            (.leftThumb, gamepad.leftThumbstickButton),
            (.rightThumb, gamepad.rightThumbstickButton),
            (.menu, gamepad.buttonMenu),
            (.view, gamepad.buttonOptions),
            (.home, gamepad.buttonHome),
            (.dpadUp, gamepad.dpad.up),
            (.dpadDown, gamepad.dpad.down),
            (.dpadLeft, gamepad.dpad.left),
            (.dpadRight, gamepad.dpad.right),
        ]
        for (button, input) in elementMap where input?.isPressed == true {
            buttons.insert(button)
        }

        if let xbox = gamepad as? GCXboxGamepad {
            if xbox.buttonShare?.isPressed == true { buttons.insert(.share) }
            let paddles: [(ControllerButton, GCControllerButtonInput?)] = [
                (.paddle1, xbox.paddleButton1),
                (.paddle2, xbox.paddleButton2),
                (.paddle3, xbox.paddleButton3),
                (.paddle4, xbox.paddleButton4),
            ]
            for (button, input) in paddles where input?.isPressed == true {
                buttons.insert(button)
            }
        }

        return ControllerSnapshot(
            buttons: buttons,
            leftStick: SIMD2(gamepad.leftThumbstick.xAxis.value, gamepad.leftThumbstick.yAxis.value),
            rightStick: SIMD2(gamepad.rightThumbstick.xAxis.value, gamepad.rightThumbstick.yAxis.value),
            leftTrigger: gamepad.leftTrigger.value,
            rightTrigger: gamepad.rightTrigger.value,
            timestamp: timestamp
        )
    }
}

/// Drives `CHHapticEngine`s per supported actuator locality for one controller.
@MainActor
private final class RumbleEngine {
    private var engines: [ControllerRumbleLocation: CHHapticEngine] = [:]
    private var players: [ControllerRumbleLocation: CHHapticPatternPlayer] = [:]

    init?(controller: GCController) {
        guard let haptics = controller.haptics else { return nil }
        let locations = ControllerRumbleLocation.supported(from: haptics.supportedLocalities)
        for location in locations {
            guard let engine = haptics.createEngine(withLocality: location.locality) else { continue }
            engine.playsHapticsOnly = true
            do {
                try engine.start()
            } catch {
                continue
            }
            engines[location] = engine
        }
        guard !engines.isEmpty else { return nil }
    }

    func play(location: ControllerRumbleLocation, intensity: Float, duration: TimeInterval) -> Bool {
        guard let engine = engines[location] else { return false }
        let clampedIntensity = min(max(intensity, 0), 1)
        let clampedDuration = max(duration, 0.01)

        stop(location: location)

        let parameters = [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: clampedIntensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness(for: location)),
        ]
        guard let pattern = try? CHHapticPattern(
            events: [
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: parameters,
                    relativeTime: 0,
                    duration: clampedDuration
                )
            ],
            parameters: []
        ) else { return false }

        if start(pattern: pattern, on: engine, location: location) {
            return true
        }
        // Engine may have shut down after idle; restart once and retry.
        do {
            try engine.start()
            return start(pattern: pattern, on: engine, location: location)
        } catch {
            return false
        }
    }

    private func start(
        pattern: CHHapticPattern,
        on engine: CHHapticEngine,
        location: ControllerRumbleLocation
    ) -> Bool {
        do {
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            players[location] = player
            return true
        } catch {
            return false
        }
    }

    func stop(location: ControllerRumbleLocation) {
        try? players[location]?.stop(atTime: CHHapticTimeImmediate)
        players[location] = nil
    }

    func stopAll() {
        for location in Array(players.keys) {
            stop(location: location)
        }
    }

    private func sharpness(for location: ControllerRumbleLocation) -> Float {
        switch location {
        case .rightHandle: 0.8
        default: 0.3
        }
    }
}
