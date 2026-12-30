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
        .init(button: .home, kind: .circle(x: 0.506, y: 0.120, r: 0.040)),
        .init(button: .view, kind: .circle(x: 0.432, y: 0.271, r: 0.026)),
        .init(button: .menu, kind: .circle(x: 0.574, y: 0.271, r: 0.026)),
        .init(button: .share, kind: .roundedRect(x: 0.501, y: 0.346, w: 0.068, h: 0.058)),
        .init(button: .a, kind: .circle(x: 0.762, y: 0.370, r: 0.034)),
        .init(button: .b, kind: .circle(x: 0.826, y: 0.282, r: 0.034)),
        .init(button: .x, kind: .circle(x: 0.688, y: 0.274, r: 0.034)),
        .init(button: .y, kind: .circle(x: 0.757, y: 0.182, r: 0.034)),
        .init(button: .dpadUp, kind: .circle(x: 0.367, y: 0.431, r: 0.030)),
        .init(button: .dpadDown, kind: .circle(x: 0.367, y: 0.584, r: 0.030)),
        .init(button: .dpadLeft, kind: .circle(x: 0.313, y: 0.507, r: 0.030)),
        .init(button: .dpadRight, kind: .circle(x: 0.420, y: 0.507, r: 0.030)),
        .init(button: .leftThumb, kind: .circle(x: 0.250, y: 0.247, r: 0.052)),
        .init(button: .rightThumb, kind: .circle(x: 0.636, y: 0.486, r: 0.052)),
        .init(button: .leftShoulder, kind: .roundedRect(x: 0.284, y: 0.080, w: 0.175, h: 0.076)),
        .init(button: .rightShoulder, kind: .roundedRect(x: 0.788, y: 0.080, w: 0.175, h: 0.076)),
    ]

    static let dualSenseAspectRatio: CGFloat = 1013.0 / 671.0

    /// Hotspot coordinates measured on the 1013×671 DualSense art (front face buttons only;
    /// L2/R2 and sticks are visible in the trigger/stick cards).
    static let dualSenseHotspots: [ButtonHotspot] = [
        // Touchpad (large surface between the sticks / shoulders)
        .init(button: .touchpad, kind: .roundedRect(x: 0.508, y: 0.190, w: 0.384, h: 0.275)),
        // Create (left) → buttonOptions, Options (right) → buttonMenu on Apple's mapping
        .init(button: .view, kind: .roundedRect(x: 0.266, y: 0.158, w: 0.034, h: 0.105)),
        .init(button: .menu, kind: .roundedRect(x: 0.733, y: 0.156, w: 0.034, h: 0.105)),
        // PS button
        .init(button: .home, kind: .circle(x: 0.500, y: 0.485, r: 0.044)),
        // Face buttons: △ top, □ left, ○ right, ✕ bottom
        .init(button: .y, kind: .circle(x: 0.812, y: 0.182, r: 0.042)),
        .init(button: .x, kind: .circle(x: 0.738, y: 0.283, r: 0.042)),
        .init(button: .b, kind: .circle(x: 0.882, y: 0.283, r: 0.042)),
        .init(button: .a, kind: .circle(x: 0.812, y: 0.390, r: 0.042)),
        // D-pad
        .init(button: .dpadUp, kind: .circle(x: 0.188, y: 0.200, r: 0.036)),
        .init(button: .dpadLeft, kind: .circle(x: 0.123, y: 0.278, r: 0.036)),
        .init(button: .dpadRight, kind: .circle(x: 0.250, y: 0.278, r: 0.036)),
        .init(button: .dpadDown, kind: .circle(x: 0.188, y: 0.355, r: 0.036)),
        // Sticks (L3 / R3)
        .init(button: .leftThumb, kind: .circle(x: 0.334, y: 0.514, r: 0.060)),
        .init(button: .rightThumb, kind: .circle(x: 0.671, y: 0.514, r: 0.060)),
        // L1 / R1 bumpers (visible top edge)
        .init(button: .leftShoulder, kind: .roundedRect(x: 0.192, y: 0.042, w: 0.150, h: 0.070)),
        .init(button: .rightShoulder, kind: .roundedRect(x: 0.806, y: 0.042, w: 0.150, h: 0.070)),
    ]

    static let switchProAspectRatio: CGFloat = 952.0 / 663.0

    /// Hotspot coordinates measured on the 952×663 Switch Pro art. Switch face letters are
    /// position-mapped: bottom B → `.a`, right A → `.b`, left Y → `.x`, top X → `.y`.
    static let switchProHotspots: [ButtonHotspot] = [
        .init(button: .leftThumb, kind: .circle(x: 0.227, y: 0.310, r: 0.070)),
        .init(button: .rightThumb, kind: .circle(x: 0.637, y: 0.520, r: 0.070)),
        .init(button: .dpadUp, kind: .circle(x: 0.345, y: 0.438, r: 0.033)),
        .init(button: .dpadDown, kind: .circle(x: 0.345, y: 0.590, r: 0.033)),
        .init(button: .dpadLeft, kind: .circle(x: 0.295, y: 0.515, r: 0.033)),
        .init(button: .dpadRight, kind: .circle(x: 0.395, y: 0.515, r: 0.033)),
        .init(button: .y, kind: .circle(x: 0.758, y: 0.216, r: 0.036)),
        .init(button: .x, kind: .circle(x: 0.681, y: 0.312, r: 0.036)),
        .init(button: .b, kind: .circle(x: 0.836, y: 0.312, r: 0.036)),
        .init(button: .a, kind: .circle(x: 0.758, y: 0.408, r: 0.036)),
        .init(button: .view, kind: .circle(x: 0.375, y: 0.193, r: 0.027)),
        .init(button: .menu, kind: .circle(x: 0.625, y: 0.193, r: 0.027)),
        .init(button: .home, kind: .circle(x: 0.566, y: 0.305, r: 0.036)),
        .init(button: .share, kind: .roundedRect(x: 0.425, y: 0.310, w: 0.050, h: 0.065)),
        .init(button: .leftShoulder, kind: .roundedRect(x: 0.225, y: 0.042, w: 0.200, h: 0.075)),
        .init(button: .rightShoulder, kind: .roundedRect(x: 0.775, y: 0.042, w: 0.200, h: 0.075)),
    ]
}

struct ButtonHotspot: Identifiable {
    enum Kind {
        case circle(x: CGFloat, y: CGFloat, r: CGFloat)
        /// w is a fraction of width; h is a fraction of height; corner is the corner radius
        /// as a fraction of min(width, height), clamped to 0...0.5.
        case roundedRect(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, corner: CGFloat = 0.32)
    }

    let button: ControllerButton
    let kind: Kind

    var id: ControllerButton { button }
}
