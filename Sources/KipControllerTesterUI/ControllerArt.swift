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
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.169126, y: 0.152655), CGPoint(x: 0.181253, y: 0.152033), CGPoint(x: 0.193559, y: 0.152033), CGPoint(x: 0.205841, y: 0.152115), CGPoint(x: 0.216302, y: 0.158458), CGPoint(x: 0.220000, y: 0.173792), CGPoint(x: 0.219460, y: 0.191325), CGPoint(x: 0.218255, y: 0.208459), CGPoint(x: 0.216958, y: 0.225537), CGPoint(x: 0.209594, y: 0.238968), CGPoint(x: 0.202192, y: 0.250368), CGPoint(x: 0.194244, y: 0.262177), CGPoint(x: 0.184037, y: 0.264033), CGPoint(x: 0.175645, y: 0.251602), CGPoint(x: 0.168443, y: 0.241117), CGPoint(x: 0.160798, y: 0.228257), CGPoint(x: 0.158949, y: 0.211511), CGPoint(x: 0.157805, y: 0.194341), CGPoint(x: 0.157000, y: 0.176967), CGPoint(x: 0.159335, y: 0.160516)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.097525, y: 0.319249), CGPoint(x: 0.097112, y: 0.300940), CGPoint(x: 0.097112, y: 0.282363), CGPoint(x: 0.097167, y: 0.263821), CGPoint(x: 0.101368, y: 0.248028), CGPoint(x: 0.111525, y: 0.242445), CGPoint(x: 0.123139, y: 0.243260), CGPoint(x: 0.134488, y: 0.245079), CGPoint(x: 0.145800, y: 0.247037), CGPoint(x: 0.154697, y: 0.258154), CGPoint(x: 0.162248, y: 0.269329), CGPoint(x: 0.170071, y: 0.281328), CGPoint(x: 0.171300, y: 0.296737), CGPoint(x: 0.163065, y: 0.309407), CGPoint(x: 0.156121, y: 0.320281), CGPoint(x: 0.147602, y: 0.331821), CGPoint(x: 0.136510, y: 0.334613), CGPoint(x: 0.125136, y: 0.336340), CGPoint(x: 0.113628, y: 0.337555), CGPoint(x: 0.102731, y: 0.334030)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.279475, y: 0.260751), CGPoint(x: 0.279888, y: 0.279060), CGPoint(x: 0.279888, y: 0.297637), CGPoint(x: 0.279833, y: 0.316179), CGPoint(x: 0.275632, y: 0.331972), CGPoint(x: 0.265475, y: 0.337555), CGPoint(x: 0.253861, y: 0.336740), CGPoint(x: 0.242512, y: 0.334921), CGPoint(x: 0.231200, y: 0.332963), CGPoint(x: 0.222303, y: 0.321846), CGPoint(x: 0.214752, y: 0.310671), CGPoint(x: 0.206929, y: 0.298672), CGPoint(x: 0.205700, y: 0.283263), CGPoint(x: 0.213935, y: 0.270593), CGPoint(x: 0.220879, y: 0.259719), CGPoint(x: 0.229398, y: 0.248179), CGPoint(x: 0.240490, y: 0.245387), CGPoint(x: 0.251864, y: 0.243660), CGPoint(x: 0.263372, y: 0.242445), CGPoint(x: 0.274269, y: 0.245970)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.207874, y: 0.427345), CGPoint(x: 0.195747, y: 0.427967), CGPoint(x: 0.183441, y: 0.427967), CGPoint(x: 0.171159, y: 0.427885), CGPoint(x: 0.160698, y: 0.421542), CGPoint(x: 0.157000, y: 0.406208), CGPoint(x: 0.157540, y: 0.388675), CGPoint(x: 0.158745, y: 0.371541), CGPoint(x: 0.160042, y: 0.354463), CGPoint(x: 0.167406, y: 0.341032), CGPoint(x: 0.174808, y: 0.329632), CGPoint(x: 0.182756, y: 0.317823), CGPoint(x: 0.192963, y: 0.315967), CGPoint(x: 0.201355, y: 0.328398), CGPoint(x: 0.208557, y: 0.338883), CGPoint(x: 0.216202, y: 0.351743), CGPoint(x: 0.218051, y: 0.368489), CGPoint(x: 0.219195, y: 0.385659), CGPoint(x: 0.220000, y: 0.403033), CGPoint(x: 0.217665, y: 0.419484)])),
        .init(button: .leftThumb, kind: .circle(x: 0.3389, y: 0.4961, r: 0.0602)),
        .init(button: .rightThumb, kind: .circle(x: 0.6601, y: 0.4961, r: 0.0600)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.209771, y: 0.021000), CGPoint(x: 0.225428, y: 0.021360), CGPoint(x: 0.240783, y: 0.024315), CGPoint(x: 0.254000, y: 0.034151), CGPoint(x: 0.253786, y: 0.057548), CGPoint(x: 0.238144, y: 0.059257), CGPoint(x: 0.222822, y: 0.062355), CGPoint(x: 0.207715, y: 0.066388), CGPoint(x: 0.192734, y: 0.070971), CGPoint(x: 0.177883, y: 0.076117), CGPoint(x: 0.163121, y: 0.081647), CGPoint(x: 0.148347, y: 0.087129), CGPoint(x: 0.133628, y: 0.092849), CGPoint(x: 0.120000, y: 0.095000), CGPoint(x: 0.125034, y: 0.070862), CGPoint(x: 0.137875, y: 0.056982), CGPoint(x: 0.151092, y: 0.044732), CGPoint(x: 0.164856, y: 0.034862), CGPoint(x: 0.179276, y: 0.027844), CGPoint(x: 0.194317, y: 0.023525)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.790229, y: 0.021000), CGPoint(x: 0.774572, y: 0.021360), CGPoint(x: 0.759217, y: 0.024315), CGPoint(x: 0.746000, y: 0.034151), CGPoint(x: 0.746214, y: 0.057548), CGPoint(x: 0.761856, y: 0.059257), CGPoint(x: 0.777178, y: 0.062355), CGPoint(x: 0.792285, y: 0.066388), CGPoint(x: 0.807266, y: 0.070971), CGPoint(x: 0.822117, y: 0.076117), CGPoint(x: 0.836879, y: 0.081647), CGPoint(x: 0.851653, y: 0.087129), CGPoint(x: 0.866372, y: 0.092849), CGPoint(x: 0.880000, y: 0.095000), CGPoint(x: 0.874966, y: 0.070862), CGPoint(x: 0.862125, y: 0.056982), CGPoint(x: 0.848908, y: 0.044732), CGPoint(x: 0.835144, y: 0.034862), CGPoint(x: 0.820724, y: 0.027844), CGPoint(x: 0.805683, y: 0.023525)])),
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
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.349748, y: 0.027988), CGPoint(x: 0.303545, y: 0.000676), CGPoint(x: 0.266224, y: 0.002869), CGPoint(x: 0.215930, y: 0.013535), CGPoint(x: 0.181602, y: 0.027988), CGPoint(x: 0.150168, y: 0.048323), CGPoint(x: 0.138393, y: 0.060683), CGPoint(x: 0.126119, y: 0.078326), CGPoint(x: 0.114643, y: 0.102448), CGPoint(x: 0.110252, y: 0.115307), CGPoint(x: 0.120231, y: 0.108828), CGPoint(x: 0.159349, y: 0.074638), CGPoint(x: 0.194575, y: 0.057992), CGPoint(x: 0.231497, y: 0.047824), CGPoint(x: 0.249559, y: 0.045632), CGPoint(x: 0.252553, y: 0.043538), CGPoint(x: 0.309433, y: 0.036062), CGPoint(x: 0.349349, y: 0.033371)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.650000, y: 0.027892), CGPoint(x: 0.696300, y: 0.000492), CGPoint(x: 0.733700, y: 0.002692), CGPoint(x: 0.784100, y: 0.013392), CGPoint(x: 0.818500, y: 0.027892), CGPoint(x: 0.850000, y: 0.048292), CGPoint(x: 0.861800, y: 0.060692), CGPoint(x: 0.874100, y: 0.078392), CGPoint(x: 0.885600, y: 0.102592), CGPoint(x: 0.890000, y: 0.115492), CGPoint(x: 0.880000, y: 0.108992), CGPoint(x: 0.840800, y: 0.074692), CGPoint(x: 0.805500, y: 0.057992), CGPoint(x: 0.768500, y: 0.047792), CGPoint(x: 0.750400, y: 0.045592), CGPoint(x: 0.747400, y: 0.043492), CGPoint(x: 0.690400, y: 0.035992), CGPoint(x: 0.650400, y: 0.033292)])),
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
