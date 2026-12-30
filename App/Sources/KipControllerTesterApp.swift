import SwiftUI
import KipControllerTesterCore
import KipControllerTesterUI

@main
struct KipControllerTesterApp: App {
    private let provider: any ControllerInputProvider

    init() {
        let mockMode = ProcessInfo.processInfo.environment["KIPCONTROLLERTESTER_MOCK_UI"] ?? ""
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
        case "dualsense", "dualsense-all", "dualsense-animated":
            let mock = MockControllerInputProvider.dualSense(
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
        WindowGroup("手柄测试") {
            KipControllerTesterBrowserView(provider: provider)
        }
        .defaultSize(width: 1280, height: 840)
    }
}
