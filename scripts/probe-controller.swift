// 实机探针：打印 GameController 与 IOKit HID 原始字段，并监听按键与体感。
// 用法：swift scripts/probe-controller.swift [监听秒数，默认 15]
//（先把手柄用蓝牙或 USB 连上 Mac，再运行；脚本等待 2 秒发现设备，列出信息后进入监听）
// 监听期间依次按物理 A、B、X、Y、肩键，再转动手柄，观察打印的 GC 按钮名与陀螺仪数值。

import Foundation
import GameController
import IOKit

let monitorSeconds = CommandLine.arguments.dropFirst().first.flatMap(Double.init) ?? 15.0

GCController.shouldMonitorBackgroundEvents = true
GCController.startWirelessControllerDiscovery {}
RunLoop.main.run(until: Date().addingTimeInterval(2.0))

let controllers = GCController.controllers()
print("controllers count: \(controllers.count)")

// IOKit 注册表中的 HID 设备（与 App 的 HIDTransportLookup 相同思路，不打开设备）。
func hidDevices() -> [(vendor: Int, product: Int, name: String, transport: String, usagePage: Int, usage: Int)] {
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(
        kIOMainPortDefault,
        IOServiceMatching("IOHIDDevice"),
        &iterator
    ) == KERN_SUCCESS else { return [] }
    defer { IOObjectRelease(iterator) }

    var result: [(vendor: Int, product: Int, name: String, transport: String, usagePage: Int, usage: Int)] = []
    while case let service = IOIteratorNext(iterator), service != 0 {
        defer { IOObjectRelease(service) }
        var unmanaged: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &unmanaged, kCFAllocatorDefault, 0) == KERN_SUCCESS,
              let props = unmanaged?.takeRetainedValue() as? [String: Any] else { continue }
        func int(_ key: String) -> Int { (props[key] as? NSNumber)?.intValue ?? 0 }
        func str(_ key: String) -> String { (props[key] as? String) ?? "" }
        result.append((
            vendor: int("VendorID"),
            product: int("ProductID"),
            name: str("Product"),
            transport: str("Transport"),
            usagePage: int("PrimaryUsagePage"),
            usage: int("PrimaryUsage")
        ))
    }
    return result
}

print("---- HID devices ----")
for device in hidDevices() where device.usagePage == 0x01 || device.vendor == 0x057E {
    print(String(
        format: "VID=0x%04X PID=0x%04X product=%@ transport=%@ usagePage=0x%02X usage=0x%02X",
        device.vendor, device.product, device.name, device.transport, device.usagePage, device.usage
    ))
}

func describeMotion(_ controller: GCController) -> String {
    guard let motion = controller.motion else { return "nil" }
    return "present hasRotationRate=\(motion.hasRotationRate) hasGravityAndUserAcceleration=\(motion.hasGravityAndUserAcceleration) hasAttitude=\(motion.hasAttitude)"
}

for controller in controllers {
    print("----")
    print("vendorName: \(controller.vendorName ?? "nil")")
    print("productCategory: \(controller.productCategory)")
    print("isAttachedToDevice: \(controller.isAttachedToDevice)")
    print("playerIndex: \(controller.playerIndex.rawValue)")
    print("motion: \(describeMotion(controller))")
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
        // Home 键默认是系统手势（会打开 Games / 游戏叠层），必须声明由 App 接管才会转发按键事件。
        if let home = controller.physicalInputProfile.buttons[GCInputButtonHome] ?? gamepad.buttonHome {
            home.preferredSystemGestureState = .disabled
            print("home.boundToSystemGesture: \(home.isBoundToSystemGesture) preferredSystemGestureState -> \(home.preferredSystemGestureState.rawValue)")
        }
        if let xbox = gamepad as? GCXboxGamepad {
            print("buttonShare: \(xbox.buttonShare != nil)")
            print("paddles: \(xbox.paddleButton1 != nil) \(xbox.paddleButton2 != nil) \(xbox.paddleButton3 != nil) \(xbox.paddleButton4 != nil)")
        } else {
            print("GCXboxGamepad: no")
        }
    }
    print("buttons keys: \(controller.physicalInputProfile.buttons.keys.sorted())")

    // 按键事件：打印当前按下的 GC 标准按钮名与 original profile 按钮名。
    if let gamepad = controller.extendedGamepad {
        final class ButtonMonitor {
            var last = ""
        }
        let monitor = ButtonMonitor()
        gamepad.valueChangedHandler = { pad, _ in
            var pressed: [String] = []
            if pad.buttonA.isPressed { pressed.append("buttonA") }
            if pad.buttonB.isPressed { pressed.append("buttonB") }
            if pad.buttonX.isPressed { pressed.append("buttonX") }
            if pad.buttonY.isPressed { pressed.append("buttonY") }
            if pad.leftShoulder.isPressed { pressed.append("leftShoulder") }
            if pad.rightShoulder.isPressed { pressed.append("rightShoulder") }
            if pad.leftTrigger.isPressed { pressed.append("leftTrigger") }
            if pad.rightTrigger.isPressed { pressed.append("rightTrigger") }
            if pad.dpad.up.isPressed { pressed.append("dpadUp") }
            if pad.dpad.down.isPressed { pressed.append("dpadDown") }
            if pad.dpad.left.isPressed { pressed.append("dpadLeft") }
            if pad.dpad.right.isPressed { pressed.append("dpadRight") }
            if pad.buttonMenu.isPressed { pressed.append("buttonMenu") }
            if pad.buttonOptions?.isPressed == true { pressed.append("buttonOptions") }
            if pad.buttonHome?.isPressed == true { pressed.append("buttonHome") }
            let raw = controller.physicalInputProfile.buttons
                .filter { $0.value.isPressed }
                .keys.sorted()
            let key = pressed.joined(separator: ",") + " | raw=[" + raw.joined(separator: ",") + "]"
            if key != monitor.last {
                monitor.last = key
                print("pressed: \(key)")
            }
        }
    }

    // 体感：最多每 0.5 秒打印一次旋转速率与加速度。
    if let motion = controller.motion {
        final class MotionMonitor {
            var lastPrint = Date.distantPast
        }
        let monitor = MotionMonitor()
        motion.valueChangedHandler = { m in
            let now = Date()
            guard now.timeIntervalSince(monitor.lastPrint) >= 0.5 else { return }
            monitor.lastPrint = now
            let rate = m.rotationRate
            let accel = m.acceleration
            print(String(
                format: "motion: rotationRate=(%.4f, %.4f, %.4f) acceleration=(%.3f, %.3f, %.3f)",
                rate.x, rate.y, rate.z, accel.x, accel.y, accel.z
            ))
        }
    }
}

print("---- monitoring for \(Int(monitorSeconds))s: press physical A, B, X, Y in turn, then move the controller ----")
RunLoop.main.run(until: Date().addingTimeInterval(monitorSeconds))
