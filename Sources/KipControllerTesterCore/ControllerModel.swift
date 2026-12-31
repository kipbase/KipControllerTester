import Foundation

/// Controller model tier inferred from the runtime GameController profile
/// (`GCXboxGamepad` / `GCDualSenseGamepad` / `GCDualShockGamepad`).
public enum ControllerModel: String, Sendable, Codable {
    /// Xbox Series X|S controller (model 1914): Share button, no paddles.
    case xboxSeriesX
    /// Original Xbox One / One S: no Share, no paddles.
    case xboxOne
    /// Xbox Elite Series 2 / Elite 2 Core: Share + paddles.
    case xboxEliteSeries2
    /// Xbox Elite Series 1: paddles, no Share.
    case xboxEliteSeries1
    /// PlayStation 5 DualSense (haptic triggers, touchpad, motion, lightbar).
    case dualSense
    /// PlayStation 4 DualShock 4 (touchpad, motion, lightbar, no adaptive triggers).
    case dualShock4
    /// Nintendo Switch Pro Controller.
    case switchPro
    case generic

    public var displayName: String {
        switch self {
        case .xboxSeriesX: CoreL10n.t("Xbox Series X|S 型", "Xbox Series X|S")
        case .xboxOne: CoreL10n.t("Xbox One / One S 型", "Xbox One / One S")
        case .xboxEliteSeries2: CoreL10n.t("Xbox Elite 系列 2 型", "Xbox Elite Series 2")
        case .xboxEliteSeries1: CoreL10n.t("Xbox Elite 系列 1 型", "Xbox Elite Series 1")
        case .dualSense: CoreL10n.t("DualSense 型", "DualSense")
        case .dualShock4: CoreL10n.t("DualShock 4 型", "DualShock 4")
        case .switchPro: CoreL10n.t("Switch Pro 型", "Switch Pro")
        case .generic: CoreL10n.t("手柄", "Controller")
        }
    }

    /// Whether this is an Xbox Elite model (Series 1 or Series 2).
    public var isXboxElite: Bool {
        self == .xboxEliteSeries1 || self == .xboxEliteSeries2
    }

    /// Infers the Xbox model tier from `GCXboxGamepad` capability presence.
    public static func xbox(hasPaddles: Bool, hasShare: Bool) -> ControllerModel {
        switch (hasPaddles, hasShare) {
        case (true, true): .xboxEliteSeries2
        case (true, false): .xboxEliteSeries1
        case (false, true): .xboxSeriesX
        case (false, false): .xboxOne
        }
    }
}
