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

    @Test func brandMapping() {
        #expect(ControllerModel.xboxSeriesX.displayName == "Xbox Series X|S 型")
        #expect(ControllerButton.share.label(for: .xbox) == "Share")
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
