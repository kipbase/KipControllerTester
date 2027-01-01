import Foundation
import IOKit
import IOKit.hid
import QuartzCore
import os

/// Decodes the IMU block of a Nintendo Switch Pro Controller HID input report `0x30`.
///
/// Layout and nominal scales follow the community protocol notes: bytes 13..<49 hold three
/// samples; each sample is six little-endian signed 16-bit values (accelerometer x/y/z then
/// gyroscope x/y/z). Values are converted to the Switch sensor frame used by nxnative:
/// acceleration in G (4096 counts/G), rotation rate in rad/s (70 mdps/count).
enum SwitchProMotionReport {
    static let reportLength = 49
    static let reportID: UInt8 = 0x30

    /// Newest (third) sample in the Switch sensor frame, or `nil` when the report is not a
    /// valid IMU report or the sample block is all zeroes (sensor off / empty report).
    static func parse(_ report: [UInt8]) -> (gyro: SIMD3<Float>, accel: SIMD3<Float>)? {
        guard report.count >= reportLength, report[0] == reportID else { return nil }

        var latest = [Int16](repeating: 0, count: 6)
        var anyNonZero = false
        for sampleIndex in 0..<3 {
            let base = 13 + 12 * sampleIndex
            for i in 0..<6 {
                let offset = base + 2 * i
                let raw = Int16(bitPattern: UInt16(report[offset]) | (UInt16(report[offset + 1]) << 8))
                if raw != 0 { anyNonZero = true }
                if sampleIndex == 2 { latest[i] = raw }
            }
        }
        guard anyNonZero else { return nil }

        let g = 1.0 / 4096.0
        let radPerCount = 0.070 * Double.pi / 180.0
        let accel = SIMD3<Float>(
            Float(Double(latest[1]) * g),
            Float(-Double(latest[0]) * g),
            Float(-Double(latest[2]) * g)
        )
        let gyro = SIMD3<Float>(
            Float(-Double(latest[4]) * radPerCount),
            Float(Double(latest[3]) * radPerCount),
            Float(Double(latest[5]) * radPerCount)
        )
        return (gyro: gyro, accel: accel)
    }
}

/// Passive listener for Switch Pro Controller (`057E:2009`) HID report `0x30`.
///
/// macOS GameController can expose a `GCMotion` whose values are all zero while the underlying
/// HID report carries live IMU data. This source opens the HID device non-exclusively (on the
/// main run loop, without sending commands or changing the OS driver's configuration), only
/// listens to the reports the driver already receives, and publishes decoded samples.
@MainActor
final class SwitchProHIDMotionSource {
    struct Sample {
        var gyro: SIMD3<Float>
        var accel: SIMD3<Float>
        var timestamp: TimeInterval
    }

    /// Called on the main thread whenever a fresh, non-zero IMU sample arrives.
    var onSample: (@MainActor (Sample) -> Void)?

    private(set) var latest: Sample?

    private final class DeviceState {
        var lastReport: TimeInterval
        var lastCounter: UInt8?

        init(now: TimeInterval) {
            self.lastReport = now
        }
    }

    private var manager: IOHIDManager?
    private var devices: [UInt: DeviceState] = [:]
    private var isStarted = false
    private let log = Logger(subsystem: "com.kipbase.KipControllerTester", category: "hid-motion")

    /// Device presence window and sample freshness window, matching the nxnative passive reader.
    private let presenceWindow: TimeInterval = 1.0
    private let sampleFreshness: TimeInterval = 0.3

    func start() {
        guard !isStarted else { return }
        isStarted = true

        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        // Matches nxnative's table: Switch Pro Controller is vendor 0x057E, product 0x2009 only.
        // TEMP DEBUG: 0x2006 included so the clone NS Pro can also be used to verify 0x30.
        let match: [[String: Any]] = [0x2009, 0x2006].map { productID in
            [
                kIOHIDVendorIDKey as String: 0x057E,
                kIOHIDProductIDKey as String: productID,
            ]
        }
        IOHIDManagerSetDeviceMatchingMultiple(manager, match as CFArray)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(manager, switchProDeviceMatched, context)
        IOHIDManagerRegisterDeviceRemovalCallback(manager, switchProDeviceRemoved, context)
        IOHIDManagerRegisterInputReportCallback(manager, switchProInputReport, context)
        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
        let result = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        self.manager = manager
        if result == kIOReturnSuccess {
            log.info("Switch Pro HID motion listener started")
        } else {
            log.error("Switch Pro HID motion listener failed to open: 0x\(String(result, radix: 16))")
        }
    }

