import Foundation
import GameController
import IOKit.hid

/// Basic IOKit HID facts for a connected controller.
struct HIDControllerIdentity: Sendable {
    let vendorID: Int
    let productID: Int
    let product: String
    let transport: ControllerTransport
}

/// Resolves a `GCController`'s link type (Bluetooth vs USB) and vendor/product IDs from IOKit
/// HID metadata.
///
/// GameController's `GCController` has no transport or VID/PID properties, but the underlying
/// HID device exposes them. We list HID devices for the major controller vendors and match by
/// product name/category, falling back to vendor hints and single-device matches.
enum HIDTransportLookup {
    private static let vendorIDs: [Int] = [
        0x045E, // Microsoft (Xbox)
        0x054C, // Sony (DualSense / DualShock)
        0x057E, // Nintendo
        0x0F0D, // HORI
        0x28DE, // Valve
    ]

    static func identity(for controller: GCController) -> HIDControllerIdentity? {
        let candidates = connectedDevices()
        guard !candidates.isEmpty else { return nil }

        let names = [controller.productCategory, controller.vendorName ?? ""]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }

        for candidate in candidates {
            let product = candidate.product.lowercased()
            if names.contains(product) {
                return candidate
            }
        }
        for candidate in candidates {
            let product = candidate.product.lowercased()
            if names.contains(where: { product.contains($0) || $0.contains(product) }) {
                return candidate
            }
        }

        // Third-party multi-mode pads often report generic GameController categories. Use the
        // GameController profile class as the next best clue before giving up.
        if controller.extendedGamepad is GCDualSenseGamepad,
           let match = candidates.first(where: { $0.product.lowercased().contains("dualsense") }) {
            return match
        }
        if controller.extendedGamepad is GCDualShockGamepad,
           let match = candidates.first(where: { $0.product.lowercased().contains("dualshock") }) {
            return match
        }
        if controller.extendedGamepad is GCXboxGamepad,
           let match = candidates.first(where: { $0.product.lowercased().contains("xbox") }) {
            return match
        }

        let hint = names.joined(separator: " ")
        let hintedVendor: Int?
        if hint.contains("xbox") || hint.contains("microsoft") {
            hintedVendor = 0x045E
        } else if hint.contains("dualsense") || hint.contains("dualshock")
            || hint.contains("playstation") || hint.contains("sony") {
            hintedVendor = 0x054C
        } else if hint.contains("nintendo") || hint.contains("switch")
            || hint.contains("pro controller") || hint.contains("joy-con") {
            hintedVendor = 0x057E
        } else {
            hintedVendor = nil
        }

        if let hintedVendor, let match = candidates.first(where: { $0.vendorID == hintedVendor }) {
            return match
        }
        return candidates.count == 1 ? candidates.first : nil
    }

    static func transport(for controller: GCController, brand: ControllerBrand) -> ControllerTransport {
        if let identity = identity(for: controller) {
            return identity.transport
        }
        // Fallback: scan for a device from the brand's vendor.
        let brandVendor: Int? = switch brand {
        case .xbox: 0x045E
        case .playStation: 0x054C
        case .switch: 0x057E
        case .generic: nil
        }
        guard let brandVendor else { return .unknown }
        return connectedDevices().first(where: { $0.vendorID == brandVendor })?.transport ?? .unknown
    }

    private static func connectedDevices() -> [HIDControllerIdentity] {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatching(manager, nil)
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else {
            return []
        }
        defer { IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone)) }

        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            return []
        }
        return devices.compactMap { device in
            let vendorID = (IOHIDDeviceGetProperty(device, kIOHIDVendorIDKey as CFString) as? Int) ?? 0
            let usagePage = (IOHIDDeviceGetProperty(device, kIOHIDPrimaryUsagePageKey as CFString) as? Int) ?? 0
            let usage = (IOHIDDeviceGetProperty(device, kIOHIDPrimaryUsageKey as CFString) as? Int) ?? 0
            let isGamepad = usagePage == 0x01 && (usage == 0x04 || usage == 0x05)
            guard vendorIDs.contains(vendorID) || isGamepad else { return nil }

            let rawTransport = IOHIDDeviceGetProperty(device, kIOHIDTransportKey as CFString) as? String ?? ""
            let transport = map(rawTransport)
            guard transport != .unknown else { return nil }
            let productID = (IOHIDDeviceGetProperty(device, kIOHIDProductIDKey as CFString) as? Int) ?? 0
            let product = IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString) as? String ?? ""
            return HIDControllerIdentity(
                vendorID: vendorID,
                productID: productID,
                product: product,
                transport: transport
            )
        }
    }

    static func map(_ rawTransport: String) -> ControllerTransport {
        let lower = rawTransport.lowercased()
        if lower.contains("bluetooth") { return .bluetooth }
        if lower.contains("usb") { return .usb }
        return .unknown
    }
}
