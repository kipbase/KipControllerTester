import AppKit
import SwiftUI
import KipControllerTesterCore

/// Loads bundled controller artwork and describes button hotspots in normalized image coordinates.
enum ControllerArt {
    enum Kind {
        case xboxSeriesX
        case dualSense
        case switchPro

        @MainActor
        func image() -> NSImage? {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxImage()
            case .dualSense: ControllerArt.dualSenseImage()
            case .switchPro: ControllerArt.switchProImage()
            }
        }

        var aspectRatio: CGFloat {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxAspectRatio
            case .dualSense: ControllerArt.dualSenseAspectRatio
            case .switchPro: ControllerArt.switchProAspectRatio
            }
        }

        /// Pixel dimensions of the bundled artwork; used for pixel-level calibration nudges.
        var pixelSize: CGSize {
            switch self {
            case .xboxSeriesX: CGSize(width: 962, height: 670)
            case .dualSense: CGSize(width: 1013, height: 671)
            case .switchPro: CGSize(width: 952, height: 663)
            }
        }

        var hotspots: [ButtonHotspot] {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxHotspots
            case .dualSense: ControllerArt.dualSenseHotspots
            case .switchPro: ControllerArt.switchProHotspots
            }
        }

        /// Artwork used for a given device model.
        static func artwork(for model: ControllerModel) -> Kind {
            switch model {
            case .dualSense, .dualShock4: .dualSense
            case .switchPro: .switchPro
            default: .xboxSeriesX
            }
        }
    }

    @MainActor
    static func xsxImage() -> NSImage? {
        loadImage(named: "xsx-controller")
    }

    @MainActor
    static func dualSenseImage() -> NSImage? {
        loadImage(named: "dualsense-controller")
    }

    @MainActor
    static func switchProImage() -> NSImage? {
        loadImage(named: "switch-pro-controller")
    }

    @MainActor
    private static func loadImage(named name: String) -> NSImage? {
        guard let url = Bundle.module.url(forResource: name, withExtension: "png") else {
            return nil
        }
        return NSImage(contentsOf: url)
    }

    static let xsxAspectRatio: CGFloat = 962.0 / 670.0

    /// Hotspot coordinates measured on the 962×670 art (x/y are fractions of width/height,
    /// radii/sizes are fractions of width unless noted).
    static let xsxHotspots: [ButtonHotspot] = [
        .init(button: .home, kind: .circle(x: 0.4998, y: 0.1290, r: 0.0390)),
        .init(button: .view, kind: .circle(x: 0.4268, y: 0.2740, r: 0.0218)),
        .init(button: .menu, kind: .circle(x: 0.5730, y: 0.2725, r: 0.0218)),
        .init(button: .share, kind: .roundedRect(x: 0.5000, y: 0.3550, w: 0.0551, h: 0.0448, corner: 0.5000)),
        .init(button: .a, kind: .circle(x: 0.7589, y: 0.3745, r: 0.0338)),
        .init(button: .b, kind: .circle(x: 0.8260, y: 0.2820, r: 0.0340)),
        .init(button: .x, kind: .circle(x: 0.6901, y: 0.2755, r: 0.0340)),
        .init(button: .y, kind: .circle(x: 0.7580, y: 0.1820, r: 0.0340)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.2986, y: 0.4750), CGPoint(x: 0.3033, y: 0.4600), CGPoint(x: 0.3131, y: 0.4400), CGPoint(x: 0.3247, y: 0.4250), CGPoint(x: 0.3412, y: 0.4120), CGPoint(x: 0.3675, y: 0.4050), CGPoint(x: 0.3938, y: 0.4120), CGPoint(x: 0.4103, y: 0.4250), CGPoint(x: 0.4219, y: 0.4400), CGPoint(x: 0.4317, y: 0.4600), CGPoint(x: 0.4364, y: 0.4750)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.2999, y: 0.5500), CGPoint(x: 0.3079, y: 0.5700), CGPoint(x: 0.3166, y: 0.5850), CGPoint(x: 0.3278, y: 0.5980), CGPoint(x: 0.3412, y: 0.6080), CGPoint(x: 0.3675, y: 0.6150), CGPoint(x: 0.3938, y: 0.6080), CGPoint(x: 0.4072, y: 0.5980), CGPoint(x: 0.4184, y: 0.5850), CGPoint(x: 0.4271, y: 0.5700), CGPoint(x: 0.4351, y: 0.5500)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.3430, y: 0.4750), CGPoint(x: 0.2986, y: 0.4750), CGPoint(x: 0.2958, y: 0.4900), CGPoint(x: 0.2944, y: 0.5120), CGPoint(x: 0.2958, y: 0.5300), CGPoint(x: 0.2999, y: 0.5500), CGPoint(x: 0.3430, y: 0.5500)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.3930, y: 0.4750), CGPoint(x: 0.3930, y: 0.5500), CGPoint(x: 0.4351, y: 0.5500), CGPoint(x: 0.4392, y: 0.5300), CGPoint(x: 0.4406, y: 0.5120), CGPoint(x: 0.4392, y: 0.4900), CGPoint(x: 0.4364, y: 0.4750)])),
        .init(button: .leftThumb, kind: .circle(x: 0.2427, y: 0.2739, r: 0.0572)),
        .init(button: .rightThumb, kind: .circle(x: 0.6329, y: 0.4905, r: 0.0572)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.1460, y: 0.1120), CGPoint(x: 0.1500, y: 0.1090), CGPoint(x: 0.1600, y: 0.0880), CGPoint(x: 0.1700, y: 0.0700), CGPoint(x: 0.1800, y: 0.0570), CGPoint(x: 0.2000, y: 0.0390), CGPoint(x: 0.2200, y: 0.0240), CGPoint(x: 0.2500, y: 0.0100), CGPoint(x: 0.2800, y: 0.0030), CGPoint(x: 0.3000, y: 0.0015), CGPoint(x: 0.3200, y: 0.0045), CGPoint(x: 0.3300, y: 0.0160), CGPoint(x: 0.3400, y: 0.0280), CGPoint(x: 0.3430, y: 0.0390), CGPoint(x: 0.3300, y: 0.0420), CGPoint(x: 0.3200, y: 0.0400), CGPoint(x: 0.3000, y: 0.0400), CGPoint(x: 0.2800, y: 0.0430), CGPoint(x: 0.2500, y: 0.0490), CGPoint(x: 0.2200, y: 0.0590), CGPoint(x: 0.2000, y: 0.0740), CGPoint(x: 0.1800, y: 0.0830), CGPoint(x: 0.1600, y: 0.1060), CGPoint(x: 0.1500, y: 0.1130)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.8540, y: 0.1120), CGPoint(x: 0.8500, y: 0.1090), CGPoint(x: 0.8400, y: 0.0880), CGPoint(x: 0.8300, y: 0.0700), CGPoint(x: 0.8200, y: 0.0570), CGPoint(x: 0.8000, y: 0.0390), CGPoint(x: 0.7800, y: 0.0240), CGPoint(x: 0.7500, y: 0.0100), CGPoint(x: 0.7200, y: 0.0030), CGPoint(x: 0.7000, y: 0.0015), CGPoint(x: 0.6800, y: 0.0045), CGPoint(x: 0.6700, y: 0.0160), CGPoint(x: 0.6600, y: 0.0280), CGPoint(x: 0.6570, y: 0.0390), CGPoint(x: 0.6700, y: 0.0420), CGPoint(x: 0.6800, y: 0.0400), CGPoint(x: 0.7000, y: 0.0400), CGPoint(x: 0.7200, y: 0.0430), CGPoint(x: 0.7500, y: 0.0490), CGPoint(x: 0.7800, y: 0.0590), CGPoint(x: 0.8000, y: 0.0740), CGPoint(x: 0.8200, y: 0.0830), CGPoint(x: 0.8400, y: 0.1060), CGPoint(x: 0.8500, y: 0.1130)])),
    ]

    static let dualSenseAspectRatio: CGFloat = 1013.0 / 671.0

    /// Hotspot coordinates measured on the 1013×671 DualSense art (front face buttons only;
    /// L2/R2 and sticks are visible in the trigger/stick cards).
    static let dualSenseHotspots: [ButtonHotspot] = [
        .init(button: .touchpad, kind: .polygon(points: [CGPoint(x: 0.2960, y: 0.0560), CGPoint(x: 0.3020, y: 0.0360), CGPoint(x: 0.3200, y: 0.0260), CGPoint(x: 0.3500, y: 0.0210), CGPoint(x: 0.4000, y: 0.0150), CGPoint(x: 0.4500, y: 0.0130), CGPoint(x: 0.5000, y: 0.0120), CGPoint(x: 0.5500, y: 0.0130), CGPoint(x: 0.6000, y: 0.0150), CGPoint(x: 0.6500, y: 0.0210), CGPoint(x: 0.6800, y: 0.0260), CGPoint(x: 0.6980, y: 0.0360), CGPoint(x: 0.7040, y: 0.0560), CGPoint(x: 0.6980, y: 0.0800), CGPoint(x: 0.6960, y: 0.1000), CGPoint(x: 0.6930, y: 0.1200), CGPoint(x: 0.6890, y: 0.1500), CGPoint(x: 0.6850, y: 0.1800), CGPoint(x: 0.6810, y: 0.2000), CGPoint(x: 0.6770, y: 0.2300), CGPoint(x: 0.6750, y: 0.2500), CGPoint(x: 0.6720, y: 0.2700), CGPoint(x: 0.6680, y: 0.2900), CGPoint(x: 0.6630, y: 0.3100), CGPoint(x: 0.6600, y: 0.3160), CGPoint(x: 0.6500, y: 0.3220), CGPoint(x: 0.6400, y: 0.3290), CGPoint(x: 0.6300, y: 0.3340), CGPoint(x: 0.6000, y: 0.3370), CGPoint(x: 0.5500, y: 0.3380), CGPoint(x: 0.5000, y: 0.3380), CGPoint(x: 0.4500, y: 0.3380), CGPoint(x: 0.4000, y: 0.3370), CGPoint(x: 0.3750, y: 0.3350), CGPoint(x: 0.3600, y: 0.3310), CGPoint(x: 0.3500, y: 0.3220), CGPoint(x: 0.3400, y: 0.3100), CGPoint(x: 0.3340, y: 0.3050), CGPoint(x: 0.3300, y: 0.2900), CGPoint(x: 0.3270, y: 0.2700), CGPoint(x: 0.3240, y: 0.2500), CGPoint(x: 0.3210, y: 0.2300), CGPoint(x: 0.3170, y: 0.2000), CGPoint(x: 0.3140, y: 0.1800), CGPoint(x: 0.3100, y: 0.1500), CGPoint(x: 0.3060, y: 0.1200), CGPoint(x: 0.3030, y: 0.1000), CGPoint(x: 0.3000, y: 0.0800)])),
        .init(button: .view, kind: .roundedRect(x: 0.2660, y: 0.1580, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .menu, kind: .roundedRect(x: 0.7330, y: 0.1560, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .home, kind: .circle(x: 0.5000, y: 0.4850, r: 0.0395)),
        .init(button: .y, kind: .circle(x: 0.8120, y: 0.1775, r: 0.0336)),
        .init(button: .x, kind: .circle(x: 0.7380, y: 0.2875, r: 0.0336)),
        .init(button: .b, kind: .circle(x: 0.8850, y: 0.2875, r: 0.0336)),
        .init(button: .a, kind: .circle(x: 0.8120, y: 0.3975, r: 0.0336)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.1560, y: 0.1900), CGPoint(x: 0.1580, y: 0.1720), CGPoint(x: 0.1670, y: 0.1580), CGPoint(x: 0.1800, y: 0.1520), CGPoint(x: 0.1950, y: 0.1520), CGPoint(x: 0.2080, y: 0.1580), CGPoint(x: 0.2170, y: 0.1720), CGPoint(x: 0.2190, y: 0.1900), CGPoint(x: 0.2140, y: 0.2140), CGPoint(x: 0.2030, y: 0.2380), CGPoint(x: 0.1880, y: 0.2630), CGPoint(x: 0.1750, y: 0.2380), CGPoint(x: 0.1630, y: 0.2140), CGPoint(x: 0.1570, y: 0.2000)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.1730, y: 0.2860), CGPoint(x: 0.1580, y: 0.2640), CGPoint(x: 0.1460, y: 0.2510), CGPoint(x: 0.1320, y: 0.2460), CGPoint(x: 0.1170, y: 0.2480), CGPoint(x: 0.1060, y: 0.2590), CGPoint(x: 0.1020, y: 0.2750), CGPoint(x: 0.1020, y: 0.2990), CGPoint(x: 0.1060, y: 0.3140), CGPoint(x: 0.1160, y: 0.3230), CGPoint(x: 0.1310, y: 0.3260), CGPoint(x: 0.1460, y: 0.3210), CGPoint(x: 0.1580, y: 0.3080), CGPoint(x: 0.1660, y: 0.2980)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.2030, y: 0.2860), CGPoint(x: 0.2180, y: 0.2640), CGPoint(x: 0.2300, y: 0.2510), CGPoint(x: 0.2440, y: 0.2460), CGPoint(x: 0.2590, y: 0.2480), CGPoint(x: 0.2700, y: 0.2590), CGPoint(x: 0.2740, y: 0.2750), CGPoint(x: 0.2740, y: 0.2990), CGPoint(x: 0.2700, y: 0.3140), CGPoint(x: 0.2600, y: 0.3230), CGPoint(x: 0.2450, y: 0.3260), CGPoint(x: 0.2300, y: 0.3210), CGPoint(x: 0.2180, y: 0.3080), CGPoint(x: 0.2100, y: 0.2980)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.1880, y: 0.3270), CGPoint(x: 0.2020, y: 0.3500), CGPoint(x: 0.2130, y: 0.3730), CGPoint(x: 0.2180, y: 0.3910), CGPoint(x: 0.2170, y: 0.4040), CGPoint(x: 0.2090, y: 0.4130), CGPoint(x: 0.1960, y: 0.4170), CGPoint(x: 0.1800, y: 0.4170), CGPoint(x: 0.1670, y: 0.4130), CGPoint(x: 0.1590, y: 0.4040), CGPoint(x: 0.1580, y: 0.3910), CGPoint(x: 0.1630, y: 0.3730), CGPoint(x: 0.1740, y: 0.3500)])),
        .init(button: .leftThumb, kind: .circle(x: 0.3389, y: 0.4961, r: 0.0602)),
        .init(button: .rightThumb, kind: .circle(x: 0.6601, y: 0.4961, r: 0.0600)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.1200, y: 0.0700), CGPoint(x: 0.1230, y: 0.0500), CGPoint(x: 0.1300, y: 0.0390), CGPoint(x: 0.1400, y: 0.0300), CGPoint(x: 0.1500, y: 0.0220), CGPoint(x: 0.1600, y: 0.0160), CGPoint(x: 0.1700, y: 0.0120), CGPoint(x: 0.1800, y: 0.0070), CGPoint(x: 0.1900, y: 0.0040), CGPoint(x: 0.2000, y: 0.0010), CGPoint(x: 0.2250, y: 0.0010), CGPoint(x: 0.2400, y: 0.0040), CGPoint(x: 0.2500, y: 0.0070), CGPoint(x: 0.2540, y: 0.0140), CGPoint(x: 0.2540, y: 0.0360), CGPoint(x: 0.2500, y: 0.0360), CGPoint(x: 0.2400, y: 0.0370), CGPoint(x: 0.2300, y: 0.0400), CGPoint(x: 0.2200, y: 0.0420), CGPoint(x: 0.2100, y: 0.0450), CGPoint(x: 0.2000, y: 0.0460), CGPoint(x: 0.1900, y: 0.0490), CGPoint(x: 0.1800, y: 0.0520), CGPoint(x: 0.1700, y: 0.0550), CGPoint(x: 0.1600, y: 0.0580), CGPoint(x: 0.1500, y: 0.0610), CGPoint(x: 0.1400, y: 0.0640), CGPoint(x: 0.1300, y: 0.0670), CGPoint(x: 0.1250, y: 0.0700)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.8800, y: 0.0700), CGPoint(x: 0.8770, y: 0.0500), CGPoint(x: 0.8700, y: 0.0390), CGPoint(x: 0.8600, y: 0.0300), CGPoint(x: 0.8500, y: 0.0220), CGPoint(x: 0.8400, y: 0.0160), CGPoint(x: 0.8300, y: 0.0120), CGPoint(x: 0.8200, y: 0.0070), CGPoint(x: 0.8100, y: 0.0040), CGPoint(x: 0.8000, y: 0.0010), CGPoint(x: 0.7750, y: 0.0010), CGPoint(x: 0.7600, y: 0.0040), CGPoint(x: 0.7500, y: 0.0070), CGPoint(x: 0.7460, y: 0.0140), CGPoint(x: 0.7460, y: 0.0360), CGPoint(x: 0.7500, y: 0.0360), CGPoint(x: 0.7600, y: 0.0370), CGPoint(x: 0.7700, y: 0.0400), CGPoint(x: 0.7800, y: 0.0420), CGPoint(x: 0.7900, y: 0.0450), CGPoint(x: 0.8000, y: 0.0460), CGPoint(x: 0.8100, y: 0.0490), CGPoint(x: 0.8200, y: 0.0520), CGPoint(x: 0.8300, y: 0.0550), CGPoint(x: 0.8400, y: 0.0580), CGPoint(x: 0.8500, y: 0.0610), CGPoint(x: 0.8600, y: 0.0640), CGPoint(x: 0.8700, y: 0.0670), CGPoint(x: 0.8750, y: 0.0700)])),
    ]

    static let switchProAspectRatio: CGFloat = 952.0 / 663.0

    /// Hotspot coordinates measured on the 952×663 Switch Pro art. Switch face letters are
    /// position-mapped: bottom B → `.a`, right A → `.b`, left Y → `.x`, top X → `.y`.
    static let switchProHotspots: [ButtonHotspot] = [
        .init(button: .leftThumb, kind: .circle(x: 0.2228, y: 0.3010, r: 0.0578)),
        .init(button: .rightThumb, kind: .circle(x: 0.6328, y: 0.4989, r: 0.0578)),
        .init(button: .dpadUp, kind: .roundedRect(x: 0.3450, y: 0.4320, w: 0.0483, h: 0.0784, corner: 0.1739)),
        .init(button: .dpadDown, kind: .roundedRect(x: 0.3450, y: 0.5689, w: 0.0483, h: 0.0784, corner: 0.1739)),
        .init(button: .dpadLeft, kind: .roundedRect(x: 0.2971, y: 0.5014, w: 0.0546, h: 0.0694, corner: 0.1739)),
        .init(button: .dpadRight, kind: .roundedRect(x: 0.3918, y: 0.5014, w: 0.0546, h: 0.0694, corner: 0.1739)),
        .init(button: .y, kind: .circle(x: 0.7654, y: 0.2039, r: 0.0362)),
        .init(button: .x, kind: .circle(x: 0.6873, y: 0.3014, r: 0.0360)),
        .init(button: .b, kind: .circle(x: 0.8444, y: 0.3014, r: 0.0360)),
        .init(button: .a, kind: .circle(x: 0.7654, y: 0.4005, r: 0.0360)),
        .init(button: .view, kind: .circle(x: 0.3761, y: 0.1915, r: 0.0215)),
        .init(button: .menu, kind: .circle(x: 0.6239, y: 0.1915, r: 0.0215)),
        .init(button: .home, kind: .circle(x: 0.5713, y: 0.3020, r: 0.0210)),
        .init(button: .share, kind: .roundedRect(x: 0.4282, y: 0.3010, w: 0.0389, h: 0.0543, corner: 0.2222)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.1100, y: 0.1160), CGPoint(x: 0.1200, y: 0.0920), CGPoint(x: 0.1300, y: 0.0720), CGPoint(x: 0.1400, y: 0.0600), CGPoint(x: 0.1500, y: 0.0500), CGPoint(x: 0.1600, y: 0.0410), CGPoint(x: 0.1800, y: 0.0270), CGPoint(x: 0.2000, y: 0.0180), CGPoint(x: 0.2200, y: 0.0120), CGPoint(x: 0.2400, y: 0.0080), CGPoint(x: 0.2600, y: 0.0050), CGPoint(x: 0.2800, y: 0.0010), CGPoint(x: 0.3000, y: 0.0010), CGPoint(x: 0.3150, y: 0.0080), CGPoint(x: 0.3300, y: 0.0180), CGPoint(x: 0.3430, y: 0.0220), CGPoint(x: 0.3500, y: 0.0300), CGPoint(x: 0.3500, y: 0.0600), CGPoint(x: 0.3300, y: 0.0620), CGPoint(x: 0.3000, y: 0.0630), CGPoint(x: 0.2700, y: 0.0670), CGPoint(x: 0.2400, y: 0.0710), CGPoint(x: 0.2100, y: 0.0750), CGPoint(x: 0.1800, y: 0.0800), CGPoint(x: 0.1600, y: 0.0840), CGPoint(x: 0.1400, y: 0.0940), CGPoint(x: 0.1250, y: 0.1080), CGPoint(x: 0.1100, y: 0.1180)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.8900, y: 0.1160), CGPoint(x: 0.8800, y: 0.0920), CGPoint(x: 0.8700, y: 0.0720), CGPoint(x: 0.8600, y: 0.0600), CGPoint(x: 0.8500, y: 0.0500), CGPoint(x: 0.8400, y: 0.0410), CGPoint(x: 0.8200, y: 0.0270), CGPoint(x: 0.8000, y: 0.0180), CGPoint(x: 0.7800, y: 0.0120), CGPoint(x: 0.7600, y: 0.0080), CGPoint(x: 0.7400, y: 0.0050), CGPoint(x: 0.7200, y: 0.0010), CGPoint(x: 0.7000, y: 0.0010), CGPoint(x: 0.6850, y: 0.0080), CGPoint(x: 0.6700, y: 0.0180), CGPoint(x: 0.6570, y: 0.0220), CGPoint(x: 0.6500, y: 0.0300), CGPoint(x: 0.6500, y: 0.0600), CGPoint(x: 0.6700, y: 0.0620), CGPoint(x: 0.7000, y: 0.0630), CGPoint(x: 0.7300, y: 0.0670), CGPoint(x: 0.7600, y: 0.0710), CGPoint(x: 0.7900, y: 0.0750), CGPoint(x: 0.8200, y: 0.0800), CGPoint(x: 0.8400, y: 0.0840), CGPoint(x: 0.8600, y: 0.0940), CGPoint(x: 0.8750, y: 0.1080), CGPoint(x: 0.8900, y: 0.1180)])),
    ]
}

struct ButtonHotspot: Identifiable {
    enum Kind {
        case circle(x: CGFloat, y: CGFloat, r: CGFloat)
        /// w is a fraction of width; h is a fraction of height; corner is the corner radius
        /// as a fraction of min(width, height), clamped to 0...0.5. rotation is degrees clockwise.
        case roundedRect(
            x: CGFloat,
            y: CGFloat,
            w: CGFloat,
            h: CGFloat,
            corner: CGFloat = 0.32,
            rotation: CGFloat = 0
        )
        /// Irregular contour traced on the artwork. Points are normalized to image width/height.
        case polygon(points: [CGPoint])
    }

    let button: ControllerButton
    let kind: Kind

    var id: ControllerButton { button }
}
