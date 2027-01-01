import Foundation

/// Logical controller buttons shared by all supported brands.
///
/// Face buttons are stored by physical position (`.a` is the bottom face button,
/// `.b` the right, `.x` the left, `.y` the top). Xbox and PlayStation profiles map
/// that way in Apple GameController; macOS maps Switch Pro face buttons by the
/// printed letter, so `GameControllerInputProvider` swaps A/B and X/Y for `.switch`.
/// Use ``label(for:brand:)`` for the platform-facing name.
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
            case .home: CoreL10n.t("Xbox 键", "Xbox Button")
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
            case .home: CoreL10n.t("PS 键", "PS Button")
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
            case .share: CoreL10n.t("截图", "Capture")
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
        case .dpadUp: CoreL10n.t("方向键上", "D-pad Up")
        case .dpadDown: CoreL10n.t("方向键下", "D-pad Down")
        case .dpadLeft: CoreL10n.t("方向键左", "D-pad Left")
        case .dpadRight: CoreL10n.t("方向键右", "D-pad Right")
        case .leftShoulder: CoreL10n.t("左肩键", "Left Shoulder")
        case .rightShoulder: CoreL10n.t("右肩键", "Right Shoulder")
        case .leftThumb: CoreL10n.t("左摇杆按下", "Left Stick Press")
        case .rightThumb: CoreL10n.t("右摇杆按下", "Right Stick Press")
        case .menu: CoreL10n.t("菜单", "Menu")
        case .view: CoreL10n.t("视图", "View")
        case .home: CoreL10n.t("主页", "Home")
        case .share: CoreL10n.t("分享", "Share")
        case .touchpad: CoreL10n.t("触控板", "Touchpad")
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
            left ? CoreL10n.t("左扳机", "Left Trigger") : CoreL10n.t("右扳机", "Right Trigger")
        }
    }
}
