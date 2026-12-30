import Foundation

/// The controller family a device belongs to. Drives the platform tabs and button labels.
public enum ControllerBrand: String, CaseIterable, Sendable, Codable {
    case xbox
    case playStation
    case `switch`
    case generic

    public var displayName: String {
        switch self {
        case .xbox: "XBOX"
        case .playStation: "PlayStation"
        case .switch: "Switch"
        case .generic: CoreL10n.t("其他", "Other")
        }
    }
}
