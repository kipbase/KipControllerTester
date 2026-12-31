import SwiftUI
import KipControllerTesterCore
import KipControllerTesterUI

@main
struct KipControllerTesterApp: App {
    private let provider: any ControllerInputProvider
    private let isCalibrationMode: Bool
    @State private var settings = AppSettings.shared

    init() {
        let environment = ProcessInfo.processInfo.environment
        let mockMode = environment["KIPCONTROLLERTESTER_MOCK_UI"] ?? ""
        isCalibrationMode = environment["KIPCONTROLLERTESTER_CALIBRATE"] != nil
        provider = Self.makeProvider(mockMode: mockMode)
    }

    private static func makeProvider(mockMode: String) -> any ControllerInputProvider {
        switch mockMode {
        case "1", "all", "animated":
            let mock = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "extra", "extra-all", "extra-animated":
            let mock = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: [.whole, .leftHandle, .rightHandle],
                extraButtons: [
                    ExtraButton(id: "mock-extra-1", index: 1),
                    ExtraButton(id: "mock-extra-2", index: 2),
                    ExtraButton(id: "mock-extra-3", index: 3),
                ]
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "dualsense", "dualsense-all", "dualsense-animated":
            let mock = MockControllerInputProvider.dualSense(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "switch", "switch-all", "switch-animated":
            let mock = MockControllerInputProvider.switchPro(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "both":
            let xbox = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            let dualSense = MockControllerInputProvider.dualSense(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            return MockControllerInputProvider(devices: xbox.devices + dualSense.devices)
        case "triple", "triple-all":
            let xbox = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            let dualSense = MockControllerInputProvider.dualSense(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            let switchPro = MockControllerInputProvider.switchPro(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            let mock = MockControllerInputProvider(
                devices: xbox.devices + dualSense.devices + switchPro.devices
            )
            mock.demoStyle = mockMode == "triple-all" ? .allPressed : .none
            return CompositeControllerInputProvider(
                providers: [mock, GameControllerInputProvider()]
            )
        default:
            return GameControllerInputProvider()
        }
    }

    private static func demoStyle(for mockMode: String) -> MockDemoStyle {
        if mockMode.hasSuffix("-all") || mockMode == "all" { return .allPressed }
        if mockMode.hasSuffix("-animated") || mockMode == "animated" { return .animated }
        return .none
    }

    var body: some Scene {
        let _ = settings.language
        WindowGroup("KipControllerTester") {
            if isCalibrationMode {
                HotspotCalibrationView()
            } else {
                KipControllerTesterBrowserView(provider: provider)
            }
        }
        .defaultSize(width: 1280, height: 840)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(L10n.t("关于 KipControllerTester", "About KipControllerTester")) {
                    AboutWindowController.shared.show()
                }
            }
        }
    }
}
