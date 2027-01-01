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
    public private(set) var homeButtonOverrideStatus: HomeButtonOverrideStatus = .unknown
    public var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
    public var onSnapshot: ((String, ControllerSnapshot) -> Void)?

    private var controllers: [String: GCController] = [:]
    private var homeSettingsManager: AnyObject?
    private var homeSettingsTask: Task<Void, Never>?
    private var brands: [String: ControllerBrand] = [:]
    private var motionLive: [String: Bool] = [:]
    private var motionFirstRotation: [String: SIMD3<Double>] = [:]
    private let switchProMotion = SwitchProHIDMotionSource()
    private var rumbleEngines: [String: RumbleEngine] = [:]
    private var originalLightColors: [String: GCColor] = [:]
    private var extraButtonInputs: [String: [(id: String, input: GCControllerButtonInput)]] = [:]
    private var observers: [NSObjectProtocol] = []
    private var transportRefreshTask: Task<Void, Never>?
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
        startHomeButtonSettingsMonitor()
        switchProMotion.onSample = { [weak self] sample in
            self?.handleHIDMotionSample(sample)
        }
        switchProMotion.start()
        GCController.startWirelessControllerDiscovery {}
    }

    public func stop() {
        guard isStarted else { return }
        isStarted = false

        for observer in observers {
            NotificationCenter.default.removeObserver(observer)
        }
        observers.removeAll()
        transportRefreshTask?.cancel()
        transportRefreshTask = nil

        for (id, controller) in controllers {
            teardown(controller, id: id)
        }
        controllers.removeAll()
        brands.removeAll()
        motionLive.removeAll()
        motionFirstRotation.removeAll()
        homeSettingsTask?.cancel()
        homeSettingsTask = nil
        homeSettingsManager = nil
        homeButtonOverrideStatus = .unknown
        switchProMotion.stop()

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

        publishDevices(for: current, allowTransportRetry: true)
        refreshHomeButtonOverrideStatus()
    }

    /// Publishes the latest metadata. HID registry entries can appear a moment after
    /// `GCControllerDidConnect`, so retry once when a transport is still unresolved.
    private func publishDevices(for current: [GCController], allowTransportRetry: Bool) {
        let infos = current.map { Self.deviceInfo(for: $0) }
        devices = infos
        onDevicesChanged?(infos)

        guard allowTransportRetry,
              transportRefreshTask == nil,
              infos.contains(where: { $0.transport == .unknown })
        else { return }

        transportRefreshTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(500))
            guard let self, !Task.isCancelled else { return }
            self.transportRefreshTask = nil
            guard self.isStarted else { return }
            let updated = GCController.controllers()
            guard !updated.isEmpty else { return }
            self.publishDevices(for: updated, allowTransportRetry: false)
        }
    }

    private func attach(_ controller: GCController, id: String) {
        controllers[id] = controller
        controller.handlerQueue = .main
        Self.claimHomeButton(on: controller)
        let hid = HIDTransportLookup.identity(for: controller)
        let brand = Self.brand(for: controller, hid: hid)
        brands[id] = brand
        motionLive[id] = false
        motionFirstRotation[id] = nil
        let includesElitePaddles: Bool
        if let gamepad = controller.extendedGamepad {
            let model = Self.model(for: controller, brand: brand, hid: hid)
            includesElitePaddles = model.isXboxElite
            extraButtonInputs[id] = Self.extraButtonEntries(
                for: controller,
                gamepad: gamepad,
                includeXboxPaddles: !model.isXboxElite
            )
        } else {
            includesElitePaddles = false
        }
        controller.extendedGamepad?.valueChangedHandler = { [weak self, weak controller] gamepad, _ in
            guard let controller else { return }
            MainActor.assumeIsolated {
                guard let self else { return }
                let snapshot = Self.snapshot(
                    from: gamepad,
                    controller: controller,
                    brand: brand,
                    timestamp: CACurrentMediaTime(),
                    extraButtonInputs: self.extraButtonInputs[id] ?? [],
                    includeXboxPaddles: includesElitePaddles,
                    motionOverride: self.resolvedMotionOverride(for: id)
                )
                self.onSnapshot?(id, snapshot)
            }
        }

        // Motion (gyro / accelerometer): DualSense & DualShock expose `controller.motion`.
        // Some devices (and some macOS versions) require manual sensor activation.
        if let motion = controller.motion {
            if motion.sensorsRequireManualActivation {
                motion.sensorsActive = true
            }
            motion.valueChangedHandler = { [weak self, weak controller] currentMotion in
                guard let controller else { return }
                MainActor.assumeIsolated {
                    guard let self, let gamepad = controller.extendedGamepad else { return }
                    self.recordMotionLiveness(id: id, motion: currentMotion)
                    let snapshot = Self.snapshot(
                        from: gamepad,
                        controller: controller,
                        brand: brand,
                        timestamp: CACurrentMediaTime(),
                        extraButtonInputs: self.extraButtonInputs[id] ?? [],
                        includeXboxPaddles: includesElitePaddles,
                        motionOverride: self.resolvedMotionOverride(for: id)
                    )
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

    /// Ask macOS to hand the Home button to this app instead of consuming it as a
    /// system gesture (which opens Games / the Game Overlay). GameController only
    /// forwards Home presses when the button's system gesture is disabled; without
    /// this the app is also excluded from "Home Button Overrides" in System Settings.
    private static func claimHomeButton(on controller: GCController) {
        let home = controller.physicalInputProfile.buttons[GCInputButtonHome]
            ?? controller.extendedGamepad?.buttonHome
        guard let home, home.preferredSystemGestureState != .disabled else { return }
        home.preferredSystemGestureState = .disabled
    }

    // MARK: - Home button system override (macOS 27+)

    /// Watches System Settings → Game Controllers → "Home Button Overrides".
    /// Access to the settings manager is only granted while a controller is connected,
    /// so reads are retried whenever the controller list changes.
    private func startHomeButtonSettingsMonitor() {
        guard #available(macOS 27.0, *) else { return }
        homeSettingsTask?.cancel()
        let manager = GCControllerHomeButtonSettingsManager()
        homeSettingsManager = manager
        homeSettingsTask = Task { [weak self] in
            self?.refreshHomeButtonOverrideStatus()
            for await _ in manager.settingsUpdates {
                guard !Task.isCancelled else { break }
                self?.refreshHomeButtonOverrideStatus()
            }
        }
    }

    private func refreshHomeButtonOverrideStatus() {
        guard #available(macOS 27.0, *),
              let manager = homeSettingsManager as? GCControllerHomeButtonSettingsManager,
              !GCController.controllers().isEmpty
        else {
            setHomeButtonOverrideStatus(.unknown)
            return
        }
        do {
            let action = try manager.controllerHomeButtonInAppAction.action
            let status: HomeButtonOverrideStatus = switch action {
            case .systemDefault: .systemHandled
            case .defer, .disabled: .granted
            default: .unknown
            }
            setHomeButtonOverrideStatus(status)
        } catch {
            log.debug("Home button override status unavailable: \(error.localizedDescription, privacy: .public)")
            setHomeButtonOverrideStatus(.unknown)
        }
    }

    private func setHomeButtonOverrideStatus(_ status: HomeButtonOverrideStatus) {
        guard status != homeButtonOverrideStatus else { return }
        homeButtonOverrideStatus = status
        log.info("Home button override status: \(String(describing: status), privacy: .public)")
    }

    @discardableResult
    public func openHomeButtonOverrideSettings() -> Bool {
        guard #available(macOS 27.0, *),
              let manager = homeSettingsManager as? GCControllerHomeButtonSettingsManager
        else { return false }
        do {
            try manager.openControllerHomeButtonSettings(for: .customizeInAppAction)
            return true
        } catch {
            log.error("Unable to open Home button settings: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    private func teardown(_ controller: GCController, id: String) {
        extraButtonInputs[id] = nil
        brands[id] = nil
        motionLive[id] = nil
        motionFirstRotation[id] = nil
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

    static func deviceInfo(for controller: GCController, includeExtraButtons: Bool = true) -> ControllerDeviceInfo {
        let hid = HIDTransportLookup.identity(for: controller)
        let brand = brand(for: controller, hid: hid)
        let gamepad = controller.extendedGamepad
        let dualSense = gamepad as? GCDualSenseGamepad
        let dualShock = gamepad as? GCDualShockGamepad

        let model = Self.model(for: controller, brand: brand, hid: hid)

        var buttons: Set<ControllerButton> = []
        var extraButtons: [ExtraButton] = []
        if let gamepad {
            buttons = availableButtons(for: gamepad, controller: controller)
            if model.isXboxElite, let xbox = gamepad as? GCXboxGamepad {
                let paddles: [(ControllerButton, GCControllerButtonInput?)] = [
                    (.paddle1, xbox.paddleButton1),
                    (.paddle2, xbox.paddleButton2),
                    (.paddle3, xbox.paddleButton3),
                    (.paddle4, xbox.paddleButton4),
                ]
                for (button, input) in paddles where input != nil {
                    buttons.insert(button)
                }
            }
            if includeExtraButtons {
                extraButtons = Self.extraButtons(
                    for: controller,
                    gamepad: gamepad,
                    includeXboxPaddles: !model.isXboxElite
                )
            }
        }

        let rumbleLocations: Set<ControllerRumbleLocation> = controller.haptics
            .map { ControllerRumbleLocation.supported(from: $0.supportedLocalities) } ?? []

        let capabilities = ControllerCapabilities(
            buttons: buttons,
            rumbleLocations: rumbleLocations,
            hasTouchpad: dualSense != nil || dualShock != nil,
            hasMotion: controller.motion != nil,
            hasAdaptiveTriggers: dualSense != nil,
            hasLightbar: controller.light != nil,
            extraButtons: extraButtons
        )

        let displayName: String
        if model.isXboxElite && !(controller.vendorName?.lowercased().contains("elite") ?? false) {
            displayName = model == .xboxEliteSeries1
                ? "Xbox Elite Wireless Controller Series 1"
                : "Xbox Elite Wireless Controller Series 2"
        } else {
            displayName = controller.vendorName ?? model.displayName
        }

        return ControllerDeviceInfo(
            id: id(for: controller),
            name: displayName,
            vendorName: controller.vendorName,
            brand: brand,
            model: model,
            transport: hid?.transport ?? HIDTransportLookup.transport(for: controller, brand: brand),
            battery: battery(for: controller),
            capabilities: capabilities
        )
    }

    static func model(
        for controller: GCController,
        brand: ControllerBrand,
        hid: HIDControllerIdentity? = nil
    ) -> ControllerModel {
        let gamepad = controller.extendedGamepad
        if gamepad is GCDualSenseGamepad { return .dualSense }
        if gamepad is GCDualShockGamepad { return .dualShock4 }
        if brand == .switch || hid?.vendorID == 0x057E { return .switchPro }
        if brand == .xbox {
            if let elite = HIDTransportLookup.eliteModel(for: hid) {
                return elite
            }
            let xbox = gamepad as? GCXboxGamepad
            let hasPaddles = xbox?.paddleButton1 != nil
            let hasShare = xbox?.buttonShare != nil
            // Third-party pads can expose Elite-style paddles over the Xbox profile.
            // Only official Microsoft hardware is labeled as Xbox Elite.
            if let hid, hid.vendorID != 0x045E {
                return hasShare ? .xboxSeriesX : .xboxOne
            }
            return .xbox(hasPaddles: hasPaddles, hasShare: hasShare)
        }
        return .generic
    }

    static func brand(for controller: GCController, hid: HIDControllerIdentity? = nil) -> ControllerBrand {
        if controller.extendedGamepad is GCDualSenseGamepad || controller.extendedGamepad is GCDualShockGamepad {
            return .playStation
        }
        if controller.extendedGamepad is GCXboxGamepad {
            return .xbox
        }
        if let hid {
            switch hid.vendorID {
            case 0x045E: return .xbox
            case 0x054C: return .playStation
            case 0x057E: return .switch
            default: break
            }
            let hidProduct = hid.product.lowercased()
            if hidProduct.contains("xbox") { return .xbox }
            if hidProduct.contains("dualsense") || hidProduct.contains("dualshock")
                || hidProduct.contains("playstation") { return .playStation }
            if hidProduct.contains("pro controller") || hidProduct.contains("switch")
                || hidProduct.contains("joy-con") { return .switch }
        }
        let category = controller.productCategory.lowercased()
        let vendor = (controller.vendorName ?? "").lowercased()
        if category == GCProductCategoryXboxOne.lowercased()
            || category.contains("xbox") || vendor.contains("microsoft") {
            return .xbox
        }
        if category == GCProductCategoryDualSense.lowercased()
            || category == GCProductCategoryDualShock4.lowercased()
            || category.contains("dualsense") || category.contains("dualshock")
            || vendor.contains("sony") || vendor.contains("playstation") {
            return .playStation
        }
        if category.contains("switch") || category.contains("pro controller")
            || category.contains("joy-con") || vendor.contains("nintendo") {
            return .switch
        }
        return .generic
    }

    static func availableButtons(for gamepad: GCExtendedGamepad, controller: GCController? = nil) -> Set<ControllerButton> {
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
        if controller?.physicalInputProfile.buttons[GCInputButtonShare] != nil {
            buttons.insert(.share)
        }
        if let xbox = gamepad as? GCXboxGamepad, xbox.buttonShare != nil {
            buttons.insert(.share)
        }
        if gamepad is GCDualSenseGamepad || gamepad is GCDualShockGamepad {
            buttons.insert(.touchpad)
        }
        return buttons
    }

    /// Input names already represented by the tester's fixed layout cards, artwork,
    /// or touchpad gesture panel. Any other button in the physical profile is an
    /// "extra" button with unknown physical placement.
    private static let handledButtonNames: Set<String> = [
        GCInputButtonA, GCInputButtonB, GCInputButtonX, GCInputButtonY,
        GCInputLeftShoulder, GCInputRightShoulder,
        GCInputLeftTrigger, GCInputRightTrigger,
        GCInputLeftThumbstickButton, GCInputRightThumbstickButton,
        GCInputButtonMenu, GCInputButtonOptions, GCInputButtonHome, GCInputButtonShare,
        GCInputDualShockTouchpadButton,
    ]

    /// All buttons in the profile that the fixed-layout UI does not represent.
    /// Includes Xbox-style paddle buttons so devices exposing them still get visible test tiles.
    static func extraButtonEntries(
        for controller: GCController,
        gamepad: GCExtendedGamepad,
        includeXboxPaddles: Bool = true
    ) -> [(id: String, input: GCControllerButtonInput)] {
        let profile = controller.physicalInputProfile

        var handled: Set<ObjectIdentifier> = []
        func mark(_ input: GCControllerButtonInput?) {
            if let input { handled.insert(ObjectIdentifier(input)) }
        }

        mark(gamepad.buttonA)
        mark(gamepad.buttonB)
        mark(gamepad.buttonX)
        mark(gamepad.buttonY)
        mark(gamepad.leftShoulder)
        mark(gamepad.rightShoulder)
        mark(gamepad.leftTrigger)
        mark(gamepad.rightTrigger)
        mark(gamepad.leftThumbstickButton)
        mark(gamepad.rightThumbstickButton)
        mark(gamepad.buttonMenu)
        mark(gamepad.buttonOptions)
        mark(gamepad.buttonHome)
        mark(gamepad.dpad.up)
        mark(gamepad.dpad.down)
        mark(gamepad.dpad.left)
        mark(gamepad.dpad.right)
        mark(profile.buttons[GCInputButtonShare])
        mark((gamepad as? GCXboxGamepad)?.buttonShare)
        mark((gamepad as? GCDualSenseGamepad)?.touchpadButton)
        mark((gamepad as? GCDualShockGamepad)?.touchpadButton)

        var seen = handled
        var entries: [(id: String, input: GCControllerButtonInput)] = []

        let hiddenPaddleNames: Set<String> = includeXboxPaddles ? [] : [
            GCInputXboxPaddleOne, GCInputXboxPaddleTwo,
            GCInputXboxPaddleThree, GCInputXboxPaddleFour,
        ]
        for (key, input) in profile.buttons {
            if handledButtonNames.contains(key) || hiddenPaddleNames.contains(key) { continue }
            // Stick directions and touchpad direction regions are exposed as analog
            // axis-backed button inputs. They belong to their own cards, not the
            // discrete extra-button list.
            if input.isAnalog { continue }
            let identity = ObjectIdentifier(input)
            guard seen.insert(identity).inserted else { continue }
            entries.append((id: key, input: input))
        }

        if includeXboxPaddles, let xbox = gamepad as? GCXboxGamepad {
            let paddles: [(String, GCControllerButtonInput?)] = [
                ("xbox.paddle1", xbox.paddleButton1),
                ("xbox.paddle2", xbox.paddleButton2),
                ("xbox.paddle3", xbox.paddleButton3),
                ("xbox.paddle4", xbox.paddleButton4),
            ]
            for (fallbackID, input) in paddles {
                guard let input else { continue }
                let identity = ObjectIdentifier(input)
                guard seen.insert(identity).inserted else { continue }
                entries.append((id: fallbackID, input: input))
            }
        }

        return entries.sorted {
            $0.id.localizedStandardCompare($1.id) == .orderedAscending
        }
    }

    static func extraButtons(
        for controller: GCController,
        gamepad: GCExtendedGamepad,
        includeXboxPaddles: Bool = true
    ) -> [ExtraButton] {
        extraButtonEntries(
            for: controller,
            gamepad: gamepad,
            includeXboxPaddles: includeXboxPaddles
        ).enumerated().map { index, entry in
            ExtraButton(id: entry.id, index: index + 1)
        }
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

    /// Maps a GameController face-button role to the tester's positional button.
    ///
    /// Xbox and PlayStation profiles report face buttons by position (`buttonA` is the bottom
    /// button), but macOS reports a Switch Pro's face buttons by the printed letter (`buttonA`
    /// is the physical A on the right), so Swap A/B and X/Y for `.switch` brands.
    nonisolated static func logicalFaceButton(
        for button: ControllerButton,
        brand: ControllerBrand
    ) -> ControllerButton {
        guard brand == .switch else { return button }
        switch button {
        case .a: return .b
        case .b: return .a
        case .x: return .y
        case .y: return .x
        default: return button
        }
    }

    static func snapshot(
        from gamepad: GCExtendedGamepad,
        controller: GCController,
        brand: ControllerBrand = .generic,
        timestamp: TimeInterval,
        extraButtonInputs: [(id: String, input: GCControllerButtonInput)] = [],
        includeXboxPaddles: Bool = false,
        motionOverride: (gyro: SIMD3<Float>, accel: SIMD3<Float>)? = nil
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
            buttons.insert(Self.logicalFaceButton(for: button, brand: brand))
        }

        if controller.physicalInputProfile.buttons[GCInputButtonShare]?.isPressed == true {
            buttons.insert(.share)
        }

        if let xbox = gamepad as? GCXboxGamepad, xbox.buttonShare?.isPressed == true {
            buttons.insert(.share)
        }

        if includeXboxPaddles, let xbox = gamepad as? GCXboxGamepad {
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

        var extraPressed: Set<String> = []
        for entry in extraButtonInputs where entry.input.isPressed {
            extraPressed.insert(entry.id)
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
        if let motionOverride {
            gyro = motionOverride.gyro
            accel = motionOverride.accel
        } else if let motion = controller.motion {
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
            accel: accel,
            extraButtons: extraPressed
        )
    }

    // MARK: - Motion fallback

    /// GameController's `GCMotion` can report the capability while delivering all zeroes
    /// (notably third-party Switch Pro controllers on macOS). Treat it as live only after a
    /// rotation-rate component actually changes from the first frame; once live, keep using it.
    private func recordMotionLiveness(id: String, motion: GCMotion) {
        if motionLive[id] == true { return }
        let rate = motion.rotationRate
        let current = SIMD3<Double>(rate.x, rate.y, rate.z)
        guard current.x.isFinite, current.y.isFinite, current.z.isFinite else { return }
        if let first = motionFirstRotation[id] {
            if current != first { motionLive[id] = true }
        } else {
            motionFirstRotation[id] = current
        }
    }

    /// Returns passive HID motion when GameController's motion is not live and a unique
    /// Switch Pro HID device can be paired with this controller.
    private func resolvedMotionOverride(for id: String) -> (gyro: SIMD3<Float>, accel: SIMD3<Float>)? {
        guard motionLive[id] != true else { return nil }
        guard let sample = pairedHIDMotionSample(for: id) else { return nil }
        return (sample.gyro, sample.accel)
    }

    private func pairedHIDMotionSample(for id: String) -> SwitchProHIDMotionSource.Sample? {
        let switchIDs = brands.filter { $0.value == .switch }.map(\.key)
        guard switchIDs.count == 1, switchIDs.first == id else { return nil }
        guard switchProMotion.activeDeviceCount() == 1 else { return nil }
        return switchProMotion.freshSample()
    }

    private func handleHIDMotionSample(_ sample: SwitchProHIDMotionSource.Sample) {
        let switchIDs = brands.filter { $0.value == .switch }.map(\.key)
        guard switchIDs.count == 1, let id = switchIDs.first,
              motionLive[id] != true,
              let controller = controllers[id],
              let gamepad = controller.extendedGamepad,
              switchProMotion.activeDeviceCount() == 1
        else { return }
        let snapshot = Self.snapshot(
            from: gamepad,
            controller: controller,
            brand: .switch,
            timestamp: sample.timestamp,
            extraButtonInputs: extraButtonInputs[id] ?? [],
            includeXboxPaddles: false,
            motionOverride: (sample.gyro, sample.accel)
        )
        onSnapshot?(id, snapshot)
    }
}

/// Drives `CHHapticEngine`s per supported actuator locality for one controller.
///
/// Follows the approach used by ControlDeck and HapticPulsePlayer: one engine per locality,
/// created and started lazily only when that locality is played, left to auto-shutdown when
/// idle, with a fresh finite continuous pattern for each press. Keeping the other localities'
/// engines stopped matters on Xbox: several simultaneously running engines compete for the
/// controller's haptic channel, which turns a single press into short interrupted pulses.
@MainActor
private final class RumbleEngine {
    private let haptics: GCDeviceHaptics
    private let supportedLocations: Set<ControllerRumbleLocation>
    private var engines: [ControllerRumbleLocation: CHHapticEngine] = [:]

    init?(controller: GCController) {
        guard let haptics = controller.haptics else { return nil }
        let locations = ControllerRumbleLocation.supported(from: haptics.supportedLocalities)
        guard !locations.isEmpty else { return nil }
        self.haptics = haptics
        self.supportedLocations = locations
    }

    func play(location: ControllerRumbleLocation, intensity: Float, duration: TimeInterval) -> Bool {
        guard supportedLocations.contains(location), let engine = engine(for: location) else { return false }
        let clampedIntensity = min(max(intensity, 0), 1)
        let clampedDuration = max(duration, 0.05)
        let sharpness: Float = location == .rightHandle ? 0.8 : 0.3
        do {
            try engine.start()
            let pattern = try CHHapticPattern(
                events: [
                    CHHapticEvent(
                        eventType: .hapticContinuous,
                        parameters: [
                            CHHapticEventParameter(parameterID: .hapticIntensity, value: clampedIntensity),
                            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
                        ],
                        relativeTime: 0,
                        duration: clampedDuration
                    )
                ],
                parameters: []
            )
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
            return true
        } catch {
            engines[location] = nil
            return false
        }
    }

    private func engine(for location: ControllerRumbleLocation) -> CHHapticEngine? {
        if let existing = engines[location] { return existing }
        guard let engine = haptics.createEngine(withLocality: location.locality) else { return nil }
        engine.isAutoShutdownEnabled = true
        engine.resetHandler = { [weak engine] in
            try? engine?.start()
        }
        engines[location] = engine
        return engine
    }

    func stop(location: ControllerRumbleLocation) {
        guard let engine = engines.removeValue(forKey: location) else { return }
        engine.stop(completionHandler: nil)
    }

    func stopAll() {
        for engine in engines.values {
            engine.stop(completionHandler: nil)
        }
        engines.removeAll()
    }
}
