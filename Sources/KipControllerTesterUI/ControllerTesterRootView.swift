import SwiftUI

/// Entry view of the standalone app and the KipDeck-embedded window.
/// The real controller test UI will replace this placeholder after the Xbox scope is confirmed.
public struct ControllerTesterRootView: View {
    public init() {}

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [KipTheme.backgroundTop, KipTheme.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 10) {
                Text("手柄测试")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
                Text("KipControllerTester")
                    .font(.system(size: 13))
                    .foregroundStyle(KipTheme.textSecondary)
            }
        }
        .frame(minWidth: 1120, minHeight: 760)
        .preferredColorScheme(.dark)
    }
}
