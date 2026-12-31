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
            case .xboxElite: CGSize(width: 1475, height: 1042)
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

    static let eliteAspectRatio: CGFloat = 1475.0 / 1042.0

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

    /// Hotspot coordinates calibrated on the 1475×1042 Elite artwork. LB/RB use the
    /// traced shoulder contour; align any remaining detail with `KIPCONTROLLERTESTER_CALIBRATE=elite`.
    static let eliteHotspots: [ButtonHotspot] = [
        .init(button: .home, kind: .circle(x: 0.499760, y: 0.142396, r: 0.038305)),
        .init(button: .view, kind: .circle(x: 0.426800, y: 0.282627, r: 0.021695)),
        .init(button: .menu, kind: .circle(x: 0.572960, y: 0.282087, r: 0.021830)),
        .init(button: .share, kind: .roundedRect(x: 0.499960, y: 0.357839, w: 0.046102, h: 0.032630, corner: 0.500000, rotation: 0.000000)),
        .init(button: .a, kind: .circle(x: 0.758202, y: 0.380238, r: 0.033898)),
        .init(button: .b, kind: .circle(x: 0.826000, y: 0.289678, r: 0.034000)),
        .init(button: .x, kind: .circle(x: 0.690080, y: 0.284127, r: 0.034000)),
        .init(button: .y, kind: .circle(x: 0.758040, y: 0.189678, r: 0.034000)),
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.393145, y: 0.406862), CGPoint(x: 0.394527, y: 0.413708), CGPoint(x: 0.394618, y: 0.421746), CGPoint(x: 0.394619, y: 0.429835), CGPoint(x: 0.394619, y: 0.437925), CGPoint(x: 0.394619, y: 0.446015), CGPoint(x: 0.394617, y: 0.454103), CGPoint(x: 0.394486, y: 0.462127), CGPoint(x: 0.393105, y: 0.469256), CGPoint(x: 0.388203, y: 0.473052), CGPoint(x: 0.381449, y: 0.473693), CGPoint(x: 0.374417, y: 0.473703), CGPoint(x: 0.367380, y: 0.473703), CGPoint(x: 0.360343, y: 0.473703), CGPoint(x: 0.353309, y: 0.473694), CGPoint(x: 0.346495, y: 0.473104), CGPoint(x: 0.341449, y: 0.469465), CGPoint(x: 0.340411, y: 0.462195), CGPoint(x: 0.340381, y: 0.454124), CGPoint(x: 0.340381, y: 0.446035), CGPoint(x: 0.340381, y: 0.437945), CGPoint(x: 0.340381, y: 0.429855), CGPoint(x: 0.340382, y: 0.421766), CGPoint(x: 0.340470, y: 0.413728), CGPoint(x: 0.341844, y: 0.406875), CGPoint(x: 0.347311, y: 0.404276), CGPoint(x: 0.353815, y: 0.402824), CGPoint(x: 0.360517, y: 0.401895), CGPoint(x: 0.367491, y: 0.401727), CGPoint(x: 0.374466, y: 0.401895), CGPoint(x: 0.381167, y: 0.402824), CGPoint(x: 0.387673, y: 0.404273)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.341942, y: 0.619340), CGPoint(x: 0.340564, y: 0.612526), CGPoint(x: 0.340474, y: 0.604526), CGPoint(x: 0.340473, y: 0.596474), CGPoint(x: 0.340473, y: 0.588422), CGPoint(x: 0.340473, y: 0.580370), CGPoint(x: 0.340475, y: 0.572320), CGPoint(x: 0.340605, y: 0.564334), CGPoint(x: 0.341982, y: 0.557238), CGPoint(x: 0.346867, y: 0.553458), CGPoint(x: 0.353598, y: 0.552820), CGPoint(x: 0.360606, y: 0.552810), CGPoint(x: 0.367620, y: 0.552810), CGPoint(x: 0.374633, y: 0.552810), CGPoint(x: 0.381643, y: 0.552819), CGPoint(x: 0.388434, y: 0.553407), CGPoint(x: 0.393463, y: 0.557029), CGPoint(x: 0.394497, y: 0.564266), CGPoint(x: 0.394527, y: 0.572299), CGPoint(x: 0.394527, y: 0.580350), CGPoint(x: 0.394527, y: 0.588402), CGPoint(x: 0.394527, y: 0.596454), CGPoint(x: 0.394526, y: 0.604506), CGPoint(x: 0.394439, y: 0.612507), CGPoint(x: 0.393069, y: 0.619328), CGPoint(x: 0.387621, y: 0.621915), CGPoint(x: 0.381139, y: 0.623360), CGPoint(x: 0.374459, y: 0.624284), CGPoint(x: 0.367509, y: 0.624452), CGPoint(x: 0.360558, y: 0.624284), CGPoint(x: 0.353879, y: 0.623360), CGPoint(x: 0.347395, y: 0.621917)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.291520, y: 0.476204), CGPoint(x: 0.296679, y: 0.474222), CGPoint(x: 0.302736, y: 0.474094), CGPoint(x: 0.308831, y: 0.474092), CGPoint(x: 0.314927, y: 0.474092), CGPoint(x: 0.321024, y: 0.474092), CGPoint(x: 0.327118, y: 0.474094), CGPoint(x: 0.333164, y: 0.474281), CGPoint(x: 0.338535, y: 0.476263), CGPoint(x: 0.341396, y: 0.483287), CGPoint(x: 0.341880, y: 0.492967), CGPoint(x: 0.341887, y: 0.503046), CGPoint(x: 0.341887, y: 0.513132), CGPoint(x: 0.341887, y: 0.523218), CGPoint(x: 0.341880, y: 0.533299), CGPoint(x: 0.341436, y: 0.543064), CGPoint(x: 0.338693, y: 0.550296), CGPoint(x: 0.333215, y: 0.551784), CGPoint(x: 0.327134, y: 0.551827), CGPoint(x: 0.321037, y: 0.551827), CGPoint(x: 0.314943, y: 0.551827), CGPoint(x: 0.308846, y: 0.551827), CGPoint(x: 0.302750, y: 0.551825), CGPoint(x: 0.296693, y: 0.551700), CGPoint(x: 0.291529, y: 0.549730), CGPoint(x: 0.289570, y: 0.541896), CGPoint(x: 0.288477, y: 0.532574), CGPoint(x: 0.287777, y: 0.522968), CGPoint(x: 0.287650, y: 0.512972), CGPoint(x: 0.287777, y: 0.502977), CGPoint(x: 0.288477, y: 0.493371), CGPoint(x: 0.289569, y: 0.484047)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.444571, y: 0.548755), CGPoint(x: 0.439542, y: 0.550737), CGPoint(x: 0.433635, y: 0.550866), CGPoint(x: 0.427692, y: 0.550868), CGPoint(x: 0.421750, y: 0.550868), CGPoint(x: 0.415806, y: 0.550868), CGPoint(x: 0.409864, y: 0.550866), CGPoint(x: 0.403970, y: 0.550678), CGPoint(x: 0.398732, y: 0.548697), CGPoint(x: 0.395942, y: 0.541673), CGPoint(x: 0.395471, y: 0.531993), CGPoint(x: 0.395463, y: 0.521914), CGPoint(x: 0.395463, y: 0.511828), CGPoint(x: 0.395463, y: 0.501742), CGPoint(x: 0.395470, y: 0.491661), CGPoint(x: 0.395904, y: 0.481895), CGPoint(x: 0.398577, y: 0.474664), CGPoint(x: 0.403919, y: 0.473176), CGPoint(x: 0.409848, y: 0.473132), CGPoint(x: 0.415792, y: 0.473132), CGPoint(x: 0.421735, y: 0.473132), CGPoint(x: 0.427679, y: 0.473132), CGPoint(x: 0.433621, y: 0.473134), CGPoint(x: 0.439527, y: 0.473260), CGPoint(x: 0.444561, y: 0.475230), CGPoint(x: 0.446471, y: 0.483064), CGPoint(x: 0.447537, y: 0.492386), CGPoint(x: 0.448219, y: 0.501992), CGPoint(x: 0.448344, y: 0.511988), CGPoint(x: 0.448219, y: 0.521983), CGPoint(x: 0.447537, y: 0.531589), CGPoint(x: 0.446473, y: 0.540913)])),
        .init(button: .leftThumb, kind: .circle(x: 0.243398, y: 0.283467, r: 0.057288)),
        .init(button: .rightThumb, kind: .circle(x: 0.632202, y: 0.498158, r: 0.057170)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.304943, y: 0.012225), CGPoint(x: 0.319447, y: 0.016508), CGPoint(x: 0.333223, y: 0.024805), CGPoint(x: 0.346324, y: 0.035376), CGPoint(x: 0.358085, y: 0.047637), CGPoint(x: 0.366066, y: 0.062229), CGPoint(x: 0.367517, y: 0.076707), CGPoint(x: 0.361959, y: 0.084124), CGPoint(x: 0.351306, y: 0.081360), CGPoint(x: 0.338083, y: 0.073386), CGPoint(x: 0.323786, y: 0.066242), CGPoint(x: 0.308763, y: 0.062510), CGPoint(x: 0.293263, y: 0.062450), CGPoint(x: 0.277746, y: 0.065024), CGPoint(x: 0.262488, y: 0.069063), CGPoint(x: 0.247523, y: 0.074101), CGPoint(x: 0.232833, y: 0.080079), CGPoint(x: 0.218436, y: 0.087029), CGPoint(x: 0.204348, y: 0.094907), CGPoint(x: 0.190539, y: 0.103582), CGPoint(x: 0.176953, y: 0.113021), CGPoint(x: 0.163724, y: 0.122781), CGPoint(x: 0.152368, y: 0.129810), CGPoint(x: 0.146382, y: 0.128550), CGPoint(x: 0.147846, y: 0.117219), CGPoint(x: 0.154814, y: 0.100777), CGPoint(x: 0.164545, y: 0.084757), CGPoint(x: 0.176018, y: 0.070960), CGPoint(x: 0.188740, y: 0.059192), CGPoint(x: 0.202178, y: 0.049073), CGPoint(x: 0.216056, y: 0.040324), CGPoint(x: 0.230260, y: 0.032686), CGPoint(x: 0.244753, y: 0.026035), CGPoint(x: 0.259551, y: 0.020424), CGPoint(x: 0.274638, y: 0.015802), CGPoint(x: 0.289878, y: 0.012516)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.695057, y: 0.012225), CGPoint(x: 0.680553, y: 0.016508), CGPoint(x: 0.666777, y: 0.024805), CGPoint(x: 0.653676, y: 0.035376), CGPoint(x: 0.641915, y: 0.047637), CGPoint(x: 0.633934, y: 0.062229), CGPoint(x: 0.632483, y: 0.076707), CGPoint(x: 0.638041, y: 0.084124), CGPoint(x: 0.648694, y: 0.081360), CGPoint(x: 0.661917, y: 0.073386), CGPoint(x: 0.676214, y: 0.066242), CGPoint(x: 0.691237, y: 0.062510), CGPoint(x: 0.706737, y: 0.062450), CGPoint(x: 0.722254, y: 0.065024), CGPoint(x: 0.737512, y: 0.069063), CGPoint(x: 0.752477, y: 0.074101), CGPoint(x: 0.767167, y: 0.080079), CGPoint(x: 0.781564, y: 0.087029), CGPoint(x: 0.795652, y: 0.094907), CGPoint(x: 0.809461, y: 0.103582), CGPoint(x: 0.823047, y: 0.113021), CGPoint(x: 0.836276, y: 0.122781), CGPoint(x: 0.847632, y: 0.129810), CGPoint(x: 0.853618, y: 0.128550), CGPoint(x: 0.852154, y: 0.117219), CGPoint(x: 0.845186, y: 0.100777), CGPoint(x: 0.835455, y: 0.084757), CGPoint(x: 0.823982, y: 0.070960), CGPoint(x: 0.811260, y: 0.059192), CGPoint(x: 0.797822, y: 0.049073), CGPoint(x: 0.783944, y: 0.040324), CGPoint(x: 0.769740, y: 0.032686), CGPoint(x: 0.755247, y: 0.026035), CGPoint(x: 0.740449, y: 0.020424), CGPoint(x: 0.725362, y: 0.015802), CGPoint(x: 0.710122, y: 0.012516)])),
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
