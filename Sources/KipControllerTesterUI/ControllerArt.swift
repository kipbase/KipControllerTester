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
        .init(button: .dpadUp, kind: .polygon(points: [CGPoint(x: 0.398784, y: 0.409743), CGPoint(x: 0.400471, y: 0.417937), CGPoint(x: 0.400581, y: 0.427557), CGPoint(x: 0.400582, y: 0.437239), CGPoint(x: 0.400582, y: 0.446922), CGPoint(x: 0.400582, y: 0.456604), CGPoint(x: 0.400580, y: 0.466285), CGPoint(x: 0.400421, y: 0.475888), CGPoint(x: 0.398735, y: 0.484421), CGPoint(x: 0.392756, y: 0.488966), CGPoint(x: 0.384517, y: 0.489733), CGPoint(x: 0.375938, y: 0.489745), CGPoint(x: 0.367353, y: 0.489745), CGPoint(x: 0.358769, y: 0.489745), CGPoint(x: 0.350188, y: 0.489734), CGPoint(x: 0.341876, y: 0.489027), CGPoint(x: 0.335721, y: 0.484672), CGPoint(x: 0.334455, y: 0.475970), CGPoint(x: 0.334418, y: 0.466310), CGPoint(x: 0.334418, y: 0.456628), CGPoint(x: 0.334418, y: 0.446946), CGPoint(x: 0.334418, y: 0.437263), CGPoint(x: 0.334419, y: 0.427581), CGPoint(x: 0.334526, y: 0.417960), CGPoint(x: 0.336203, y: 0.409758), CGPoint(x: 0.342871, y: 0.406647), CGPoint(x: 0.350805, y: 0.404909), CGPoint(x: 0.358982, y: 0.403798), CGPoint(x: 0.367489, y: 0.403596), CGPoint(x: 0.375997, y: 0.403798), CGPoint(x: 0.384173, y: 0.404909), CGPoint(x: 0.392109, y: 0.406644)])),
        .init(button: .dpadDown, kind: .polygon(points: [CGPoint(x: 0.336216, y: 0.614257), CGPoint(x: 0.334529, y: 0.606063), CGPoint(x: 0.334419, y: 0.596443), CGPoint(x: 0.334418, y: 0.586761), CGPoint(x: 0.334418, y: 0.577078), CGPoint(x: 0.334418, y: 0.567396), CGPoint(x: 0.334420, y: 0.557715), CGPoint(x: 0.334579, y: 0.548112), CGPoint(x: 0.336265, y: 0.539579), CGPoint(x: 0.342244, y: 0.535034), CGPoint(x: 0.350483, y: 0.534267), CGPoint(x: 0.359062, y: 0.534255), CGPoint(x: 0.367647, y: 0.534255), CGPoint(x: 0.376231, y: 0.534255), CGPoint(x: 0.384812, y: 0.534266), CGPoint(x: 0.393124, y: 0.534973), CGPoint(x: 0.399279, y: 0.539328), CGPoint(x: 0.400545, y: 0.548030), CGPoint(x: 0.400582, y: 0.557690), CGPoint(x: 0.400582, y: 0.567372), CGPoint(x: 0.400582, y: 0.577054), CGPoint(x: 0.400582, y: 0.586737), CGPoint(x: 0.400581, y: 0.596419), CGPoint(x: 0.400474, y: 0.606040), CGPoint(x: 0.398797, y: 0.614242), CGPoint(x: 0.392129, y: 0.617353), CGPoint(x: 0.384195, y: 0.619091), CGPoint(x: 0.376018, y: 0.620202), CGPoint(x: 0.367511, y: 0.620404), CGPoint(x: 0.359003, y: 0.620202), CGPoint(x: 0.350827, y: 0.619091), CGPoint(x: 0.342891, y: 0.617356)])),
        .init(button: .dpadLeft, kind: .polygon(points: [CGPoint(x: 0.296281, y: 0.467082), CGPoint(x: 0.301988, y: 0.464659), CGPoint(x: 0.308689, y: 0.464502), CGPoint(x: 0.315432, y: 0.464500), CGPoint(x: 0.322175, y: 0.464500), CGPoint(x: 0.328919, y: 0.464500), CGPoint(x: 0.335661, y: 0.464503), CGPoint(x: 0.342349, y: 0.464731), CGPoint(x: 0.348292, y: 0.467153), CGPoint(x: 0.351457, y: 0.475737), CGPoint(x: 0.351992, y: 0.487567), CGPoint(x: 0.352000, y: 0.499885), CGPoint(x: 0.352000, y: 0.512211), CGPoint(x: 0.352000, y: 0.524536), CGPoint(x: 0.351993, y: 0.536856), CGPoint(x: 0.351500, y: 0.548791), CGPoint(x: 0.348467, y: 0.557629), CGPoint(x: 0.342406, y: 0.559447), CGPoint(x: 0.335679, y: 0.559500), CGPoint(x: 0.328935, y: 0.559500), CGPoint(x: 0.322192, y: 0.559500), CGPoint(x: 0.315448, y: 0.559500), CGPoint(x: 0.308705, y: 0.559498), CGPoint(x: 0.302004, y: 0.559345), CGPoint(x: 0.296292, y: 0.556937), CGPoint(x: 0.294125, y: 0.547363), CGPoint(x: 0.292915, y: 0.535970), CGPoint(x: 0.292141, y: 0.524231), CGPoint(x: 0.292000, y: 0.512015), CGPoint(x: 0.292141, y: 0.499800), CGPoint(x: 0.292915, y: 0.488060), CGPoint(x: 0.294123, y: 0.476666)])),
        .init(button: .dpadRight, kind: .polygon(points: [CGPoint(x: 0.438719, y: 0.556918), CGPoint(x: 0.433012, y: 0.559341), CGPoint(x: 0.426311, y: 0.559498), CGPoint(x: 0.419568, y: 0.559500), CGPoint(x: 0.412825, y: 0.559500), CGPoint(x: 0.406081, y: 0.559500), CGPoint(x: 0.399339, y: 0.559497), CGPoint(x: 0.392651, y: 0.559269), CGPoint(x: 0.386708, y: 0.556847), CGPoint(x: 0.383543, y: 0.548263), CGPoint(x: 0.383008, y: 0.536433), CGPoint(x: 0.383000, y: 0.524115), CGPoint(x: 0.383000, y: 0.511789), CGPoint(x: 0.383000, y: 0.499464), CGPoint(x: 0.383007, y: 0.487144), CGPoint(x: 0.383500, y: 0.475209), CGPoint(x: 0.386533, y: 0.466371), CGPoint(x: 0.392594, y: 0.464553), CGPoint(x: 0.399321, y: 0.464500), CGPoint(x: 0.406065, y: 0.464500), CGPoint(x: 0.412808, y: 0.464500), CGPoint(x: 0.419552, y: 0.464500), CGPoint(x: 0.426295, y: 0.464502), CGPoint(x: 0.432996, y: 0.464655), CGPoint(x: 0.438708, y: 0.467063), CGPoint(x: 0.440875, y: 0.476637), CGPoint(x: 0.442085, y: 0.488030), CGPoint(x: 0.442859, y: 0.499769), CGPoint(x: 0.443000, y: 0.511985), CGPoint(x: 0.442859, y: 0.524200), CGPoint(x: 0.442085, y: 0.535940), CGPoint(x: 0.440877, y: 0.547334)])),
        .init(button: .leftThumb, kind: .circle(x: 0.2427, y: 0.2739, r: 0.0572)),
        .init(button: .rightThumb, kind: .circle(x: 0.6329, y: 0.4905, r: 0.0572)),
        .init(button: .leftShoulder, kind: .polygon(points: [CGPoint(x: 0.290483, y: 0.012343), CGPoint(x: 0.310328, y: 0.014655), CGPoint(x: 0.323908, y: 0.022608), CGPoint(x: 0.324449, y: 0.031449), CGPoint(x: 0.311105, y: 0.036823), CGPoint(x: 0.291057, y: 0.040296), CGPoint(x: 0.269892, y: 0.044228), CGPoint(x: 0.249000, y: 0.049444), CGPoint(x: 0.228524, y: 0.056115), CGPoint(x: 0.208533, y: 0.064452), CGPoint(x: 0.189197, y: 0.074587), CGPoint(x: 0.171618, y: 0.084917), CGPoint(x: 0.160462, y: 0.089361), CGPoint(x: 0.161470, y: 0.081892), CGPoint(x: 0.173319, y: 0.066551), CGPoint(x: 0.190228, y: 0.050933), CGPoint(x: 0.208801, y: 0.037911), CGPoint(x: 0.228209, y: 0.027545), CGPoint(x: 0.248379, y: 0.019816), CGPoint(x: 0.269270, y: 0.014708)])),
        .init(button: .rightShoulder, kind: .polygon(points: [CGPoint(x: 0.709517, y: 0.012343), CGPoint(x: 0.689672, y: 0.014655), CGPoint(x: 0.676092, y: 0.022608), CGPoint(x: 0.675551, y: 0.031449), CGPoint(x: 0.688895, y: 0.036823), CGPoint(x: 0.708943, y: 0.040296), CGPoint(x: 0.730108, y: 0.044228), CGPoint(x: 0.751000, y: 0.049444), CGPoint(x: 0.771476, y: 0.056115), CGPoint(x: 0.791467, y: 0.064452), CGPoint(x: 0.810803, y: 0.074587), CGPoint(x: 0.828382, y: 0.084917), CGPoint(x: 0.839538, y: 0.089361), CGPoint(x: 0.838530, y: 0.081892), CGPoint(x: 0.826681, y: 0.066551), CGPoint(x: 0.809772, y: 0.050933), CGPoint(x: 0.791199, y: 0.037911), CGPoint(x: 0.771791, y: 0.027545), CGPoint(x: 0.751621, y: 0.019816), CGPoint(x: 0.730730, y: 0.014708)])),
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
