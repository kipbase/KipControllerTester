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
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.338, y: 0.476), CGPoint(x: 0.338, y: 0.428), CGPoint(x: 0.346, y: 0.412), CGPoint(x: 0.356, y: 0.404), CGPoint(x: 0.376, y: 0.404), CGPoint(x: 0.386, y: 0.412), CGPoint(x: 0.394, y: 0.428), CGPoint(x: 0.394, y: 0.476)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.338, y: 0.548), CGPoint(x: 0.394, y: 0.548), CGPoint(x: 0.394, y: 0.594), CGPoint(x: 0.386, y: 0.606), CGPoint(x: 0.376, y: 0.612), CGPoint(x: 0.356, y: 0.612), CGPoint(x: 0.346, y: 0.606), CGPoint(x: 0.338, y: 0.594)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.340, y: 0.478), CGPoint(x: 0.340, y: 0.546), CGPoint(x: 0.318, y: 0.546), CGPoint(x: 0.306, y: 0.538), CGPoint(x: 0.298, y: 0.524), CGPoint(x: 0.298, y: 0.500), CGPoint(x: 0.306, y: 0.486), CGPoint(x: 0.318, y: 0.478)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.392, y: 0.478), CGPoint(x: 0.392, y: 0.546), CGPoint(x: 0.414, y: 0.546), CGPoint(x: 0.426, y: 0.538), CGPoint(x: 0.435, y: 0.524), CGPoint(x: 0.435, y: 0.500), CGPoint(x: 0.426, y: 0.486), CGPoint(x: 0.414, y: 0.478)])),
        .init(button: .leftThumb, kind: .circle(x: 0.2427, y: 0.2739, r: 0.0572)),
        .init(button: .rightThumb, kind: .circle(x: 0.6329, y: 0.4905, r: 0.0572)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.148, y: 0.072), CGPoint(x: 0.160, y: 0.045), CGPoint(x: 0.180, y: 0.025), CGPoint(x: 0.205, y: 0.014), CGPoint(x: 0.240, y: 0.006), CGPoint(x: 0.285, y: 0.001), CGPoint(x: 0.310, y: 0.003), CGPoint(x: 0.335, y: 0.016), CGPoint(x: 0.345, y: 0.034), CGPoint(x: 0.330, y: 0.052), CGPoint(x: 0.260, y: 0.064), CGPoint(x: 0.190, y: 0.073)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.852, y: 0.072), CGPoint(x: 0.840, y: 0.045), CGPoint(x: 0.820, y: 0.025), CGPoint(x: 0.795, y: 0.014), CGPoint(x: 0.760, y: 0.006), CGPoint(x: 0.715, y: 0.001), CGPoint(x: 0.690, y: 0.003), CGPoint(x: 0.665, y: 0.016), CGPoint(x: 0.655, y: 0.034), CGPoint(x: 0.670, y: 0.052), CGPoint(x: 0.740, y: 0.064), CGPoint(x: 0.810, y: 0.073)])),
    ]

    static let dualSenseAspectRatio: CGFloat = 1013.0 / 671.0

    /// Hotspot coordinates measured on the 1013×671 DualSense art (front face buttons only;
    /// L2/R2 and sticks are visible in the trigger/stick cards).
    static let dualSenseHotspots: [ButtonHotspot] = [
        .init(button: .touchpad, kind: .polygon(points: [CGPoint(x: 0.298, y: 0.050), CGPoint(x: 0.315, y: 0.032), CGPoint(x: 0.350, y: 0.022), CGPoint(x: 0.420, y: 0.016), CGPoint(x: 0.500, y: 0.014), CGPoint(x: 0.580, y: 0.016), CGPoint(x: 0.650, y: 0.022), CGPoint(x: 0.685, y: 0.032), CGPoint(x: 0.702, y: 0.050), CGPoint(x: 0.700, y: 0.120), CGPoint(x: 0.690, y: 0.180), CGPoint(x: 0.678, y: 0.235), CGPoint(x: 0.665, y: 0.285), CGPoint(x: 0.655, y: 0.315), CGPoint(x: 0.635, y: 0.330), CGPoint(x: 0.590, y: 0.337), CGPoint(x: 0.520, y: 0.339), CGPoint(x: 0.480, y: 0.339), CGPoint(x: 0.410, y: 0.337), CGPoint(x: 0.365, y: 0.330), CGPoint(x: 0.345, y: 0.315), CGPoint(x: 0.335, y: 0.285), CGPoint(x: 0.322, y: 0.235), CGPoint(x: 0.310, y: 0.180), CGPoint(x: 0.300, y: 0.120)])),
        .init(button: .view, kind: .roundedRect(x: 0.2660, y: 0.1580, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .menu, kind: .roundedRect(x: 0.7330, y: 0.1560, w: 0.0340, h: 0.1050, corner: 0.3200)),
        .init(button: .home, kind: .circle(x: 0.5000, y: 0.4850, r: 0.0395)),
        .init(button: .y, kind: .circle(x: 0.8120, y: 0.1775, r: 0.0336)),
        .init(button: .x, kind: .circle(x: 0.7380, y: 0.2875, r: 0.0336)),
        .init(button: .b, kind: .circle(x: 0.8850, y: 0.2875, r: 0.0336)),
        .init(button: .a, kind: .circle(x: 0.8120, y: 0.3975, r: 0.0336)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.158, y: 0.190), CGPoint(x: 0.163, y: 0.170), CGPoint(x: 0.177, y: 0.158), CGPoint(x: 0.200, y: 0.158), CGPoint(x: 0.214, y: 0.170), CGPoint(x: 0.219, y: 0.190), CGPoint(x: 0.218, y: 0.215), CGPoint(x: 0.205, y: 0.240), CGPoint(x: 0.189, y: 0.274), CGPoint(x: 0.173, y: 0.240), CGPoint(x: 0.160, y: 0.215)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.176, y: 0.293), CGPoint(x: 0.158, y: 0.263), CGPoint(x: 0.145, y: 0.245), CGPoint(x: 0.125, y: 0.240), CGPoint(x: 0.108, y: 0.252), CGPoint(x: 0.102, y: 0.272), CGPoint(x: 0.102, y: 0.318), CGPoint(x: 0.108, y: 0.337), CGPoint(x: 0.125, y: 0.348), CGPoint(x: 0.145, y: 0.343), CGPoint(x: 0.158, y: 0.325)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.202, y: 0.293), CGPoint(x: 0.220, y: 0.263), CGPoint(x: 0.233, y: 0.245), CGPoint(x: 0.253, y: 0.240), CGPoint(x: 0.270, y: 0.252), CGPoint(x: 0.276, y: 0.272), CGPoint(x: 0.276, y: 0.318), CGPoint(x: 0.270, y: 0.337), CGPoint(x: 0.253, y: 0.348), CGPoint(x: 0.233, y: 0.343), CGPoint(x: 0.220, y: 0.325)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.189, y: 0.307), CGPoint(x: 0.205, y: 0.340), CGPoint(x: 0.218, y: 0.365), CGPoint(x: 0.219, y: 0.392), CGPoint(x: 0.214, y: 0.412), CGPoint(x: 0.200, y: 0.424), CGPoint(x: 0.177, y: 0.424), CGPoint(x: 0.163, y: 0.412), CGPoint(x: 0.158, y: 0.392), CGPoint(x: 0.160, y: 0.365), CGPoint(x: 0.173, y: 0.340)])),
        .init(button: .leftThumb, kind: .circle(x: 0.3389, y: 0.4961, r: 0.0602)),
        .init(button: .rightThumb, kind: .circle(x: 0.6601, y: 0.4961, r: 0.0600)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.119, y: 0.058), CGPoint(x: 0.126, y: 0.038), CGPoint(x: 0.148, y: 0.020), CGPoint(x: 0.178, y: 0.008), CGPoint(x: 0.205, y: 0.001), CGPoint(x: 0.235, y: 0.001), CGPoint(x: 0.260, y: 0.012), CGPoint(x: 0.272, y: 0.032), CGPoint(x: 0.272, y: 0.058), CGPoint(x: 0.210, y: 0.062), CGPoint(x: 0.150, y: 0.064)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.881, y: 0.058), CGPoint(x: 0.874, y: 0.038), CGPoint(x: 0.852, y: 0.020), CGPoint(x: 0.822, y: 0.008), CGPoint(x: 0.795, y: 0.001), CGPoint(x: 0.765, y: 0.001), CGPoint(x: 0.740, y: 0.012), CGPoint(x: 0.728, y: 0.032), CGPoint(x: 0.728, y: 0.058), CGPoint(x: 0.790, y: 0.062), CGPoint(x: 0.850, y: 0.064)])),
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
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.124, y: 0.085), CGPoint(x: 0.135, y: 0.045), CGPoint(x: 0.155, y: 0.022), CGPoint(x: 0.190, y: 0.008), CGPoint(x: 0.230, y: 0.001), CGPoint(x: 0.300, y: 0.000), CGPoint(x: 0.325, y: 0.006), CGPoint(x: 0.345, y: 0.022), CGPoint(x: 0.350, y: 0.055), CGPoint(x: 0.330, y: 0.068), CGPoint(x: 0.240, y: 0.075), CGPoint(x: 0.160, y: 0.085)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.876, y: 0.085), CGPoint(x: 0.865, y: 0.045), CGPoint(x: 0.845, y: 0.022), CGPoint(x: 0.810, y: 0.008), CGPoint(x: 0.770, y: 0.001), CGPoint(x: 0.700, y: 0.000), CGPoint(x: 0.675, y: 0.006), CGPoint(x: 0.655, y: 0.022), CGPoint(x: 0.650, y: 0.055), CGPoint(x: 0.670, y: 0.068), CGPoint(x: 0.760, y: 0.075), CGPoint(x: 0.840, y: 0.085)])),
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
