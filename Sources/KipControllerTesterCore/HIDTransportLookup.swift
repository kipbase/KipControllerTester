import Foundation
import GameController
import IOKit.hid

/// Resolves a `GCController`'s link type (Bluetooth vs USB) from IOKit HID metadata.
///
/// GameController's `GCController` has no transport property, but the underlying HID device
/// exposes `kIOHIDTransportKey`. We list HID devices for the major controller vendors and
/// match by product category, falling back to vendor match when there is a single candidate.
enum HIDTransportLookup {
    private static let vendorIDs: [Int] = [
        0x045E, // Microsoft (Xbox)
        0x054C, // Sony (DualSense / DualShock)
        0x057E, // Nintendo
        0x0F0D, // HORI
        0x28DE, // Valve
    ]

    static func transport(for controller: GCController, brand: ControllerBrand) -> ControllerTransport {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        let matching: [[String: Any]] = vendorIDs.map { [kIOHIDVendorIDKey as String: $0] }
        IOHIDManagerSetDeviceMatchingMultiple(manager, matching as CFArray)
        guard IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone)) == kIOReturnSuccess else {
            return .unknown
        }
        defer { IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone)) }

        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            return .unknown
        }

        let category = controller.productCategory.lowercased()
        var vendorFallback: ControllerTransport?

        for device in devices {
            let product = (IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString) as? String ?? "").lowercased()
            let rawTransport = IOHIDDeviceGetProperty(device, kIOHIDTransportKey as CFString) as? String ?? ""
            let resolved = map(rawTransport)
            guard resolved != .unknown else { continue }

            if !category.isEmpty, product == category {
                return resolved
            }

            if vendorFallback == nil {
                let vendorID = (IOHIDDeviceGetProperty(device, kIOHIDVendorIDKey as CFString) as? Int) ?? 0
                if vendorMatches(vendorID: vendorID, brand: brand) {
                    vendorFallback = resolved
                }
            }
        }

        return vendorFallback ?? .unknown
    }

    private static func vendorMatches(vendorID: Int, brand: ControllerBrand) -> Bool {
        switch brand {
        case .xbox: vendorID == 0x045E
        case .playStation: vendorID == 0x054C
        case .switch: vendorID == 0x057E
        case .generic: true
        }
    }

    static func map(_ rawTransport: String) -> ControllerTransport {
        let lower = rawTransport.lowercased()
        if lower.contains("bluetooth") { return .bluetooth }
        if lower.contains("usb") { return .usb }
        return .unknown
    }
}
