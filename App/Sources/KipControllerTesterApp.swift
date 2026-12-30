import SwiftUI
import KipControllerTesterCore
import KipControllerTesterUI

@main
struct KipControllerTesterApp: App {
    private let provider: any ControllerInputProvider

    init() {
        let mockMode = ProcessInfo.processInfo.environment["KIPCONTROLLERTESTER_MOCK_UI"]
        if mockMode == "1" || mockMode == "all" || mockMode == "animated" {
            let mock = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            switch mockMode {
            case "all": mock.demoStyle = .allPressed
            case "animated": mock.demoStyle = .animated
            default: break
            }
            provider = mock
        } else {
            provider = GameControllerInputProvider()
        }
    }

    var body: some Scene {
        WindowGroup("手柄测试") {
            KipControllerTesterBrowserView(provider: provider)
        }
        .defaultSize(width: 1280, height: 840)
    }
}