    func stop() {
        guard isStarted else { return }
        isStarted = false
        if let manager {
            IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.commonModes.rawValue)
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        }
        manager = nil
        devices.removeAll()
        latest = nil
        onSample = nil
    }

    /// Number of HID devices that have sent a report recently.
    func activeDeviceCount(now: TimeInterval = CACurrentMediaTime()) -> Int {
        devices.values.filter { now - $0.lastReport < presenceWindow }.count
    }

    /// The newest sample when it is fresh and exactly one device is streaming.
    func freshSample(now: TimeInterval = CACurrentMediaTime()) -> Sample? {
        guard activeDeviceCount(now: now) == 1,
              let latest,
              now - latest.timestamp < sampleFreshness
        else { return nil }
        return latest
    }

    fileprivate func handleDeviceMatched(key: UInt, product: String) {
        devices[key] = DeviceState(now: CACurrentMediaTime())
        log.info("Switch Pro HID device matched: \(product, privacy: .public)")
    }

    fileprivate func handleDeviceRemoved(key: UInt) {
        devices.removeValue(forKey: key)
        log.info("Switch Pro HID device removed")
    }

    fileprivate func handleInputReport(key: UInt, bytes: [UInt8]) {
        guard bytes.count >= SwitchProMotionReport.reportLength, bytes[0] == SwitchProMotionReport.reportID else { return }
        let now = CACurrentMediaTime()
        // Only devices accepted by the matching callback count; skipped synthetic devices never do.
        guard let state = devices[key] else { return }
        state.lastReport = now

        // Repeated timer counter means the same report was delivered again, not another IMU block.
        if let lastCounter = state.lastCounter, lastCounter == bytes[1] { return }
        state.lastCounter = bytes[1]

        guard let decoded = SwitchProMotionReport.parse(bytes) else { return }
        let sample = Sample(gyro: decoded.gyro, accel: decoded.accel, timestamp: now)
        latest = sample
        onSample?(sample)
    }

    nonisolated fileprivate static func key(for device: IOHIDDevice) -> UInt {
        UInt(bitPattern: Unmanaged.passUnretained(device).toOpaque())
    }
}

private func switchProDeviceMatched(
    context: UnsafeMutableRawPointer?,
    result: IOReturn,
    sender: UnsafeMutableRawPointer?,
    device: IOHIDDevice
) {
    guard let context, result == kIOReturnSuccess else { return }
    // Skip synthetic HID devices created by GameController, like nxnative does.
    if (IOHIDDeviceGetProperty(device, "GCSyntheticDevice" as CFString) as? Bool) == true { return }
    let key = SwitchProHIDMotionSource.key(for: device)
    let product = IOHIDDeviceGetProperty(device, kIOHIDProductKey as CFString) as? String ?? "?"
    let source = Unmanaged<SwitchProHIDMotionSource>.fromOpaque(context).takeUnretainedValue()
    MainActor.assumeIsolated {
        source.handleDeviceMatched(key: key, product: product)
    }
}

private func switchProDeviceRemoved(
    context: UnsafeMutableRawPointer?,
    result: IOReturn,
    sender: UnsafeMutableRawPointer?,
    device: IOHIDDevice
) {
    guard let context else { return }
    let key = SwitchProHIDMotionSource.key(for: device)
    let source = Unmanaged<SwitchProHIDMotionSource>.fromOpaque(context).takeUnretainedValue()
    MainActor.assumeIsolated {
        source.handleDeviceRemoved(key: key)
    }
}

private func switchProInputReport(
    context: UnsafeMutableRawPointer?,
    result: IOReturn,
    sender: UnsafeMutableRawPointer?,
    type: IOHIDReportType,
    reportID: UInt32,
    report: UnsafeMutablePointer<UInt8>,
    reportLength: CFIndex
) {
    guard let context, let sender else { return }
    guard reportLength >= SwitchProMotionReport.reportLength else { return }
    let device = Unmanaged<IOHIDDevice>.fromOpaque(sender).takeUnretainedValue()
    let key = SwitchProHIDMotionSource.key(for: device)
    let bytes = Array(UnsafeBufferPointer(start: report, count: SwitchProMotionReport.reportLength))
    let source = Unmanaged<SwitchProHIDMotionSource>.fromOpaque(context).takeUnretainedValue()
    MainActor.assumeIsolated {
        source.handleInputReport(key: key, bytes: bytes)
    }
}
