import Testing
import simd
@testable import KipControllerTesterCore

struct ControllerButtonLabelTests {
    @Test func xboxLabels() {
        #expect(ControllerButton.a.label(for: .xbox) == "A")
        #expect(ControllerButton.leftShoulder.label(for: .xbox) == "LB")
        #expect(ControllerButton.rightThumb.label(for: .xbox) == "RS")
        #expect(ControllerButton.home.label(for: .xbox) == CoreL10n.t("Xbox 键", "Xbox Button"))
        #expect(ControllerBrand.xbox.triggerLabel(left: true) == "LT")
        #expect(ControllerBrand.xbox.triggerLabel(left: false) == "RT")
    }

    @Test func playStationLabels() {
        #expect(ControllerButton.a.label(for: .playStation) == "✕")
        #expect(ControllerButton.y.label(for: .playStation) == "△")
        #expect(ControllerButton.leftShoulder.label(for: .playStation) == "L1")
        #expect(ControllerButton.view.label(for: .playStation) == "Create")
        #expect(ControllerBrand.playStation.triggerLabel(left: false) == "R2")
    }

    @Test func switchLabelsArePositionMapped() {
        // GameController maps by position: bottom button is "A" logically but reads "B" on Switch.
        #expect(ControllerButton.a.label(for: .switch) == "B")
        #expect(ControllerButton.b.label(for: .switch) == "A")
        #expect(ControllerButton.x.label(for: .switch) == "Y")
        #expect(ControllerButton.y.label(for: .switch) == "X")
        #expect(ControllerButton.view.label(for: .switch) == "−")
        #expect(ControllerButton.menu.label(for: .switch) == "+")
        #expect(ControllerBrand.switch.triggerLabel(left: true) == "ZL")
    }

    @Test func extendedButtons() {
        #expect(ControllerButton.paddle1.label(for: .xbox) == "P1")
        #expect(ControllerButton.paddle1.label(for: .playStation) == "P1")
        #expect(ControllerButton.paddle1.isExtended)
        #expect(ControllerButton.share.isExtended)
        #expect(!ControllerButton.a.isExtended)
    }
}

struct PollingRateTrackerTests {
    @Test func emptyTrackerHasZeroRate() {
        let tracker = PollingRateTracker()
        #expect(tracker.rate == 0)
        #expect(tracker.sampleCount == 0)
    }

    @Test func computesRateWithinWindow() {
        var tracker = PollingRateTracker(window: 1.0)
        for i in 0..<101 {
            tracker.record(at: Double(i) * 0.01)
        }
        // 100 intervals over 1.0s
        #expect(abs(tracker.rate - 100) < 0.001)
        #expect(tracker.sampleCount == 101)
    }

    @Test func prunesSamplesOutsideWindow() {
        var tracker = PollingRateTracker(window: 0.5)
        tracker.record(at: 0.0)
        tracker.record(at: 0.1)
        tracker.record(at: 0.2)
        tracker.record(at: 0.9)
        // Only 0.2? cutoff = 0.4, so samples older than 0.4 dropped -> [0.9] (plus 0.2 < 0.4 dropped) -> count 1
        #expect(tracker.sampleCount == 1)
        #expect(tracker.rate == 0)
    }

    @Test func resetsOnClockJump() {
        var tracker = PollingRateTracker(window: 1.0)
        tracker.record(at: 10.0)
        tracker.record(at: 10.01)
        tracker.record(at: 0.0)
        #expect(tracker.sampleCount == 1)
        #expect(tracker.rate == 0)
    }
}
