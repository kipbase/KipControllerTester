import SwiftUI
import KipControllerTesterCore
import KipControllerTesterUI

@main
struct KipControllerTesterApp: App {
    private let provider: any ControllerInputProvider
    private let isCalibrationMode: Bool
    private let calibrationArt: ControllerArt.Kind
    @State private var settings = AppSettings.shared

    init() {
        let environment = ProcessInfo.processInfo.environment
        let mockMode = environment["KIPCONTROLLERTESTER_MOCK_UI"] ?? ""
        let calibrationMode = environment["KIPCONTROLLERTESTER_CALIBRATE"]
        isCalibrationMode = calibrationMode != nil
        calibrationArt = calibrationMode?.lowercased() == "elite" ? .xboxElite : .dualSense
        provider = Self.makeProvider(mockMode: mockMode)
    }

    private static func makeProvider(mockMode: String) -> any ControllerInputProvider {
        switch mockMode {
        case "1", "all", "animated":
            let mock = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: Self.xboxRumbleLocations
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "extra", "extra-all", "extra-animated":
            let mock = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: Self.xboxRumbleLocations,
                extraButtons: [
                    ExtraButton(id: "mock-extra-1", index: 1),
                    ExtraButton(id: "mock-extra-2", index: 2),
                    ExtraButton(id: "mock-extra-3", index: 3),
                ]
            )
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "elite", "elite-all", "elite-animated":
            let base = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: Self.xboxRumbleLocations
            )
            var device = base.devices[0]
            device.id = "mock-elite-series2"
            device.name = "Xbox Elite Wireless Controller Series 2"
            device.model = .xboxEliteSeries2
            device.capabilities.buttons.formUnion(ControllerCapabilities.xboxElitePaddles)
            device.transport = .bluetooth
            device.battery = ControllerBattery(level: 0.72, state: .discharging)
            let mock = MockControllerInputProvider(devices: [device])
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
                rumbleLocations: Self.xboxRumbleLocations
            )
            let dualSense = MockControllerInputProvider.dualSense(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            return MockControllerInputProvider(devices: xbox.devices + dualSense.devices)
        case "many", "many-all", "many-animated":
            let mock = MockControllerInputProvider(devices: manyMockDevices())
            mock.demoStyle = demoStyle(for: mockMode)
            return mock
        case "triple", "triple-all":
            let xbox = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: Self.xboxRumbleLocations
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

    /// Xbox pads have independent grip motors plus LT / RT impulse-trigger motors.
    private static let xboxRumbleLocations: Set<ControllerRumbleLocation> = [
        .whole, .leftHandle, .rightHandle, .leftTrigger, .rightTrigger,
    ]

    /// Seven mock controllers for checking the device strip and mixed extra-button layouts:
    /// three standard controllers without extras and four with extra buttons.
    private static func manyMockDevices() -> [ControllerDeviceInfo] {
        func xbox(
            id: String,
            name: String,
            model: ControllerModel,
            transport: ControllerTransport,
            battery: Float,
            extras: Int = 0
        ) -> ControllerDeviceInfo {
            let provider = MockControllerInputProvider.xboxSeriesX(
                rumbleLocations: Self.xboxRumbleLocations,
                extraButtons: (1...max(extras, 1)).prefix(extras).map {
                    ExtraButton(id: "\(id)-extra-\($0)", index: $0)
                }
            )
            var device = provider.devices[0]
            device.id = id
            device.name = name
            device.model = model
            device.transport = transport
            device.battery = ControllerBattery(level: battery, state: .discharging)
            return device
        }

        func dualSense(
            id: String,
            name: String,
            transport: ControllerTransport,
            battery: Float,
            extras: Int = 0
        ) -> ControllerDeviceInfo {
            let provider = MockControllerInputProvider.dualSense(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            var device = provider.devices[0]
            device.id = id
            device.name = name
            device.transport = transport
            device.battery = ControllerBattery(level: battery, state: .discharging)
            device.capabilities.extraButtons = (1...max(extras, 1)).prefix(extras).map {
                ExtraButton(id: "\(id)-extra-\($0)", index: $0)
            }
            return device
        }

        func switchPro(
            id: String,
            name: String,
            transport: ControllerTransport,
            battery: Float,
            extras: Int = 0
        ) -> ControllerDeviceInfo {
            let provider = MockControllerInputProvider.switchPro(
                rumbleLocations: [.whole, .leftHandle, .rightHandle]
            )
            var device = provider.devices[0]
            device.id = id
            device.name = name
            device.transport = transport
            device.battery = ControllerBattery(level: battery, state: .discharging)
            device.capabilities.extraButtons = (1...max(extras, 1)).prefix(extras).map {
                ExtraButton(id: "\(id)-extra-\($0)", index: $0)
            }
            return device
        }

        return [
            xbox(id: "mock-many-xsx", name: "Xbox 无线手柄", model: .xboxSeriesX, transport: .bluetooth, battery: 0.82),
            xbox(id: "mock-many-thirdxbox-a", name: "第三方 Xbox 手柄 A", model: .xboxSeriesX, transport: .bluetooth, battery: 0.67, extras: 4),
            xbox(id: "mock-many-thirdxbox-b", name: "第三方 Xbox 手柄 B", model: .xboxSeriesX, transport: .usb, battery: 0.91, extras: 2),
            dualSense(id: "mock-many-dualsense", name: "DualSense 无线手柄", transport: .bluetooth, battery: 0.64),
            dualSense(id: "mock-many-thirdplaystation", name: "第三方 PlayStation 手柄", transport: .usb, battery: 0.73, extras: 2),
            switchPro(id: "mock-many-switch", name: "Nintendo Switch Pro 手柄", transport: .bluetooth, battery: 0.78),
            switchPro(id: "mock-many-thirdswitch", name: "第三方 Switch 手柄", transport: .usb, battery: 0.51, extras: 3),
        ]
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
                HotspotCalibrationView(initialArt: calibrationArt)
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
