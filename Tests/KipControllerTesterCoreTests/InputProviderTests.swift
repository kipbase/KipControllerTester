import GameController
import Testing
@testable import KipControllerTesterCore

struct ControllerModelTests {
    @Test func classifiesXboxGenerationsByCapabilities() {
        #expect(ControllerModel.xbox(hasPaddles: false, hasShare: true) == .xboxSeriesX)
        #expect(ControllerModel.xbox(hasPaddles: false, hasShare: false) == .xboxOne)
        #expect(ControllerModel.xbox(hasPaddles: true, hasShare: true) == .xboxEliteSeries2)
        #expect(ControllerModel.xbox(hasPaddles: true, hasShare: false) == .xboxEliteSeries1)
    }

    @Test func xboxSeriesXCapabilitiesIncludeShare() {
        #expect(ControllerCapabilities.xboxSeriesX.buttons.contains(.share))
        #expect(ControllerCapabilities.xboxSeriesX.buttons.isSuperset(of: ControllerCapabilities.xboxStandardButtons))
        #expect(!ControllerCapabilities.xboxStandardButtons.contains(.share))
    }

    @Test func identifiesMicrosoftEliteByHID() {
        let series1 = HIDControllerIdentity(vendorID: 0x045E, productID: 0x02E3, product: "Xbox Controller", transport: .bluetooth)
        let series2 = HIDControllerIdentity(vendorID: 0x045E, productID: 0x0B00, product: "Xbox Controller", transport: .bluetooth)
        let seriesX = HIDControllerIdentity(vendorID: 0x045E, productID: 0x0B13, product: "Xbox Wireless Controller", transport: .bluetooth)
        let thirdParty = HIDControllerIdentity(vendorID: 0x2E24, productID: 0x0B00, product: "Xbox Elite Compatible", transport: .usb)
        #expect(HIDTransportLookup.eliteModel(for: series1) == .xboxEliteSeries1)
        #expect(HIDTransportLookup.eliteModel(for: series2) == .xboxEliteSeries2)
        #expect(HIDTransportLookup.eliteModel(for: seriesX) == nil)
        #expect(HIDTransportLookup.eliteModel(for: thirdParty) == nil)
        #expect(ControllerModel.xboxEliteSeries2.isXboxElite)
        #expect(!ControllerModel.xboxSeriesX.isXboxElite)
    }

    @Test func brandMapping() {
        #expect(ControllerModel.xboxSeriesX.displayName == CoreL10n.t("Xbox Series X|S 型", "Xbox Series X|S"))
        #expect(ControllerButton.share.label(for: .xbox) == "Share")
    }

    @Test func switchFaceButtonsFollowPrintedLetters() {
        // macOS GameController: buttonA is the printed A on the right, buttonB the bottom B.
        #expect(GameControllerInputProvider.logicalFaceButton(for: .a, brand: .switch) == .b)
        #expect(GameControllerInputProvider.logicalFaceButton(for: .b, brand: .switch) == .a)
        #expect(GameControllerInputProvider.logicalFaceButton(for: .x, brand: .switch) == .y)
        #expect(GameControllerInputProvider.logicalFaceButton(for: .y, brand: .switch) == .x)
        // Other brands stay positional.
        for brand in [ControllerBrand.xbox, .playStation, .generic] {
            #expect(GameControllerInputProvider.logicalFaceButton(for: .a, brand: brand) == .a)
            #expect(GameControllerInputProvider.logicalFaceButton(for: .b, brand: brand) == .b)
            #expect(GameControllerInputProvider.logicalFaceButton(for: .x, brand: brand) == .x)
            #expect(GameControllerInputProvider.logicalFaceButton(for: .y, brand: brand) == .y)
        }
        // Non-face buttons are untouched for Switch.
        #expect(GameControllerInputProvider.logicalFaceButton(for: .dpadUp, brand: .switch) == .dpadUp)
    }
}

struct ControllerRumbleLocationTests {
    @Test func noHapticsMeansNoRumble() {
        #expect(ControllerRumbleLocation.supported(from: []).isEmpty)
    }

    @Test func defaultLocalityOnlyAllowsWholeRumble() {
        let locations = ControllerRumbleLocation.supported(from: [.default, .all])
        #expect(locations == [.whole])
    }

