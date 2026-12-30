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
    private var originalLightColors: [String: GCColor] = [:]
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

        for (id, controller) in controllers {
            teardown(controller, id: id)
        }
        controllers.removeAll()

        if !devices.isEmpty {
            devices = []
            onDevicesChanged?([])
        }
        GCController.stopWirelessControllerDiscovery()
    }

    // MARK: - Device sync

    private func syncControllers() {
        let current = GCController.controllers()
        let currentIDs = Set(current.map(Self.id(for:)))

        for (id, controller) in controllers where !currentIDs.contains(id) {
            teardown(controller, id: id)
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
        controller.extendedGamepad?.valueChangedHandler = { [weak self, weak controller] gamepad, _ in
            guard let controller else { return }
            MainActor.assumeIsolated {
                guard let self else { return }
                let snapshot = Self.snapshot(from: gamepad, controller: controller, timestamp: CACurrentMediaTime())
                self.onSnapshot?(id, snapshot)
            }
        }

        // Motion (gyro / accelerometer): DualSense & DualShock expose `controller.motion`.
        // Some devices (and some macOS versions) require manual sensor activation.
        if let motion = controller.motion {
            if motion.sensorsRequireManualActivation {
                motion.sensorsActive = true
            }
            motion.valueChangedHandler = { [weak self, weak controller] _ in
                guard let controller else { return }
                MainActor.assumeIsolated {
                    guard let self, let gamepad = controller.extendedGamepad else { return }
                    let snapshot = Self.snapshot(from: gamepad, controller: controller, timestamp: CACurrentMediaTime())
                    self.onSnapshot?(id, snapshot)
                }
            }
        }

        if let light = controller.light, originalLightColors[id] == nil {
            originalLightColors[id] = light.color
        }
        if let engine = RumbleEngine(controller: controller) {
            rumbleEngines[id] = engine
        }
    }

    private func teardown(_ controller: GCController, id: String) {
        controller.extendedGamepad?.valueChangedHandler = nil
        if let motion = controller.motion {
            motion.valueChangedHandler = nil
            if motion.sensorsRequireManualActivation {
                motion.sensorsActive = false
            }
        }
        if let original = originalLightColors.removeValue(forKey: id) {
            controller.light?.color = original
        }
        rumbleEngines[id]?.stopAll()
        rumbleEngines[id] = nil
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

    // MARK: - Adaptive trigger (DualSense)

    @discardableResult
    public func setAdaptiveTrigger(
        deviceID: String,
        side: AdaptiveTriggerSide,
        effect: AdaptiveTriggerEffect
    ) -> Bool {
        guard let controller = controllers[deviceID],
              let dualSense = controller.extendedGamepad as? GCDualSenseGamepad
        else { return false }

        let trigger = side == .left ? dualSense.leftTrigger : dualSense.rightTrigger
        func clamp(_ value: Float) -> Float { min(max(value, 0), 1) }

        switch effect {
        case .off:
            trigger.setModeOff()
        case let .feedback(startPosition, resistiveStrength):
            trigger.setModeFeedbackWithStartPosition(
                clamp(startPosition),
                resistiveStrength: clamp(resistiveStrength)
            )
        case let .weapon(startPosition, endPosition, resistiveStrength):
            let start = clamp(startPosition)
            guard start < 0.99 else { return false }
            let end = min(max(clamp(endPosition), start + 0.01), 1)
            trigger.setModeWeaponWithStartPosition(
                start,
                endPosition: end,
                resistiveStrength: clamp(resistiveStrength)
            )
        case let .vibration(startPosition, amplitude, frequency):
            trigger.setModeVibrationWithStartPosition(
                clamp(startPosition),
                amplitude: clamp(amplitude),
                frequency: clamp(frequency)
            )
        case let .slopeFeedback(startPosition, endPosition, startStrength, endStrength):
            let start = clamp(startPosition)
            guard start < 0.99 else { return false }
            let end = min(max(clamp(endPosition), start + 0.01), 1)
            trigger.setModeSlopeFeedback(
                startPosition: start,
                endPosition: end,
                startStrength: clamp(startStrength),
                endStrength: clamp(endStrength)
            )
        }
        return true
    }

    // MARK: - Lightbar

    @discardableResult
    public func setLightbarColor(deviceID: String, color: LightbarColor?) -> Bool {
        guard let controller = controllers[deviceID], let light = controller.light else { return false }
        if let color {
            light.color = GCColor(
                red: min(max(color.red, 0), 1),
                green: min(max(color.green, 0), 1),
                blue: min(max(color.blue, 0), 1)
            )
        } else if let original = originalLightColors[deviceID] {
            light.color = original
        } else {
            light.color = GCColor(red: 0, green: 0, blue: 1)
        }
        return true
    }

    // MARK: - Device info

    static func id(for controller: GCController) -> String {
        "gc-\(UInt(bitPattern: ObjectIdentifier(controller)))"
    }

    static func deviceInfo(for controller: GCController) -> ControllerDeviceInfo {
        let brand = brand(for: controller)
        let gamepad = controller.extendedGamepad
        let xbox = gamepad as? GCXboxGamepad
        let dualSense = gamepad as? GCDualSenseGamepad
        let dualShock = gamepad as? GCDualShockGamepad

        let model: ControllerModel
        if dualSense != nil {
            model = .dualSense
        } else if dualShock != nil {
            model = .dualShock4
        } else if brand == .xbox {
            model = .xbox(hasPaddles: xbox?.paddleButton1 != nil, hasShare: xbox?.buttonShare != nil)
        } else {
            model = .generic
        }

        var buttons: Set<ControllerButton> = []
        if let gamepad {
            buttons = availableButtons(for: gamepad)
        }

        let rumbleLocations: Set<ControllerRumbleLocation> = controller.haptics
            .map { ControllerRumbleLocation.supported(from: $0.supportedLocalities) } ?? []

        let capabilities = ControllerCapabilities(
            buttons: buttons,
            rumbleLocations: rumbleLocations,
            hasTouchpad: dualSense != nil || dualShock != nil,
            hasMotion: controller.motion != nil,
            hasAdaptiveTriggers: dualSense != nil,
            hasLightbar: controller.light != nil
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
        if controller.extendedGamepad is GCDualSenseGamepad || controller.extendedGamepad is GCDualShockGamepad {
            return .playStation
        }
        switch controller.productCategory {
        case GCProductCategoryXboxOne: return .xbox
        case GCProductCategoryDualSense, GCProductCategoryDualShock4: return .playStation
        default: return .generic
        }
    }

    static func availableButtons(for gamepad: GCExtendedGamepad) -> Set<ControllerButton> {
        var buttons: Set<ControllerButton> = [
            .a, .b, .x, .y,
            .dpadUp, .dpadDown, .dpadLeft, .dpadRight,
            .leftShoulder, .rightShoulder,
        ]
        buttons.insert(.menu)
        if gamepad.buttonOptions != nil { buttons.insert(.view) }
        if gamepad.buttonHome != nil { buttons.insert(.home) }
        if gamepad.leftThumbstickButton != nil { buttons.insert(.leftThumb) }
        if gamepad.rightThumbstickButton != nil { buttons.insert(.rightThumb) }
        if let xbox = gamepad as? GCXboxGamepad {
            if xbox.buttonShare != nil { buttons.insert(.share) }
            if xbox.paddleButton1 != nil { buttons.insert(.paddle1) }
            if xbox.paddleButton2 != nil { buttons.insert(.paddle2) }
            if xbox.paddleButton3 != nil { buttons.insert(.paddle3) }
            if xbox.paddleButton4 != nil { buttons.insert(.paddle4) }
        }
        if gamepad is GCDualSenseGamepad || gamepad is GCDualShockGamepad {
            buttons.insert(.touchpad)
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

    static func snapshot(
        from gamepad: GCExtendedGamepad,
        controller: GCController,
        timestamp: TimeInterval
    ) -> ControllerSnapshot {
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

        // DualSense / DualShock touchpad: click + two finger positions in -1...1.
        var touchPrimary: SIMD2<Float>?
        var touchSecondary: SIMD2<Float>?
        let playStationTouchpad: (button: GCControllerButtonInput, primary: GCControllerDirectionPad, secondary: GCControllerDirectionPad)?
        if let dualSense = gamepad as? GCDualSenseGamepad {
            playStationTouchpad = (dualSense.touchpadButton, dualSense.touchpadPrimary, dualSense.touchpadSecondary)
        } else if let dualShock = gamepad as? GCDualShockGamepad {
            playStationTouchpad = (dualShock.touchpadButton, dualShock.touchpadPrimary, dualShock.touchpadSecondary)
        } else {
            playStationTouchpad = nil
        }
        if let pad = playStationTouchpad {
            if pad.button.isPressed { buttons.insert(.touchpad) }
            let primary = SIMD2(pad.primary.xAxis.value, pad.primary.yAxis.value)
            let secondary = SIMD2(pad.secondary.xAxis.value, pad.secondary.yAxis.value)
            // GameController reports exactly (0, 0) while a finger is not on the surface.
            if abs(primary.x) > 0.0001 || abs(primary.y) > 0.0001 { touchPrimary = primary }
            if abs(secondary.x) > 0.0001 || abs(secondary.y) > 0.0001 { touchSecondary = secondary }
        }

        // Motion: gyro rotation rate (rad/s) and accelerometer (G).
        var gyro = SIMD3<Float>.zero
        var accel = SIMD3<Float>.zero
        if let motion = controller.motion {
            let rate = motion.rotationRate
            gyro = SIMD3(Float(rate.x), Float(rate.y), Float(rate.z))
            let acceleration = motion.acceleration
            accel = SIMD3(Float(acceleration.x), Float(acceleration.y), Float(acceleration.z))
        }

        return ControllerSnapshot(
            buttons: buttons,
            leftStick: SIMD2(gamepad.leftThumbstick.xAxis.value, gamepad.leftThumbstick.yAxis.value),
            rightStick: SIMD2(gamepad.rightThumbstick.xAxis.value, gamepad.rightThumbstick.yAxis.value),
            leftTrigger: gamepad.leftTrigger.value,
            rightTrigger: gamepad.rightTrigger.value,
            timestamp: timestamp,
            touchPrimary: touchPrimary,
            touchSecondary: touchSecondary,
            gyro: gyro,
            accel: accel
        )
    }
}

/// Drives `CHHapticEngine`s per supported actuator locality for one controller.
///
/// Instead of playing a fresh finite pattern on every press (whose duration proved erratic on
/// Xbox controllers over Bluetooth), each actuator keeps one infinite continuous player around.
/// A press raises its intensity through a dynamic parameter and a software timer stops it after
/// the requested duration, so the vibration length is decided by this process, not the haptic
/// scheduler. This mirrors SDL's macOS rumble implementation.
@MainActor
private final class RumbleEngine {
    private var engines: [ControllerRumbleLocation: CHHapticEngine] = [:]
    private var players: [ControllerRumbleLocation: CHHapticPatternPlayer] = [:]
    private var activeLocations: Set<ControllerRumbleLocation> = []
    private var stopTasks: [ControllerRumbleLocation: Task<Void, Never>] = [:]

    init?(controller: GCController) {
        guard let haptics = controller.haptics else { return nil }
        let locations = ControllerRumbleLocation.supported(from: haptics.supportedLocalities)
        for location in locations {
            guard let engine = haptics.createEngine(withLocality: location.locality) else { continue }
            engine.playsHapticsOnly = true
            engine.isAutoShutdownEnabled = false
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

        stopTasks[location]?.cancel()
        guard setIntensity(clampedIntensity, location: location, engine: engine) else { return false }

        let milliseconds = max(10, Int((clampedDuration * 1000).rounded()))
        stopTasks[location] = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(milliseconds))
            guard !Task.isCancelled else { return }
            self?.stop(location: location)
        }
        return true
    }

    /// Raises or lowers the running player for one actuator. `0` stops it.
    private func setIntensity(
        _ intensity: Float,
        location: ControllerRumbleLocation,
        engine: CHHapticEngine
    ) -> Bool {
        if intensity <= 0.001 {
            stopPlayer(location: location)
            return true
        }

        do {
            let player = try player(for: location, engine: engine)
            let parameter = CHHapticDynamicParameter(
                parameterID: .hapticIntensityControl,
                value: intensity,
                relativeTime: 0
            )
            try player.sendParameters([parameter], atTime: CHHapticTimeImmediate)
            if !activeLocations.contains(location) {
                try player.start(atTime: CHHapticTimeImmediate)
                activeLocations.insert(location)
            }
            return true
        } catch {
            // Engine may have been stopped by the system; restart once and rebuild the player.
            do {
                try engine.start()
            } catch {
                return false
            }
            players[location] = nil
            activeLocations.remove(location)
            do {
                let player = try player(for: location, engine: engine)
                let parameter = CHHapticDynamicParameter(
                    parameterID: .hapticIntensityControl,
                    value: intensity,
                    relativeTime: 0
                )
                try player.sendParameters([parameter], atTime: CHHapticTimeImmediate)
                try player.start(atTime: CHHapticTimeImmediate)
                activeLocations.insert(location)
                return true
            } catch {
                return false
            }
        }
    }

    private func player(
        for location: ControllerRumbleLocation,
        engine: CHHapticEngine
    ) throws -> CHHapticPatternPlayer {
        if let existing = players[location] {
            return existing
        }
        let parameters = [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness(for: location)),
        ]
        let pattern = try CHHapticPattern(
            events: [
                CHHapticEvent(
                    eventType: .hapticContinuous,
                    parameters: parameters,
                    relativeTime: 0,
                    duration: TimeInterval(GCHapticDurationInfinite)
                )
            ],
            parameters: []
        )
        let created = try engine.makePlayer(with: pattern)
        players[location] = created
        return created
    }

    private func stopPlayer(location: ControllerRumbleLocation) {
        guard activeLocations.contains(location) else { return }
        if let player = players[location] {
            try? player.stop(atTime: CHHapticTimeImmediate)
        }
        activeLocations.remove(location)
    }

    func stop(location: ControllerRumbleLocation) {
        stopTasks[location]?.cancel()
        stopTasks[location] = nil
        stopPlayer(location: location)
    }

    func stopAll() {
        for location in Array(stopTasks.keys) {
            stopTasks[location]?.cancel()
        }
        stopTasks.removeAll()
        for location in Array(activeLocations) {
            stopPlayer(location: location)
        }
    }

    private func sharpness(for location: ControllerRumbleLocation) -> Float {
        switch location {
        case .rightHandle: 0.8
        default: 0.3
        }
    }
}
