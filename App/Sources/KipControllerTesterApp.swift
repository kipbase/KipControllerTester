import SwiftUI
import KipControllerTesterUI

@main
struct KipControllerTesterApp: App {
    var body: some Scene {
        WindowGroup("手柄测试") {
            ControllerTesterRootView()
        }
    }
}