    @Test func mapsAllLocalities() {
        let supported: Set<GCHapticsLocality> = [
            .default, .all, .handles, .leftHandle, .rightHandle, .triggers, .leftTrigger, .rightTrigger,
        ]
        let locations = ControllerRumbleLocation.supported(from: supported)
        #expect(locations == [.whole, .leftHandle, .rightHandle, .leftTrigger, .rightTrigger])
    }

    @Test func mapsPartialLocalities() {
        let locations = ControllerRumbleLocation.supported(from: [.default, .leftHandle, .rightTrigger])
        #expect(locations == [.whole, .leftHandle, .rightTrigger])
    }
}

@MainActor
struct MockProviderTests {
    @Test func recordsRumbleOnlyForSupportedLocations() {
        let provider = MockControllerInputProvider.xboxSeriesX(rumbleLocations: [.whole])
        let id = provider.devices[0].id

        #expect(provider.startRumble(deviceID: id, location: .whole, intensity: 0.6, duration: 0.5))
        #expect(!provider.startRumble(deviceID: id, location: .leftHandle, intensity: 0.6, duration: 0.5))
        #expect(provider.rumbleRequests.count == 1)
        #expect(provider.rumbleRequests[0].location == .whole)

        provider.stopRumble(deviceID: id)
        #expect(provider.stoppedRumbleLocations.count == ControllerRumbleLocation.allCases.count)
    }

    @Test func deliversSnapshots() {
        let provider = MockControllerInputProvider.xboxSeriesX()
        var received: (String, ControllerSnapshot)?
        provider.onSnapshot = { received = ($0, $1) }

        let snapshot = ControllerSnapshot(buttons: [.a, .share], leftTrigger: 0.5, timestamp: 1.0)
        provider.send(snapshot, deviceID: provider.devices[0].id)

        #expect(received?.0 == provider.devices[0].id)
        #expect(received?.1 == snapshot)
    }
}

struct ExtraButtonTests {
    @Test func extraButtonsAreCarriedByCapabilitiesAndSnapshot() {
        let extras = [
            ExtraButton(id: "button-16", index: 1),
            ExtraButton(id: "button-17", index: 2),
        ]
        let caps = ControllerCapabilities(buttons: [.a], extraButtons: extras)
        #expect(caps.extraButtons == extras)

        let snapshot = ControllerSnapshot(buttons: [.a], extraButtons: ["button-16", "button-17"])
        #expect(snapshot.extraButtons == ["button-16", "button-17"])
    }

    @MainActor
    @Test func mockDeviceKeepsExtraButtonCapabilities() {
        let extras = [ExtraButton(id: "mock-extra-1", index: 1)]
        let provider = MockControllerInputProvider.xboxSeriesX(extraButtons: extras)
        #expect(provider.devices[0].capabilities.extraButtons == extras)
    }
}

struct DualSenseTests {
    @Test func dualSenseCapabilities() {
        let caps = ControllerCapabilities.dualSense
        #expect(caps.buttons.contains(.touchpad))
        #expect(caps.buttons.contains(.menu))
        #expect(caps.buttons.contains(.view))
        #expect(caps.buttons.count == 16)
        #expect(caps.hasTouchpad)
        #expect(caps.hasMotion)
        #expect(caps.hasAdaptiveTriggers)
        #expect(caps.hasLightbar)
        #expect(ControllerModel.dualSense.displayName == CoreL10n.t("DualSense 型", "DualSense"))
        #expect(ControllerModel.dualShock4.displayName == CoreL10n.t("DualShock 4 型", "DualShock 4"))
    }

    @MainActor
    @Test func mockDualSenseRecordsAdaptiveTriggerAndLightbar() {
        let provider = MockControllerInputProvider.dualSense()
        let id = provider.devices[0].id
        #expect(provider.devices[0].model == .dualSense)
        #expect(provider.devices[0].brand == .playStation)

        #expect(provider.setAdaptiveTrigger(deviceID: id, side: .left, effect: .weapon(startPosition: 0.2, endPosition: 0.5, resistiveStrength: 0.8)))
        #expect(provider.setAdaptiveTrigger(deviceID: id, side: .right, effect: .off))
        #expect(provider.adaptiveTriggerRequests.count == 2)
        #expect(provider.adaptiveTriggerRequests[0].side == .left)
        #expect(provider.adaptiveTriggerRequests[1].effect == .off)

        #expect(provider.setLightbarColor(deviceID: id, color: LightbarColor(red: 0.1, green: 0.2, blue: 0.9)))
        #expect(provider.setLightbarColor(deviceID: id, color: nil))
        #expect(provider.lightbarRequests.count == 2)
        #expect(provider.lightbarRequests[0].color == LightbarColor(red: 0.1, green: 0.2, blue: 0.9))
        #expect(provider.lightbarRequests[1].color == nil)

        // Xbox mock does not support DualSense-only features.
        let xbox = MockControllerInputProvider.xboxSeriesX()
        #expect(!xbox.setAdaptiveTrigger(deviceID: xbox.devices[0].id, side: .left, effect: .off))
        #expect(!xbox.setLightbarColor(deviceID: xbox.devices[0].id, color: nil))
    }

