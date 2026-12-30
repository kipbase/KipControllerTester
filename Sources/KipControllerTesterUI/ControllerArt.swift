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
        .init(button: .dpadUp, kind: .roundedRect(x: 0.3675, y: 0.4450, w: 0.1250, h: 0.0950, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadDown, kind: .roundedRect(x: 0.3675, y: 0.5800, w: 0.1250, h: 0.0950, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadLeft, kind: .roundedRect(x: 0.3220, y: 0.5120, w: 0.0600, h: 0.0950, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadRight, kind: .roundedRect(x: 0.4140, y: 0.5120, w: 0.0600, h: 0.0950, corner: 0.35, rotation: 0.0)),
        .init(button: .leftThumb, kind: .circle(x: 0.2427, y: 0.2739, r: 0.0572)),
        .init(button: .rightThumb, kind: .circle(x: 0.6329, y: 0.4905, r: 0.0572)),
        .init(button: .leftShoulder, kind: .roundedRect(x: 0.2445, y: 0.0570, w: 0.1970, h: 0.1120, corner: 0.35, rotation: -8.0)),
        .init(button: .rightShoulder, kind: .roundedRect(x: 0.7555, y: 0.0570, w: 0.1970, h: 0.1120, corner: 0.35, rotation: 8.0)),
    ]

    static let dualSenseAspectRatio: CGFloat = 1013.0 / 671.0

    /// Hotspot coordinates measured on the 1013×671 DualSense art (front face buttons only;
    /// L2/R2 and sticks are visible in the trigger/stick cards).
    static let dualSenseHotspots: [ButtonHotspot] = [
        .init(button: .touchpad, kind: .roundedRect(x: 0.5000, y: 0.1750, w: 0.4080, h: 0.3260, corner: 0.30, rotation: 0.0)),
        .init(button: .view, kind: .roundedRect(x: 0.2660, y: 0.1580, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .menu, kind: .roundedRect(x: 0.7330, y: 0.1560, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .home, kind: .circle(x: 0.5000, y: 0.4850, r: 0.0395)),
        .init(button: .y, kind: .circle(x: 0.8120, y: 0.1775, r: 0.0336)),
        .init(button: .x, kind: .circle(x: 0.7380, y: 0.2875, r: 0.0336)),
        .init(button: .b, kind: .circle(x: 0.8850, y: 0.2875, r: 0.0336)),
        .init(button: .a, kind: .circle(x: 0.8120, y: 0.3975, r: 0.0336)),
        .init(button: .dpadUp, kind: .roundedRect(x: 0.1880, y: 0.2080, w: 0.0630, h: 0.1120, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadLeft, kind: .roundedRect(x: 0.1380, y: 0.2860, w: 0.0710, h: 0.0810, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadRight, kind: .roundedRect(x: 0.2390, y: 0.2860, w: 0.0710, h: 0.0810, corner: 0.35, rotation: 0.0)),
        .init(button: .dpadDown, kind: .roundedRect(x: 0.1880, y: 0.3720, w: 0.0630, h: 0.0900, corner: 0.35, rotation: 0.0)),
        .init(button: .leftThumb, kind: .circle(x: 0.3389, y: 0.4961, r: 0.0602)),
        .init(button: .rightThumb, kind: .circle(x: 0.6601, y: 0.4961, r: 0.0600)),
        .init(button: .leftShoulder, kind: .roundedRect(x: 0.1870, y: 0.0360, w: 0.1340, h: 0.0700, corner: 0.40, rotation: -14.0)),
        .init(button: .rightShoulder, kind: .roundedRect(x: 0.8130, y: 0.0360, w: 0.1340, h: 0.0700, corner: 0.40, rotation: 14.0)),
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
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.3500, y: 0.0294), CGPoint(x: 0.3037, y: 0.0020), CGPoint(x: 0.2663, y: 0.0042), CGPoint(x: 0.2159, y: 0.0149), CGPoint(x: 0.1815, y: 0.0294), CGPoint(x: 0.1500, y: 0.0498), CGPoint(x: 0.1382, y: 0.0622), CGPoint(x: 0.1259, y: 0.0799), CGPoint(x: 0.1144, y: 0.1041), CGPoint(x: 0.1100, y: 0.1170), CGPoint(x: 0.1200, y: 0.1105), CGPoint(x: 0.1592, y: 0.0762), CGPoint(x: 0.1945, y: 0.0595), CGPoint(x: 0.2315, y: 0.0493), CGPoint(x: 0.2496, y: 0.0471), CGPoint(x: 0.2526, y: 0.0450), CGPoint(x: 0.3096, y: 0.0375), CGPoint(x: 0.3496, y: 0.0348)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.6500, y: 0.0294), CGPoint(x: 0.6963, y: 0.0020), CGPoint(x: 0.7337, y: 0.0042), CGPoint(x: 0.7841, y: 0.0149), CGPoint(x: 0.8185, y: 0.0294), CGPoint(x: 0.8500, y: 0.0498), CGPoint(x: 0.8618, y: 0.0622), CGPoint(x: 0.8741, y: 0.0799), CGPoint(x: 0.8856, y: 0.1041), CGPoint(x: 0.8900, y: 0.1170), CGPoint(x: 0.8800, y: 0.1105), CGPoint(x: 0.8408, y: 0.0762), CGPoint(x: 0.8055, y: 0.0595), CGPoint(x: 0.7685, y: 0.0493), CGPoint(x: 0.7504, y: 0.0471), CGPoint(x: 0.7474, y: 0.0450), CGPoint(x: 0.6904, y: 0.0375), CGPoint(x: 0.6504, y: 0.0348)])),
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
