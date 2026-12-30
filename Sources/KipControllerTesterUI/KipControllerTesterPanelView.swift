import SwiftUI
import KipControllerTesterCore

/// Single-device mode (used when KipDeck opens the tester for one specific controller):
/// no platform tabs and no controller list — only the test panel.
public struct KipControllerTesterPanelView: View {
    @State private var model: ControllerTesterModel
    private let settings = AppSettings.shared

    public init(provider: any ControllerInputProvider, deviceID: String) {
        _model = State(initialValue: ControllerTesterModel(provider: provider, fixedDeviceID: deviceID))
    }

    public var body: some View {
        let _ = settings.language
        ZStack {
            AppBackground()
            if model.selectedDevice != nil {
                TesterPanelContent(model: model)
                    .padding(24)
            } else {
                DisconnectedStateView()
                    .padding(24)
            }
        }
        .frame(minWidth: 960, minHeight: 640)
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }
}

private struct DisconnectedStateView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 42))
                .foregroundStyle(KipTheme.textTertiary)
            Text(L10n.t("手柄已断开", "Controller disconnected"))
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(KipTheme.textPrimary)
            Text(L10n.t("重新连接后会自动恢复测试", "Testing will resume automatically when it reconnects"))
                .font(.system(size: 12.5))
                .foregroundStyle(KipTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .testerCard()
    }
}
