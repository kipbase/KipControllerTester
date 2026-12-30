import Foundation

public enum ControllerTransport: String, Sendable, Codable {
    case usb
    case bluetooth
    case wireless
    case unknown

    public var displayName: String {
        switch self {
        case .usb: "USB"
        case .bluetooth: CoreL10n.t("蓝牙", "Bluetooth")
        case .wireless: CoreL10n.t("无线", "Wireless")
        case .unknown: CoreL10n.t("未知", "Unknown")
        }
    }
}

public enum ControllerBatteryState: String, Sendable, Codable {
    case unknown
    case discharging
    case charging
    case full
}

public struct ControllerBattery: Equatable, Sendable {
    /// 0...1
    public var level: Float
    public var state: ControllerBatteryState

    public init(level: Float, state: ControllerBatteryState) {
        self.level = level
        self.state = state
    }
}

/// Metadata of one connected controller.
public struct ControllerDeviceInfo: Identifiable, Equatable, Sendable {
    /// Provider-scoped stable identifier (bridged to `GCController` identity by the provider).
    public var id: String
    public var name: String
    public var vendorName: String?
    public var brand: ControllerBrand
    public var model: ControllerModel
    public var transport: ControllerTransport
    public var battery: ControllerBattery?
    public var capabilities: ControllerCapabilities

    public init(
        id: String,
        name: String,
        vendorName: String? = nil,
        brand: ControllerBrand = .generic,
        model: ControllerModel = .generic,
        transport: ControllerTransport = .unknown,
        battery: ControllerBattery? = nil,
        capabilities: ControllerCapabilities = ControllerCapabilities()
    ) {
        self.id = id
        self.name = name
        self.vendorName = vendorName
        self.brand = brand
        self.model = model
        self.transport = transport
        self.battery = battery
        self.capabilities = capabilities
    }
}
