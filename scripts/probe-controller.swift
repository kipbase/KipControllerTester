// 临时实机探针：打印 GameController 读到的 XBOX 手柄原始字段。
// 用法：swift scripts/probe-controller.swift
//（先把手柄用蓝牙或 USB 连上 Mac，再运行；脚本等待 2 秒后列出当前控制器）

import Foundation
import GameController

GCController.startWirelessControllerDiscovery {}
RunLoop.main.run(until: Date().addingTimeInterval(2.0))

let controllers = GCController.controllers()
print("controllers count: \(controllers.count)")

for controller in controllers {
    print("----")
    print("vendorName: \(controller.vendorName ?? "nil")")
    print("productCategory: \(controller.productCategory)")
    print("isAttachedToDevice: \(controller.isAttachedToDevice)")
    print("playerIndex: \(controller.playerIndex.rawValue)")
    if let battery = controller.battery {
        print("battery: level=\(battery.batteryLevel) state=\(battery.batteryState.rawValue)")
    } else {
        print("battery: nil")
    }
    if let haptics = controller.haptics {
        print("supportedLocalities: \(haptics.supportedLocalities.map(\.rawValue).sorted())")
    } else {
        print("haptics: nil")
    }
    print("extendedGamepad: \(controller.extendedGamepad.map { String(describing: type(of: $0)) } ?? "nil")")
    if let gamepad = controller.extendedGamepad {
        print("buttonMenu: \(gamepad.buttonMenu != nil) buttonOptions: \(gamepad.buttonOptions != nil) buttonHome: \(gamepad.buttonHome != nil)")
        if let xbox = gamepad as? GCXboxGamepad {
            print("buttonShare: \(xbox.buttonShare != nil)")
            print("paddles: \(xbox.paddleButton1 != nil) \(xbox.paddleButton2 != nil) \(xbox.paddleButton3 != nil) \(xbox.paddleButton4 != nil)")
        } else {
            print("GCXboxGamepad: no")
        }
    }
    print("buttons keys: \(controller.physicalInputProfile.buttons.keys.sorted())")
}
