import Foundation
import Observation
import KipControllerTesterCore
import QuartzCore

/// Shared state for both the standalone browser and the single-device panel.
@MainActor
@Observable
public final class ControllerTesterModel {
    public let provider: any ControllerInputProvider
    public let fixedDeviceID: String?

    public private(set) var devices: [ControllerDeviceInfo] = []
    public var selectedDeviceID: String? {
        didSet {
            guard oldValue != selectedDeviceID else { return }
            resetSession()
            if let selectedDeviceID, let cached = latestSnapshots[selectedDeviceID] {
                handle(cached)
            }
        }
    }

    public private(set) var snapshot = ControllerSnapshot()
    public private(set) var pollingRate: Double = 0
    public private(set) var testedButtons: Set<ControllerButton> = []
    public private(set) var testedExtraButtons: Set<String> = []

    private var tracker = PollingRateTracker(window: 1.0)
    private var lastSnapshotTime: TimeInterval = 0
    private var latestSnapshots: [String: ControllerSnapshot] = [:]
    private var timerTask: Task<Void, Never>?
    private var isStarted = false

    public init(provider: any ControllerInputProvider, fixedDeviceID: String? = nil) {
        self.provider = provider
        self.fixedDeviceID = fixedDeviceID
        self.selectedDeviceID = fixedDeviceID
    }

    public var selectedDevice: ControllerDeviceInfo? {
        guard let selectedDeviceID else { return nil }
        return devices.first { $0.id == selectedDeviceID }
    }

    // MARK: - Lifecycle

    public func start() {
        guard !isStarted else { return }
        isStarted = true

        provider.onDevicesChanged = { [weak self] devices in
            guard let self else { return }
            self.devices = devices
            if let fixed = self.fixedDeviceID {
                self.selectedDeviceID = fixed
            } else if let current = self.selectedDeviceID, devices.contains(where: { $0.id == current }) {
                // keep selection
            } else {
                self.selectedDeviceID = devices.first?.id
            }
        }
        provider.onSnapshot = { [weak self] deviceID, snapshot in
            guard let self else { return }
            self.latestSnapshots[deviceID] = snapshot
            guard deviceID == self.selectedDeviceID else { return }
            self.handle(snapshot)
        }

        provider.start()

        devices = provider.devices
        if let fixed = fixedDeviceID {
            selectedDeviceID = fixed
        } else if selectedDeviceID == nil {
            selectedDeviceID = devices.first?.id
        }
        startTimer()
    }

    public func stop() {
        guard isStarted else { return }
        isStarted = false
        timerTask?.cancel()
        timerTask = nil
        provider.stop()
    }

    // MARK: - Input

    private func handle(_ snapshot: ControllerSnapshot) {
        self.snapshot = snapshot
        if snapshot.timestamp > 0 {
            lastSnapshotTime = snapshot.timestamp
            tracker.record(at: snapshot.timestamp)
            pollingRate = tracker.rate
        }
        if !snapshot.buttons.isEmpty {
            testedButtons.formUnion(snapshot.buttons)
        }
        if !snapshot.extraButtons.isEmpty {
            testedExtraButtons.formUnion(snapshot.extraButtons)
        }
    }

    private func resetSession() {
        snapshot = ControllerSnapshot()
        testedButtons.removeAll()
        testedExtraButtons.removeAll()
        pollingRate = 0
        lastSnapshotTime = 0
        tracker.reset()
    }

    private func startTimer() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(400))
                self?.refreshStaleState()
            }
        }
    }

    private func refreshStaleState() {
        guard lastSnapshotTime > 0 else { return }
        if CACurrentMediaTime() - lastSnapshotTime > 1.1 {
            pollingRate = 0
            lastSnapshotTime = 0
            tracker.reset()
        }
    }

    // MARK: - Rumble

    public func triggerRumble(_ location: ControllerRumbleLocation) {
        guard let selectedDeviceID else { return }
        _ = provider.startRumble(
            deviceID: selectedDeviceID,
            location: location,
            intensity: 0.9,
            duration: 1.5
        )
    }

    // MARK: - DualSense extras

    public func setAdaptiveTrigger(side: AdaptiveTriggerSide, effect: AdaptiveTriggerEffect) {
        guard let selectedDeviceID else { return }
        _ = provider.setAdaptiveTrigger(deviceID: selectedDeviceID, side: side, effect: effect)
    }

    public func setLightbarColor(_ color: LightbarColor?) {
        guard let selectedDeviceID else { return }
        _ = provider.setLightbarColor(deviceID: selectedDeviceID, color: color)
    }
}
