import Foundation
import GameController

/// Public helpers that describe a connected `GCController` using the tester's own
/// brand / model / capability inference.
///
/// Host apps that embed the tester into an existing controller stack (KipDeck's
/// `ControllerHub` owns the `GCController` input handlers) use this to build
/// `ControllerDeviceInfo` values without duplicating the classification logic.
public enum GameControllerDeviceInspector {
    /// Device metadata inferred from the runtime GameController profile.
    ///
    /// - Parameters:
    ///   - controller: The controller owned by the host app.
    ///   - id: Provider-scoped identifier. When `nil`, the standalone provider's id scheme is used.
    ///   - includeExtraButtons: Whether to report profile buttons outside the standard layout.
    ///     Host adapters that only forward standard buttons (for example KipDeck's ControllerHub)
    ///     should leave this `false` so the UI does not show tiles that can never light up.
    @MainActor
    public static func deviceInfo(
        for controller: GCController,
        id: String? = nil,
        includeExtraButtons: Bool = false
    ) -> ControllerDeviceInfo {
        var info = GameControllerInputProvider.deviceInfo(
            for: controller,
            includeExtraButtons: includeExtraButtons
        )
        if let id {
            info.id = id
        }
        return info
    }
}
