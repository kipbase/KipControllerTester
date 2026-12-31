import AppKit
import SwiftUI
import KipControllerTesterCore

/// Loads bundled controller artwork and describes button hotspots in normalized image coordinates.
public enum ControllerArt {
    public enum Kind {
        case xboxSeriesX
        case xboxElite
        case dualSense
        case switchPro

        @MainActor
        public func image() -> NSImage? {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxImage()
            case .xboxElite: ControllerArt.eliteImage()
            case .dualSense: ControllerArt.dualSenseImage()
            case .switchPro: ControllerArt.switchProImage()
            }
        }

        @MainActor
        public func thumbnailImage() -> NSImage? {
            switch self {
            case .xboxElite: ControllerArt.eliteThumbnailImage()
            default: image()
            }
        }

        public var aspectRatio: CGFloat {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxAspectRatio
            case .xboxElite: ControllerArt.eliteAspectRatio
            case .dualSense: ControllerArt.dualSenseAspectRatio
            case .switchPro: ControllerArt.switchProAspectRatio
            }
        }

        /// Pixel dimensions of the bundled artwork; used for pixel-level calibration nudges.
        var pixelSize: CGSize {
            switch self {
            case .xboxSeriesX: CGSize(width: 962, height: 670)
            case .xboxElite: CGSize(width: 1920, height: 1042)
            case .dualSense: CGSize(width: 1013, height: 671)
            case .switchPro: CGSize(width: 952, height: 663)
            }
        }

        var hotspots: [ButtonHotspot] {
            switch self {
            case .xboxSeriesX: ControllerArt.xsxHotspots
            case .xboxElite: ControllerArt.eliteHotspots
            case .dualSense: ControllerArt.dualSenseHotspots
            case .switchPro: ControllerArt.switchProHotspots
            }
        }

        /// Artwork used for a given device model.
        public static func artwork(for model: ControllerModel) -> Kind {
            switch model {
            case .xboxEliteSeries1, .xboxEliteSeries2: .xboxElite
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
    static func eliteImage() -> NSImage? {
        loadImage(named: "elite-artwork")
    }

    @MainActor
    static func eliteThumbnailImage() -> NSImage? {
        loadImage(named: "elite-controller")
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

    static let eliteAspectRatio: CGFloat = 1920.0 / 1042.0

    /// Hotspot coordinates measured on the 962×670 art (x/y are fractions of width/height,
    /// radii/sizes are fractions of width unless noted).
    static let xsxHotspots: [ButtonHotspot] = [
        .init(button: .home, kind: .circle(x: 0.49976, y: 0.12896, r: 0.03898)),
        .init(button: .view, kind: .circle(x: 0.42680, y: 0.27399, r: 0.02183)),
        .init(button: .menu, kind: .circle(x: 0.57296, y: 0.27249, r: 0.02183)),
        .init(button: .share, kind: .roundedRect(x: 0.49996, y: 0.35496, w: 0.05509, h: 0.04478, corner: 0.5000, rotation: 0.0)),
        .init(button: .a, kind: .circle(x: 0.75888, y: 0.37448, r: 0.03378)),
        .init(button: .b, kind: .circle(x: 0.82600, y: 0.28200, r: 0.03400)),
        .init(button: .x, kind: .circle(x: 0.69008, y: 0.27549, r: 0.03400)),
        .init(button: .y, kind: .circle(x: 0.75804, y: 0.18200, r: 0.03400)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.393058, y: 0.407006), CGPoint(x: 0.394436, y: 0.413820), CGPoint(x: 0.394526, y: 0.421820), CGPoint(x: 0.394527, y: 0.429872), CGPoint(x: 0.394527, y: 0.437924), CGPoint(x: 0.394527, y: 0.445976), CGPoint(x: 0.394525, y: 0.454027), CGPoint(x: 0.394395, y: 0.462013), CGPoint(x: 0.393018, y: 0.469109), CGPoint(x: 0.388133, y: 0.472888), CGPoint(x: 0.381402, y: 0.473526), CGPoint(x: 0.374394, y: 0.473536), CGPoint(x: 0.367380, y: 0.473536), CGPoint(x: 0.360367, y: 0.473536), CGPoint(x: 0.353357, y: 0.473527), CGPoint(x: 0.346566, y: 0.472939), CGPoint(x: 0.341537, y: 0.469317), CGPoint(x: 0.340503, y: 0.462081), CGPoint(x: 0.340473, y: 0.454048), CGPoint(x: 0.340473, y: 0.445996), CGPoint(x: 0.340473, y: 0.437944), CGPoint(x: 0.340473, y: 0.429892), CGPoint(x: 0.340474, y: 0.421840), CGPoint(x: 0.340561, y: 0.413840), CGPoint(x: 0.341931, y: 0.407019), CGPoint(x: 0.347379, y: 0.404432), CGPoint(x: 0.353861, y: 0.402986), CGPoint(x: 0.360541, y: 0.402062), CGPoint(x: 0.367491, y: 0.401894), CGPoint(x: 0.374442, y: 0.402062), CGPoint(x: 0.381121, y: 0.402986), CGPoint(x: 0.387605, y: 0.404429)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.341942, y: 0.615501), CGPoint(x: 0.340564, y: 0.608687), CGPoint(x: 0.340474, y: 0.600687), CGPoint(x: 0.340473, y: 0.592635), CGPoint(x: 0.340473, y: 0.584583), CGPoint(x: 0.340473, y: 0.576531), CGPoint(x: 0.340475, y: 0.568481), CGPoint(x: 0.340605, y: 0.560495), CGPoint(x: 0.341982, y: 0.553399), CGPoint(x: 0.346867, y: 0.549619), CGPoint(x: 0.353598, y: 0.548981), CGPoint(x: 0.360606, y: 0.548971), CGPoint(x: 0.367620, y: 0.548971), CGPoint(x: 0.374633, y: 0.548971), CGPoint(x: 0.381643, y: 0.548980), CGPoint(x: 0.388434, y: 0.549568), CGPoint(x: 0.393463, y: 0.553190), CGPoint(x: 0.394497, y: 0.560427), CGPoint(x: 0.394527, y: 0.568460), CGPoint(x: 0.394527, y: 0.576511), CGPoint(x: 0.394527, y: 0.584563), CGPoint(x: 0.394527, y: 0.592615), CGPoint(x: 0.394526, y: 0.600667), CGPoint(x: 0.394439, y: 0.608668), CGPoint(x: 0.393069, y: 0.615489), CGPoint(x: 0.387621, y: 0.618076), CGPoint(x: 0.381139, y: 0.619521), CGPoint(x: 0.374459, y: 0.620445), CGPoint(x: 0.367509, y: 0.620613), CGPoint(x: 0.360558, y: 0.620445), CGPoint(x: 0.353879, y: 0.619521), CGPoint(x: 0.347395, y: 0.618078)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.296306, y: 0.475303), CGPoint(x: 0.300854, y: 0.473324), CGPoint(x: 0.306194, y: 0.473196), CGPoint(x: 0.311568, y: 0.473194), CGPoint(x: 0.316942, y: 0.473194), CGPoint(x: 0.322317, y: 0.473194), CGPoint(x: 0.327690, y: 0.473196), CGPoint(x: 0.333020, y: 0.473383), CGPoint(x: 0.337756, y: 0.475361), CGPoint(x: 0.340278, y: 0.482374), CGPoint(x: 0.340705, y: 0.492039), CGPoint(x: 0.340711, y: 0.502102), CGPoint(x: 0.340711, y: 0.512172), CGPoint(x: 0.340711, y: 0.522242), CGPoint(x: 0.340705, y: 0.532307), CGPoint(x: 0.340313, y: 0.542057), CGPoint(x: 0.337895, y: 0.549277), CGPoint(x: 0.333065, y: 0.550763), CGPoint(x: 0.327704, y: 0.550806), CGPoint(x: 0.322329, y: 0.550806), CGPoint(x: 0.316956, y: 0.550806), CGPoint(x: 0.311581, y: 0.550806), CGPoint(x: 0.306207, y: 0.550804), CGPoint(x: 0.300867, y: 0.550679), CGPoint(x: 0.296314, y: 0.548712), CGPoint(x: 0.294587, y: 0.540890), CGPoint(x: 0.293623, y: 0.531583), CGPoint(x: 0.293006, y: 0.521992), CGPoint(x: 0.292894, y: 0.512012), CGPoint(x: 0.293006, y: 0.502033), CGPoint(x: 0.293623, y: 0.492442), CGPoint(x: 0.294586, y: 0.483133)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.437655, y: 0.548697), CGPoint(x: 0.433107, y: 0.550676), CGPoint(x: 0.427766, y: 0.550804), CGPoint(x: 0.422392, y: 0.550806), CGPoint(x: 0.417019, y: 0.550806), CGPoint(x: 0.411644, y: 0.550806), CGPoint(x: 0.406271, y: 0.550804), CGPoint(x: 0.400941, y: 0.550617), CGPoint(x: 0.396205, y: 0.548639), CGPoint(x: 0.393682, y: 0.541626), CGPoint(x: 0.393256, y: 0.531961), CGPoint(x: 0.393249, y: 0.521898), CGPoint(x: 0.393249, y: 0.511828), CGPoint(x: 0.393249, y: 0.501758), CGPoint(x: 0.393255, y: 0.491693), CGPoint(x: 0.393648, y: 0.481943), CGPoint(x: 0.396065, y: 0.474723), CGPoint(x: 0.400895, y: 0.473237), CGPoint(x: 0.406257, y: 0.473194), CGPoint(x: 0.411631, y: 0.473194), CGPoint(x: 0.417005, y: 0.473194), CGPoint(x: 0.422380, y: 0.473194), CGPoint(x: 0.427753, y: 0.473196), CGPoint(x: 0.433094, y: 0.473321), CGPoint(x: 0.437646, y: 0.475288), CGPoint(x: 0.439373, y: 0.483110), CGPoint(x: 0.440337, y: 0.492417), CGPoint(x: 0.440954, y: 0.502008), CGPoint(x: 0.441067, y: 0.511988), CGPoint(x: 0.440954, y: 0.521967), CGPoint(x: 0.440337, y: 0.531558), CGPoint(x: 0.439375, y: 0.540867)])),
        .init(button: .leftThumb, kind: .circle(x: 0.24272, y: 0.27387, r: 0.05717)),
        .init(button: .rightThumb, kind: .circle(x: 0.63288, y: 0.49048, r: 0.05717)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.294211, y: -0.001387), CGPoint(x: 0.315596, y: 0.001750), CGPoint(x: 0.330230, y: 0.012538), CGPoint(x: 0.330813, y: 0.024531), CGPoint(x: 0.316433, y: 0.031821), CGPoint(x: 0.294829, y: 0.036532), CGPoint(x: 0.272022, y: 0.041866), CGPoint(x: 0.249508, y: 0.048942), CGPoint(x: 0.227443, y: 0.057991), CGPoint(x: 0.205900, y: 0.069301), CGPoint(x: 0.185063, y: 0.083049), CGPoint(x: 0.166120, y: 0.097062), CGPoint(x: 0.154098, y: 0.103091), CGPoint(x: 0.155184, y: 0.092959), CGPoint(x: 0.167953, y: 0.072148), CGPoint(x: 0.186174, y: 0.050962), CGPoint(x: 0.206189, y: 0.033297), CGPoint(x: 0.227103, y: 0.019235), CGPoint(x: 0.248839, y: 0.008751), CGPoint(x: 0.271351, y: 0.001821)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.705789, y: -0.001387), CGPoint(x: 0.684404, y: 0.001750), CGPoint(x: 0.669770, y: 0.012538), CGPoint(x: 0.669187, y: 0.024531), CGPoint(x: 0.683567, y: 0.031821), CGPoint(x: 0.705171, y: 0.036532), CGPoint(x: 0.727978, y: 0.041866), CGPoint(x: 0.750492, y: 0.048942), CGPoint(x: 0.772557, y: 0.057991), CGPoint(x: 0.794100, y: 0.069301), CGPoint(x: 0.814937, y: 0.083049), CGPoint(x: 0.833880, y: 0.097062), CGPoint(x: 0.845902, y: 0.103091), CGPoint(x: 0.844816, y: 0.092959), CGPoint(x: 0.832047, y: 0.072148), CGPoint(x: 0.813826, y: 0.050962), CGPoint(x: 0.793811, y: 0.033297), CGPoint(x: 0.772897, y: 0.019235), CGPoint(x: 0.751161, y: 0.008751), CGPoint(x: 0.728649, y: 0.001821)])),
    ]

    /// Hotspot coordinates calibrated on the 1920×1042 Elite artwork (controller + side paddles).
    static let eliteHotspots: [ButtonHotspot] = [
        .init(button: .home, kind: .circle(x: 0.499555, y: 0.142396, r: 0.029427)),
        .init(button: .view, kind: .circle(x: 0.443505, y: 0.282627, r: 0.016667)),
        .init(button: .menu, kind: .circle(x: 0.555790, y: 0.282087, r: 0.016770)),
        .init(button: .share, kind: .roundedRect(x: 0.499709, y: 0.357839, w: 0.035417, h: 0.032630, corner: 0.500000, rotation: 0.000000)),
        .init(button: .a, kind: .circle(x: 0.698098, y: 0.380238, r: 0.026042)),
        .init(button: .b, kind: .circle(x: 0.750182, y: 0.289678, r: 0.026120)),
        .init(button: .x, kind: .circle(x: 0.645765, y: 0.284127, r: 0.026120)),
        .init(button: .y, kind: .circle(x: 0.697973, y: 0.189678, r: 0.026120)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.417650, y: 0.406862), CGPoint(x: 0.418712, y: 0.413708), CGPoint(x: 0.418782, y: 0.421746), CGPoint(x: 0.418783, y: 0.429835), CGPoint(x: 0.418783, y: 0.437925), CGPoint(x: 0.418783, y: 0.446015), CGPoint(x: 0.418781, y: 0.454103), CGPoint(x: 0.418681, y: 0.462127), CGPoint(x: 0.417619, y: 0.469256), CGPoint(x: 0.413854, y: 0.473052), CGPoint(x: 0.408665, y: 0.473693), CGPoint(x: 0.403263, y: 0.473703), CGPoint(x: 0.397857, y: 0.473703), CGPoint(x: 0.392451, y: 0.473703), CGPoint(x: 0.387047, y: 0.473694), CGPoint(x: 0.381813, y: 0.473104), CGPoint(x: 0.377936, y: 0.469465), CGPoint(x: 0.377139, y: 0.462195), CGPoint(x: 0.377116, y: 0.454124), CGPoint(x: 0.377116, y: 0.446035), CGPoint(x: 0.377116, y: 0.437945), CGPoint(x: 0.377116, y: 0.429855), CGPoint(x: 0.377117, y: 0.421766), CGPoint(x: 0.377184, y: 0.413728), CGPoint(x: 0.378240, y: 0.406875), CGPoint(x: 0.382439, y: 0.404276), CGPoint(x: 0.387436, y: 0.402824), CGPoint(x: 0.392585, y: 0.401895), CGPoint(x: 0.397942, y: 0.401727), CGPoint(x: 0.403300, y: 0.401895), CGPoint(x: 0.408449, y: 0.402824), CGPoint(x: 0.413447, y: 0.404273)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.378315, y: 0.619340), CGPoint(x: 0.377256, y: 0.612526), CGPoint(x: 0.377187, y: 0.604526), CGPoint(x: 0.377186, y: 0.596474), CGPoint(x: 0.377186, y: 0.588422), CGPoint(x: 0.377186, y: 0.580370), CGPoint(x: 0.377188, y: 0.572320), CGPoint(x: 0.377288, y: 0.564334), CGPoint(x: 0.378346, y: 0.557238), CGPoint(x: 0.382098, y: 0.553458), CGPoint(x: 0.387269, y: 0.552820), CGPoint(x: 0.392653, y: 0.552810), CGPoint(x: 0.398041, y: 0.552810), CGPoint(x: 0.403429, y: 0.552810), CGPoint(x: 0.408814, y: 0.552819), CGPoint(x: 0.414031, y: 0.553407), CGPoint(x: 0.417895, y: 0.557029), CGPoint(x: 0.418689, y: 0.564266), CGPoint(x: 0.418712, y: 0.572299), CGPoint(x: 0.418712, y: 0.580350), CGPoint(x: 0.418712, y: 0.588402), CGPoint(x: 0.418712, y: 0.596454), CGPoint(x: 0.418711, y: 0.604506), CGPoint(x: 0.418645, y: 0.612507), CGPoint(x: 0.417592, y: 0.619328), CGPoint(x: 0.413407, y: 0.621915), CGPoint(x: 0.408427, y: 0.623360), CGPoint(x: 0.403295, y: 0.624284), CGPoint(x: 0.397956, y: 0.624452), CGPoint(x: 0.392616, y: 0.624284), CGPoint(x: 0.387485, y: 0.623360), CGPoint(x: 0.382504, y: 0.621917)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.339579, y: 0.476204), CGPoint(x: 0.343542, y: 0.474222), CGPoint(x: 0.348195, y: 0.474094), CGPoint(x: 0.352878, y: 0.474092), CGPoint(x: 0.357561, y: 0.474092), CGPoint(x: 0.362245, y: 0.474092), CGPoint(x: 0.366927, y: 0.474094), CGPoint(x: 0.371571, y: 0.474281), CGPoint(x: 0.375698, y: 0.476263), CGPoint(x: 0.377895, y: 0.483287), CGPoint(x: 0.378268, y: 0.492967), CGPoint(x: 0.378273, y: 0.503046), CGPoint(x: 0.378273, y: 0.513132), CGPoint(x: 0.378273, y: 0.523218), CGPoint(x: 0.378268, y: 0.533299), CGPoint(x: 0.377926, y: 0.543064), CGPoint(x: 0.375819, y: 0.550296), CGPoint(x: 0.371610, y: 0.551784), CGPoint(x: 0.366939, y: 0.551827), CGPoint(x: 0.362255, y: 0.551827), CGPoint(x: 0.357573, y: 0.551827), CGPoint(x: 0.352890, y: 0.551827), CGPoint(x: 0.348207, y: 0.551825), CGPoint(x: 0.343554, y: 0.551700), CGPoint(x: 0.339586, y: 0.549730), CGPoint(x: 0.338081, y: 0.541896), CGPoint(x: 0.337241, y: 0.532574), CGPoint(x: 0.336704, y: 0.522968), CGPoint(x: 0.336606, y: 0.512972), CGPoint(x: 0.336704, y: 0.502977), CGPoint(x: 0.337241, y: 0.493371), CGPoint(x: 0.338080, y: 0.484047)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.457158, y: 0.548755), CGPoint(x: 0.453294, y: 0.550737), CGPoint(x: 0.448756, y: 0.550866), CGPoint(x: 0.444190, y: 0.550868), CGPoint(x: 0.439626, y: 0.550868), CGPoint(x: 0.435059, y: 0.550868), CGPoint(x: 0.430494, y: 0.550866), CGPoint(x: 0.425966, y: 0.550678), CGPoint(x: 0.421943, y: 0.548697), CGPoint(x: 0.419799, y: 0.541673), CGPoint(x: 0.419437, y: 0.531993), CGPoint(x: 0.419431, y: 0.521914), CGPoint(x: 0.419431, y: 0.511828), CGPoint(x: 0.419431, y: 0.501742), CGPoint(x: 0.419436, y: 0.491661), CGPoint(x: 0.419770, y: 0.481895), CGPoint(x: 0.421824, y: 0.474664), CGPoint(x: 0.425927, y: 0.473176), CGPoint(x: 0.430483, y: 0.473132), CGPoint(x: 0.435048, y: 0.473132), CGPoint(x: 0.439614, y: 0.473132), CGPoint(x: 0.444180, y: 0.473132), CGPoint(x: 0.448745, y: 0.473134), CGPoint(x: 0.453283, y: 0.473260), CGPoint(x: 0.457150, y: 0.475230), CGPoint(x: 0.458617, y: 0.483064), CGPoint(x: 0.459436, y: 0.492386), CGPoint(x: 0.459960, y: 0.501992), CGPoint(x: 0.460056, y: 0.511988), CGPoint(x: 0.459960, y: 0.521983), CGPoint(x: 0.459436, y: 0.531589), CGPoint(x: 0.458619, y: 0.540913)])),
        .init(button: .leftThumb, kind: .circle(x: 0.302610, y: 0.283467, r: 0.044010)),
        .init(button: .rightThumb, kind: .circle(x: 0.601301, y: 0.498158, r: 0.043920)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.353271, y: 0.020154), CGPoint(x: 0.363861, y: 0.023649), CGPoint(x: 0.373919, y: 0.030421), CGPoint(x: 0.383485, y: 0.039049), CGPoint(x: 0.392072, y: 0.049056), CGPoint(x: 0.397899, y: 0.060966), CGPoint(x: 0.398959, y: 0.072782), CGPoint(x: 0.394901, y: 0.078836), CGPoint(x: 0.387122, y: 0.076580), CGPoint(x: 0.377468, y: 0.070072), CGPoint(x: 0.367029, y: 0.064241), CGPoint(x: 0.356060, y: 0.061195), CGPoint(x: 0.344743, y: 0.061146), CGPoint(x: 0.333414, y: 0.063247), CGPoint(x: 0.322273, y: 0.066543), CGPoint(x: 0.311347, y: 0.070655), CGPoint(x: 0.300621, y: 0.075534), CGPoint(x: 0.290109, y: 0.081207), CGPoint(x: 0.279823, y: 0.087636), CGPoint(x: 0.269741, y: 0.094717), CGPoint(x: 0.259821, y: 0.102420), CGPoint(x: 0.250162, y: 0.110386), CGPoint(x: 0.241871, y: 0.116123), CGPoint(x: 0.237500, y: 0.115095), CGPoint(x: 0.238569, y: 0.105847), CGPoint(x: 0.243657, y: 0.092427), CGPoint(x: 0.250762, y: 0.079352), CGPoint(x: 0.259139, y: 0.068091), CGPoint(x: 0.268427, y: 0.058487), CGPoint(x: 0.278239, y: 0.050228), CGPoint(x: 0.288372, y: 0.043087), CGPoint(x: 0.298743, y: 0.036853), CGPoint(x: 0.309324, y: 0.031425), CGPoint(x: 0.320129, y: 0.026846), CGPoint(x: 0.331144, y: 0.023073), CGPoint(x: 0.342272, y: 0.020391)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.645687, y: 0.020154), CGPoint(x: 0.635097, y: 0.023649), CGPoint(x: 0.625039, y: 0.030421), CGPoint(x: 0.615473, y: 0.039049), CGPoint(x: 0.606886, y: 0.049056), CGPoint(x: 0.601059, y: 0.060966), CGPoint(x: 0.600000, y: 0.072782), CGPoint(x: 0.604058, y: 0.078836), CGPoint(x: 0.611836, y: 0.076580), CGPoint(x: 0.621491, y: 0.070072), CGPoint(x: 0.631929, y: 0.064241), CGPoint(x: 0.642898, y: 0.061195), CGPoint(x: 0.654215, y: 0.061146), CGPoint(x: 0.665545, y: 0.063247), CGPoint(x: 0.676685, y: 0.066543), CGPoint(x: 0.687612, y: 0.070655), CGPoint(x: 0.698337, y: 0.075534), CGPoint(x: 0.708849, y: 0.081207), CGPoint(x: 0.719135, y: 0.087636), CGPoint(x: 0.729218, y: 0.094717), CGPoint(x: 0.739137, y: 0.102420), CGPoint(x: 0.748796, y: 0.110386), CGPoint(x: 0.757087, y: 0.116123), CGPoint(x: 0.761458, y: 0.115095), CGPoint(x: 0.760389, y: 0.105847), CGPoint(x: 0.755302, y: 0.092427), CGPoint(x: 0.748197, y: 0.079352), CGPoint(x: 0.739820, y: 0.068091), CGPoint(x: 0.730531, y: 0.058487), CGPoint(x: 0.720719, y: 0.050228), CGPoint(x: 0.710587, y: 0.043087), CGPoint(x: 0.700216, y: 0.036853), CGPoint(x: 0.689634, y: 0.031425), CGPoint(x: 0.678829, y: 0.026846), CGPoint(x: 0.667814, y: 0.023073), CGPoint(x: 0.656687, y: 0.020391)])),
        .init(button: .paddle1, kind: .polygon(points: [CGPoint(x: 0.956625, y: 0.303714), CGPoint(x: 0.962710, y: 0.303570), CGPoint(x: 0.968391, y: 0.307130), CGPoint(x: 0.972565, y: 0.315147), CGPoint(x: 0.974624, y: 0.325645), CGPoint(x: 0.974875, y: 0.336810), CGPoint(x: 0.973254, y: 0.347514), CGPoint(x: 0.969670, y: 0.356462), CGPoint(x: 0.964415, y: 0.361902), CGPoint(x: 0.958414, y: 0.362868), CGPoint(x: 0.952581, y: 0.359844), CGPoint(x: 0.946911, y: 0.355793), CGPoint(x: 0.940979, y: 0.353764), CGPoint(x: 0.934952, y: 0.353781), CGPoint(x: 0.928859, y: 0.353781), CGPoint(x: 0.922766, y: 0.353781), CGPoint(x: 0.916673, y: 0.353781), CGPoint(x: 0.910580, y: 0.353781), CGPoint(x: 0.904486, y: 0.353781), CGPoint(x: 0.898427, y: 0.353321), CGPoint(x: 0.892367, y: 0.352860), CGPoint(x: 0.887005, y: 0.348493), CGPoint(x: 0.881158, y: 0.347793), CGPoint(x: 0.875065, y: 0.347793), CGPoint(x: 0.874125, y: 0.337701), CGPoint(x: 0.873875, y: 0.326536), CGPoint(x: 0.873883, y: 0.315309), CGPoint(x: 0.879258, y: 0.312783), CGPoint(x: 0.885351, y: 0.312757), CGPoint(x: 0.889891, y: 0.305718), CGPoint(x: 0.895919, y: 0.304952), CGPoint(x: 0.901979, y: 0.305396), CGPoint(x: 0.908072, y: 0.305413), CGPoint(x: 0.914132, y: 0.305873), CGPoint(x: 0.920225, y: 0.305873), CGPoint(x: 0.926318, y: 0.305873), CGPoint(x: 0.932378, y: 0.305413), CGPoint(x: 0.938471, y: 0.305413), CGPoint(x: 0.944531, y: 0.304952), CGPoint(x: 0.950590, y: 0.304491)])),
        .init(button: .paddle2, kind: .polygon(points: [CGPoint(x: 0.883125, y: 0.388167), CGPoint(x: 0.890938, y: 0.388023), CGPoint(x: 0.898726, y: 0.388484), CGPoint(x: 0.906547, y: 0.388484), CGPoint(x: 0.914369, y: 0.388484), CGPoint(x: 0.922190, y: 0.388484), CGPoint(x: 0.929978, y: 0.388023), CGPoint(x: 0.937733, y: 0.388944), CGPoint(x: 0.945316, y: 0.391984), CGPoint(x: 0.952162, y: 0.398814), CGPoint(x: 0.957711, y: 0.408890), CGPoint(x: 0.962402, y: 0.420373), CGPoint(x: 0.966854, y: 0.432188), CGPoint(x: 0.971407, y: 0.443880), CGPoint(x: 0.975863, y: 0.455706), CGPoint(x: 0.979487, y: 0.468386), CGPoint(x: 0.980875, y: 0.482435), CGPoint(x: 0.979977, y: 0.496622), CGPoint(x: 0.976975, y: 0.509827), CGPoint(x: 0.971532, y: 0.519888), CGPoint(x: 0.964218, y: 0.524376), CGPoint(x: 0.956806, y: 0.520460), CGPoint(x: 0.951201, y: 0.510551), CGPoint(x: 0.947401, y: 0.497983), CGPoint(x: 0.943907, y: 0.485109), CGPoint(x: 0.940517, y: 0.472155), CGPoint(x: 0.937166, y: 0.459163), CGPoint(x: 0.933110, y: 0.446958), CGPoint(x: 0.926286, y: 0.440556), CGPoint(x: 0.918673, y: 0.437779), CGPoint(x: 0.910985, y: 0.435944), CGPoint(x: 0.903197, y: 0.435470), CGPoint(x: 0.895376, y: 0.435470), CGPoint(x: 0.887555, y: 0.435470), CGPoint(x: 0.879993, y: 0.433301), CGPoint(x: 0.873206, y: 0.428560), CGPoint(x: 0.867875, y: 0.423245), CGPoint(x: 0.867875, y: 0.408834), CGPoint(x: 0.868598, y: 0.394847), CGPoint(x: 0.876377, y: 0.394472)])),
        .init(button: .paddle3, kind: .polygon(points: [CGPoint(x: 0.036667, y: 0.303714), CGPoint(x: 0.042751, y: 0.303638), CGPoint(x: 0.048783, y: 0.304476), CGPoint(x: 0.054845, y: 0.304952), CGPoint(x: 0.060908, y: 0.305380), CGPoint(x: 0.067003, y: 0.305413), CGPoint(x: 0.073066, y: 0.305873), CGPoint(x: 0.079161, y: 0.305873), CGPoint(x: 0.085257, y: 0.305873), CGPoint(x: 0.091319, y: 0.305413), CGPoint(x: 0.097415, y: 0.305413), CGPoint(x: 0.103477, y: 0.304952), CGPoint(x: 0.109568, y: 0.305050), CGPoint(x: 0.114235, y: 0.311805), CGPoint(x: 0.120175, y: 0.312783), CGPoint(x: 0.126098, y: 0.313872), CGPoint(x: 0.126167, y: 0.325087), CGPoint(x: 0.126167, y: 0.336319), CGPoint(x: 0.125873, y: 0.347463), CGPoint(x: 0.119948, y: 0.347793), CGPoint(x: 0.113902, y: 0.347524), CGPoint(x: 0.108734, y: 0.352860), CGPoint(x: 0.102672, y: 0.353321), CGPoint(x: 0.096610, y: 0.353781), CGPoint(x: 0.090514, y: 0.353781), CGPoint(x: 0.084418, y: 0.353781), CGPoint(x: 0.078323, y: 0.353781), CGPoint(x: 0.072227, y: 0.353781), CGPoint(x: 0.066131, y: 0.353781), CGPoint(x: 0.060069, y: 0.353332), CGPoint(x: 0.054111, y: 0.355218), CGPoint(x: 0.048466, y: 0.359379), CGPoint(x: 0.042646, y: 0.362536), CGPoint(x: 0.036643, y: 0.362206), CGPoint(x: 0.031183, y: 0.357494), CGPoint(x: 0.027335, y: 0.348933), CGPoint(x: 0.025463, y: 0.338347), CGPoint(x: 0.025469, y: 0.327255), CGPoint(x: 0.027305, y: 0.316650), CGPoint(x: 0.031136, y: 0.308068)])),
        .init(button: .paddle4, kind: .polygon(points: [CGPoint(x: 0.065417, y: 0.388167), CGPoint(x: 0.073232, y: 0.388023), CGPoint(x: 0.081021, y: 0.388484), CGPoint(x: 0.088844, y: 0.388484), CGPoint(x: 0.096667, y: 0.388484), CGPoint(x: 0.104490, y: 0.388484), CGPoint(x: 0.112280, y: 0.388023), CGPoint(x: 0.119783, y: 0.390543), CGPoint(x: 0.126747, y: 0.394472), CGPoint(x: 0.131667, y: 0.400639), CGPoint(x: 0.131917, y: 0.414992), CGPoint(x: 0.130975, y: 0.428376), CGPoint(x: 0.123164, y: 0.428560), CGPoint(x: 0.116632, y: 0.435470), CGPoint(x: 0.108809, y: 0.435470), CGPoint(x: 0.100985, y: 0.435470), CGPoint(x: 0.093162, y: 0.435470), CGPoint(x: 0.085439, y: 0.436850), CGPoint(x: 0.077755, y: 0.438798), CGPoint(x: 0.070205, y: 0.442234), CGPoint(x: 0.064613, y: 0.451972), CGPoint(x: 0.061131, y: 0.464852), CGPoint(x: 0.057739, y: 0.477816), CGPoint(x: 0.054346, y: 0.490779), CGPoint(x: 0.050839, y: 0.503645), CGPoint(x: 0.046330, y: 0.515323), CGPoint(x: 0.039843, y: 0.523037), CGPoint(x: 0.032195, y: 0.523324), CGPoint(x: 0.025478, y: 0.516198), CGPoint(x: 0.021157, y: 0.504301), CGPoint(x: 0.019167, y: 0.490475), CGPoint(x: 0.019220, y: 0.476193), CGPoint(x: 0.021622, y: 0.462584), CGPoint(x: 0.025883, y: 0.450542), CGPoint(x: 0.030334, y: 0.438706), CGPoint(x: 0.034834, y: 0.426959), CGPoint(x: 0.039340, y: 0.415197), CGPoint(x: 0.044371, y: 0.404231), CGPoint(x: 0.050477, y: 0.395317), CGPoint(x: 0.057749, y: 0.390259)])),
    ]

    static let dualSenseAspectRatio: CGFloat = 1013.0 / 671.0

    /// Hotspot coordinates measured on the 1013×671 DualSense art (front face buttons only;
    /// L2/R2 and sticks are visible in the trigger/stick cards).
    static let dualSenseHotspots: [ButtonHotspot] = [
        .init(button: .touchpad, kind: .polygon(points: [CGPoint(x: 0.500000, y: 0.011811), CGPoint(x: 0.535144, y: 0.011811), CGPoint(x: 0.570237, y: 0.013081), CGPoint(x: 0.605303, y: 0.015055), CGPoint(x: 0.640300, y: 0.018381), CGPoint(x: 0.675077, y: 0.024788), CGPoint(x: 0.703850, y: 0.047241), CGPoint(x: 0.699329, y: 0.098961), CGPoint(x: 0.692929, y: 0.150402), CGPoint(x: 0.686416, y: 0.201799), CGPoint(x: 0.680076, y: 0.253271), CGPoint(x: 0.667498, y: 0.302000), CGPoint(x: 0.640160, y: 0.332735), CGPoint(x: 0.605351, y: 0.337541), CGPoint(x: 0.570233, y: 0.338189), CGPoint(x: 0.535088, y: 0.338189), CGPoint(x: 0.500000, y: 0.338129), CGPoint(x: 0.464912, y: 0.338189), CGPoint(x: 0.429767, y: 0.338189), CGPoint(x: 0.394649, y: 0.337541), CGPoint(x: 0.359840, y: 0.332735), CGPoint(x: 0.332502, y: 0.302000), CGPoint(x: 0.319924, y: 0.253271), CGPoint(x: 0.313584, y: 0.201799), CGPoint(x: 0.307071, y: 0.150402), CGPoint(x: 0.300671, y: 0.098961), CGPoint(x: 0.296150, y: 0.047241), CGPoint(x: 0.324923, y: 0.024788), CGPoint(x: 0.359700, y: 0.018381), CGPoint(x: 0.394697, y: 0.015055), CGPoint(x: 0.429763, y: 0.013081), CGPoint(x: 0.464856, y: 0.011811)])),
        .init(button: .view, kind: .roundedRect(x: 0.26600, y: 0.12372, w: 0.02567, h: 0.07004, corner: 0.5000, rotation: -13.0)),
        .init(button: .menu, kind: .roundedRect(x: 0.73399, y: 0.12321, w: 0.02567, h: 0.07004, corner: 0.5000, rotation: 13.0)),
        .init(button: .home, kind: .circle(x: 0.50000, y: 0.48500, r: 0.03949)),
        .init(button: .y, kind: .circle(x: 0.81200, y: 0.17753, r: 0.03356)),
        .init(button: .x, kind: .circle(x: 0.73800, y: 0.28747, r: 0.03356)),
        .init(button: .b, kind: .circle(x: 0.88496, y: 0.28747, r: 0.03356)),
        .init(button: .a, kind: .circle(x: 0.81200, y: 0.39745, r: 0.03356)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.169071, y: 0.160219), CGPoint(x: 0.181232, y: 0.159598), CGPoint(x: 0.193573, y: 0.159598), CGPoint(x: 0.205890, y: 0.159680), CGPoint(x: 0.216381, y: 0.166010), CGPoint(x: 0.220089, y: 0.181313), CGPoint(x: 0.219548, y: 0.198810), CGPoint(x: 0.218339, y: 0.215910), CGPoint(x: 0.217039, y: 0.232953), CGPoint(x: 0.209654, y: 0.246357), CGPoint(x: 0.202231, y: 0.257734), CGPoint(x: 0.194260, y: 0.269519), CGPoint(x: 0.184024, y: 0.271371), CGPoint(x: 0.175609, y: 0.258965), CGPoint(x: 0.168386, y: 0.248502), CGPoint(x: 0.160719, y: 0.235668), CGPoint(x: 0.158865, y: 0.218956), CGPoint(x: 0.157718, y: 0.201820), CGPoint(x: 0.156911, y: 0.184481), CGPoint(x: 0.159252, y: 0.168064)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.104435, y: 0.319249), CGPoint(x: 0.104022, y: 0.300940), CGPoint(x: 0.104022, y: 0.282363), CGPoint(x: 0.104077, y: 0.263821), CGPoint(x: 0.108278, y: 0.248028), CGPoint(x: 0.118435, y: 0.242445), CGPoint(x: 0.130049, y: 0.243260), CGPoint(x: 0.141398, y: 0.245079), CGPoint(x: 0.152710, y: 0.247037), CGPoint(x: 0.161607, y: 0.258154), CGPoint(x: 0.169158, y: 0.269329), CGPoint(x: 0.176981, y: 0.281328), CGPoint(x: 0.178210, y: 0.296737), CGPoint(x: 0.169975, y: 0.309407), CGPoint(x: 0.163031, y: 0.320281), CGPoint(x: 0.154512, y: 0.331821), CGPoint(x: 0.143420, y: 0.334613), CGPoint(x: 0.132046, y: 0.336340), CGPoint(x: 0.120538, y: 0.337555), CGPoint(x: 0.109641, y: 0.334030)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.272490, y: 0.260668), CGPoint(x: 0.272903, y: 0.279029), CGPoint(x: 0.272903, y: 0.297659), CGPoint(x: 0.272848, y: 0.316253), CGPoint(x: 0.268655, y: 0.332091), CGPoint(x: 0.258519, y: 0.337690), CGPoint(x: 0.246928, y: 0.336873), CGPoint(x: 0.235602, y: 0.335049), CGPoint(x: 0.224313, y: 0.333085), CGPoint(x: 0.215434, y: 0.321936), CGPoint(x: 0.207899, y: 0.310730), CGPoint(x: 0.200092, y: 0.298697), CGPoint(x: 0.198865, y: 0.283244), CGPoint(x: 0.207083, y: 0.270538), CGPoint(x: 0.214013, y: 0.259633), CGPoint(x: 0.222515, y: 0.248060), CGPoint(x: 0.233585, y: 0.245260), CGPoint(x: 0.244935, y: 0.243528), CGPoint(x: 0.256420, y: 0.242310), CGPoint(x: 0.267295, y: 0.245845)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.207929, y: 0.413820), CGPoint(x: 0.195768, y: 0.414441), CGPoint(x: 0.183427, y: 0.414441), CGPoint(x: 0.171110, y: 0.414359), CGPoint(x: 0.160619, y: 0.408029), CGPoint(x: 0.156911, y: 0.392726), CGPoint(x: 0.157452, y: 0.375228), CGPoint(x: 0.158661, y: 0.358129), CGPoint(x: 0.159961, y: 0.341086), CGPoint(x: 0.167346, y: 0.327682), CGPoint(x: 0.174769, y: 0.316305), CGPoint(x: 0.182740, y: 0.304520), CGPoint(x: 0.192976, y: 0.302667), CGPoint(x: 0.201391, y: 0.315073), CGPoint(x: 0.208614, y: 0.325537), CGPoint(x: 0.216281, y: 0.338371), CGPoint(x: 0.218135, y: 0.355083), CGPoint(x: 0.219282, y: 0.372218), CGPoint(x: 0.220089, y: 0.389557), CGPoint(x: 0.217748, y: 0.405975)])),
        .init(button: .leftThumb, kind: .circle(x: 0.33894, y: 0.49612, r: 0.06022)),
        .init(button: .rightThumb, kind: .circle(x: 0.66014, y: 0.49612, r: 0.06000)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.209814, y: 0.000000), CGPoint(x: 0.225501, y: 0.000363), CGPoint(x: 0.240885, y: 0.003338), CGPoint(x: 0.254127, y: 0.013243), CGPoint(x: 0.253913, y: 0.036803), CGPoint(x: 0.238241, y: 0.038524), CGPoint(x: 0.222890, y: 0.041643), CGPoint(x: 0.207754, y: 0.045704), CGPoint(x: 0.192745, y: 0.050319), CGPoint(x: 0.177866, y: 0.055501), CGPoint(x: 0.163076, y: 0.061070), CGPoint(x: 0.148274, y: 0.066590), CGPoint(x: 0.133527, y: 0.072350), CGPoint(x: 0.119873, y: 0.074516), CGPoint(x: 0.124916, y: 0.050209), CGPoint(x: 0.137782, y: 0.036233), CGPoint(x: 0.151024, y: 0.023897), CGPoint(x: 0.164814, y: 0.013959), CGPoint(x: 0.179261, y: 0.006892), CGPoint(x: 0.194331, y: 0.002543)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.790229, y: 0.000000), CGPoint(x: 0.774572, y: 0.000360), CGPoint(x: 0.759217, y: 0.003315), CGPoint(x: 0.746000, y: 0.013151), CGPoint(x: 0.746214, y: 0.036548), CGPoint(x: 0.761856, y: 0.038257), CGPoint(x: 0.777178, y: 0.041355), CGPoint(x: 0.792285, y: 0.045388), CGPoint(x: 0.807266, y: 0.049971), CGPoint(x: 0.822117, y: 0.055117), CGPoint(x: 0.836879, y: 0.060647), CGPoint(x: 0.851653, y: 0.066129), CGPoint(x: 0.866372, y: 0.071849), CGPoint(x: 0.880000, y: 0.074000), CGPoint(x: 0.874966, y: 0.049862), CGPoint(x: 0.862125, y: 0.035982), CGPoint(x: 0.848908, y: 0.023732), CGPoint(x: 0.835144, y: 0.013862), CGPoint(x: 0.820724, y: 0.006844), CGPoint(x: 0.805683, y: 0.002525)])),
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
