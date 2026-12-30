import AppKit
import SwiftUI
import KipControllerTesterCore

/// Loads bundled controller artwork and describes button hotspots in normalized image coordinates.
enum ControllerArt {
    @MainActor
    static func xsxImage() -> NSImage? {
        guard let url = Bundle.module.url(forResource: "xsx-controller", withExtension: "png") else {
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
}

struct ButtonHotspot: Identifiable {
    enum Kind {
        case circle(x: CGFloat, y: CGFloat, r: CGFloat)
        /// w is a fraction of width; h is a fraction of height; corner radius follows h.
        case roundedRect(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat)
    }

    let button: ControllerButton
    let kind: Kind

    var id: ControllerButton { button }
}
