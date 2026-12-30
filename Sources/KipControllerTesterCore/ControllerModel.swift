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
        case .xboxSeriesX: "Xbox Series X|S 型"
        case .xboxOne: "Xbox One / One S 型"
        case .xboxEliteSeries2: "Xbox Elite 系列 2 型"
        case .xboxEliteSeries1: "Xbox Elite 系列 1 型"
        case .dualSense: "DualSense 型"
        case .dualShock4: "DualShock 4 型"
        case .switchPro: "Switch Pro 型"
        case .generic: "手柄"
        }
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
