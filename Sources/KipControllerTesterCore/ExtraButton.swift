import Foundation

/// A controller button reported by `GCPhysicalInputProfile` that is not one of the
/// controller's standard, fixed-layout inputs.
///
/// The system supplies only an opaque element name (which may describe a paddle, an
/// extra shoulder button, or a vendor-specific control), so the tester does not guess
/// its physical location or role. `index` is the neutral 1-based display order.
public struct ExtraButton: Identifiable, Hashable, Sendable, Codable {
    /// Raw `GCPhysicalInputProfile.buttons` key, used to match pressed states.
    public var id: String
    /// Neutral 1-based order shown in the UI.
    public var index: Int

    public init(id: String, index: Int) {
        self.id = id
        self.index = index
    }
}