    @Test func snapshotCarriesTouchpadAndMotion() {
        let snapshot = ControllerSnapshot(
            buttons: [.touchpad],
            touchPrimary: SIMD2(0.25, -0.5),
            touchSecondary: SIMD2(-0.1, 0.3),
            gyro: SIMD3(1, 2, 3),
            accel: SIMD3(0, 1, 0)
        )
        #expect(snapshot.touchPrimary == SIMD2(0.25, -0.5))
        #expect(snapshot.touchSecondary == SIMD2(-0.1, 0.3))
        #expect(snapshot.gyro == SIMD3(1, 2, 3))
        #expect(snapshot.accel == SIMD3(0, 1, 0))
    }
}


struct SwitchProTests {
    @Test func labelsAndCapabilities() {
        #expect(ControllerModel.switchPro.displayName == CoreL10n.t("Switch Pro 型", "Switch Pro"))
        #expect(ControllerButton.share.label(for: .switch) == CoreL10n.t("截图", "Capture"))
        #expect(ControllerButton.home.label(for: .switch) == "Home")
        #expect(ControllerCapabilities.switchProButtons.contains(.share))
        #expect(ControllerCapabilities.switchProButtons.contains(.home))
        #expect(!ControllerCapabilities.switchProButtons.contains(.touchpad))
    }

    @MainActor
    @Test func mockProvider() {
        let mock = MockControllerInputProvider.switchPro(rumbleLocations: [.whole, .leftHandle])
        let device = mock.devices[0]
        #expect(device.brand == .switch)
        #expect(device.model == .switchPro)
        #expect(device.transport == .bluetooth)
        #expect(device.capabilities.rumbleLocations.contains(.leftHandle))
    }
}

@MainActor
struct HomeButtonOverrideTests {
    final class StubProvider: ControllerInputProvider {
        var devices: [ControllerDeviceInfo] = []
        var onDevicesChanged: (([ControllerDeviceInfo]) -> Void)?
        var onSnapshot: ((String, ControllerSnapshot) -> Void)?
        let status: HomeButtonOverrideStatus
        var opened = false

        init(status: HomeButtonOverrideStatus) {
            self.status = status
        }

        func start() {}
        func stop() {}

        var homeButtonOverrideStatus: HomeButtonOverrideStatus { status }

        func openHomeButtonOverrideSettings() -> Bool {
            opened = true
            return true
        }

        @discardableResult
        func startRumble(
            deviceID: String,
            location: ControllerRumbleLocation,
            intensity: Float,
            duration: TimeInterval
        ) -> Bool { false }

        func stopRumble(deviceID: String, location: ControllerRumbleLocation) {}
        func stopRumble(deviceID: String) {}
    }

    @Test func defaultProviderReportsUnknownStatus() {
        let mock = MockControllerInputProvider.xboxSeriesX()
        #expect(mock.homeButtonOverrideStatus == .unknown)
        #expect(!mock.openHomeButtonOverrideSettings())
    }

    @Test func compositeForwardsHomeButtonStatusAndSettingsLink() {
        let mock = MockControllerInputProvider.xboxSeriesX()
        let handled = StubProvider(status: .systemHandled)
        let composite = CompositeControllerInputProvider(providers: [mock, handled])
        #expect(composite.homeButtonOverrideStatus == .systemHandled)
        #expect(composite.openHomeButtonOverrideSettings())
        #expect(handled.opened)
    }

    @Test func compositeIgnoresUnknownProviders() {
        let mock = MockControllerInputProvider.xboxSeriesX()
        let granted = StubProvider(status: .granted)
        let composite = CompositeControllerInputProvider(providers: [mock, granted])
        #expect(composite.homeButtonOverrideStatus == .granted)
    }
}
