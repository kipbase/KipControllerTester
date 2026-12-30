import Foundation

/// Logical controller buttons shared by all supported brands.
///
/// Face buttons are stored by physical position (`.a` is the bottom face button,
/// `.b` the right, `.x` the left, `.y` the top), matching how Apple GameController
/// maps third-party layouts. Use ``label(for:brand:)`` for the platform-facing name.
public enum ControllerButton: String, CaseIterable, Sendable, Codable {
    case a, b, x, y

    case dpadUp, dpadDown, dpadLeft, dpadRight

    case leftShoulder, rightShoulder
    case leftThumb, rightThumb

    case menu, view, home, share, touchpad

    /// Optional extended buttons (Xbox Elite P1–P4, DualSense Edge paddles / Fn).
    case paddle1, paddle2, paddle3, paddle4
}

extension ControllerButton {
    public var isExtended: Bool {
        switch self {
        case .paddle1, .paddle2, .paddle3, .paddle4, .share:
            true
        default:
            false
        }
    }

    /// Platform-facing button name.
    public func label(for brand: ControllerBrand) -> String {
        switch brand {
        case .xbox:
            switch self {
            case .a: "A"
            case .b: "B"
            case .x: "X"
            case .y: "Y"
            case .leftShoulder: "LB"
            case .rightShoulder: "RB"
            case .leftThumb: "LS"
            case .rightThumb: "RS"
            case .menu: "Menu"
            case .view: "View"
            case .home: "Xbox 键"
            case .share: "Share"
            default: genericLabel
            }
        case .playStation:
            switch self {
            case .a: "✕"
            case .b: "○"
            case .x: "□"
            case .y: "△"
            case .leftShoulder: "L1"
            case .rightShoulder: "R1"
            case .leftThumb: "L3"
            case .rightThumb: "R3"
            case .menu: "Options"
            case .view: "Create"
            case .home: "PS 键"
            default: genericLabel
            }
        case .switch:
            // Position-mapped: bottom is B, right is A, left is Y, top is X.
            switch self {
            case .a: "B"
            case .b: "A"
            case .x: "Y"
            case .y: "X"
            case .leftShoulder: "L"
            case .rightShoulder: "R"
            case .leftThumb: "L3"
            case .rightThumb: "R3"
            case .menu: "+"
            case .view: "−"
            case .home: "Home"
            case .share: "Capture"
            default: genericLabel
            }
        case .generic:
            genericLabel
        }
    }

    private var genericLabel: String {
        switch self {
        case .a: "A"
        case .b: "B"
        case .x: "X"
        case .y: "Y"
        case .dpadUp: "方向键上"
        case .dpadDown: "方向键下"
        case .dpadLeft: "方向键左"
        case .dpadRight: "方向键右"
        case .leftShoulder: "左肩键"
        case .rightShoulder: "右肩键"
        case .leftThumb: "左摇杆按下"
        case .rightThumb: "右摇杆按下"
        case .menu: "菜单"
        case .view: "视图"
        case .home: "主页"
        case .share: "分享"
        case .touchpad: "触控板"
        case .paddle1: "P1"
        case .paddle2: "P2"
        case .paddle3: "P3"
        case .paddle4: "P4"
        }
    }
}

extension ControllerBrand {
    public func triggerLabel(left: Bool) -> String {
        switch self {
        case .xbox:
            left ? "LT" : "RT"
        case .playStation:
            left ? "L2" : "R2"
        case .switch:
            left ? "ZL" : "ZR"
        case .generic:
            left ? "左扳机" : "右扳机"
        }
    }
}
