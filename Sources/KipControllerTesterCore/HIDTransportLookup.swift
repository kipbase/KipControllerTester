import Foundation
import GameController
import IOKit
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
/// HID device exposes them in the IORegistry. We read the registry directly instead of opening
/// `IOHIDManager`: opening a HID manager requires Input Monitoring permission and fails for
/// non-interactive apps, while registry metadata is readable without any TCC prompt.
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

    /// Official Microsoft Xbox Elite models, identified by USB/Bluetooth product ID
    /// (with a product-name fallback for firmware revisions not in the list).
    static func eliteModel(for identity: HIDControllerIdentity?) -> ControllerModel? {
        guard let identity, identity.vendorID == 0x045E else { return nil }
        switch identity.productID {
        case 0x02E3:
            return .xboxEliteSeries1
        case 0x0B00, 0x0B02, 0x0B05, 0x0B22:
            return .xboxEliteSeries2
        default:
            break
        }
        let product = identity.product.lowercased()
        guard product.contains("elite") else { return nil }
        return product.contains("series 1") ? .xboxEliteSeries1 : .xboxEliteSeries2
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
        var iterator: io_iterator_t = 0
        let result = IOServiceGetMatchingServices(
            kIOMainPortDefault,
            IOServiceMatching("IOHIDDevice"),
            &iterator
        )
        guard result == KERN_SUCCESS else { return [] }
        defer { IOObjectRelease(iterator) }

        var identities: [HIDControllerIdentity] = []
        var seen = Set<String>()

        while case let service = IOIteratorNext(iterator), service != 0 {
            defer { IOObjectRelease(service) }
            guard let properties = registryProperties(of: service) else { continue }

            let vendorID = intProperty(properties, "VendorID")
            let usagePage = intProperty(properties, "PrimaryUsagePage")
            let usage = intProperty(properties, "PrimaryUsage")
            let isGamepad = usagePage == 0x01 && (usage == 0x04 || usage == 0x05)
            guard vendorIDs.contains(vendorID) || isGamepad else { continue }

            let rawTransport = stringProperty(properties, "Transport")
            var transport = map(rawTransport)
            if transport == .unknown {
                transport = inferTransport(from: service)
            }
            guard transport != .unknown else { continue }

            let productID = intProperty(properties, "ProductID")
            let product = stringProperty(properties, "Product")
            let key = "\(vendorID)-\(productID)-\(product.lowercased())-\(transport.rawValue)"
            guard seen.insert(key).inserted else { continue }

            identities.append(HIDControllerIdentity(
                vendorID: vendorID,
                productID: productID,
                product: product,
                transport: transport
            ))
        }
        return identities
    }

    private static func registryProperties(of service: io_registry_entry_t) -> [String: Any]? {
        var unmanaged: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(
            service,
            &unmanaged,
            kCFAllocatorDefault,
            0
        ) == KERN_SUCCESS, let dictionary = unmanaged?.takeRetainedValue() as? [String: Any] else {
            return nil
        }
        return dictionary
    }

    private static func intProperty(_ properties: [String: Any], _ key: String) -> Int {
        if let value = properties[key] as? Int { return value }
        if let value = properties[key] as? NSNumber { return value.intValue }
        return 0
    }

    private static func stringProperty(_ properties: [String: Any], _ key: String) -> String {
        (properties[key] as? String) ?? ""
    }

    /// Walks up the IOService plane when the HID node itself has no transport property.
    private static func inferTransport(from service: io_registry_entry_t) -> ControllerTransport {
        var current = service
        IOObjectRetain(current)
        defer { IOObjectRelease(current) }

        for _ in 0..<6 {
            if let raw = IORegistryEntryCreateCFProperty(
                current,
                "Transport" as CFString,
                kCFAllocatorDefault,
                0
            )?.takeRetainedValue() as? String {
                let mapped = map(raw)
                if mapped != .unknown { return mapped }
            }

            var classBuffer = [CChar](repeating: 0, count: 128)
            let classResult = classBuffer.withUnsafeMutableBufferPointer { buffer in
                IOObjectGetClass(current, buffer.baseAddress)
            }
            if classResult == KERN_SUCCESS {
                let className = String(cString: classBuffer).lowercased()
                if className.contains("bluetooth") { return .bluetooth }
                if className.contains("usb") { return .usb }
            }

            var parent: io_registry_entry_t = 0
            guard IORegistryEntryGetParentEntry(current, kIOServicePlane, &parent) == KERN_SUCCESS else {
                break
            }
            IOObjectRelease(current)
            current = parent
        }
        return .unknown
    }

    static func map(_ rawTransport: String) -> ControllerTransport {
        let lower = rawTransport.lowercased()
        if lower.contains("bluetooth") { return .bluetooth }
        if lower.contains("usb") { return .usb }
        return .unknown
    }
}
