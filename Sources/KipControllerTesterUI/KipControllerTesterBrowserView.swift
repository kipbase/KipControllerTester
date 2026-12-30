import SwiftUI
import KipControllerTesterCore

/// Standalone mode: list of currently connected controllers + test panel.
public struct KipControllerTesterBrowserView: View {
    @State private var model: ControllerTesterModel
    private let settings = AppSettings.shared

    public init(provider: any ControllerInputProvider) {
        _model = State(initialValue: ControllerTesterModel(provider: provider))
    }

    public var body: some View {
        let _ = settings.language
        ZStack {
            AppBackground()
            VStack(spacing: 18) {
                topBar
                if model.selectedDevice != nil {
                    tabAndStatusRow
                    TesterPanelContent(model: model)
                } else {
                    EmptyStateCard()
                }
            }
            .padding(28)
        }
        .frame(minWidth: 1120, minHeight: 760)
        .onAppear {
            settings.applyAppearance()
            model.start()
            if ProcessInfo.processInfo.environment["KIPCONTROLLERTESTER_OPEN_SETTINGS"] != nil {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    SettingsWindowController.shared.show()
                }
            }
        }
        .onChange(of: settings.appearance) { _, _ in
            settings.applyAppearance()
        }
        .onDisappear { model.stop() }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            HStack(spacing: 9) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(KipTheme.textPrimary)
                Text(L10n.t("手柄测试", "Controller Tester"))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
            }
            Spacer(minLength: 16)
            HighlightColorPicker()
                .padding(.trailing, 22)
            HStack(spacing: 9) {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(KipTheme.controlFill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(KipTheme.cardStroke, lineWidth: 1)
                    )
                    .overlay(
                        Text("K")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(KipTheme.textPrimary)
                    )
                    .frame(width: 24, height: 24)
                Text("KipControllerTester")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary.opacity(0.9))
                Button {
                    SettingsWindowController.shared.show()
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(KipTheme.textSecondary)
                        .frame(width: 26, height: 26)
                        .background(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(KipTheme.controlFill)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .strokeBorder(KipTheme.cardStroke, lineWidth: 1)
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                }
                .buttonStyle(.plain)
                .help(L10n.t("设置", "Settings"))
                .accessibilityLabel(L10n.t("设置", "Settings"))
            }
        }
    }

    // MARK: Connected controllers + status

    private var tabAndStatusRow: some View {
        HStack(alignment: .center, spacing: 16) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(model.devices) { device in
                        ConnectedDeviceCard(
                            device: device,
                            isSelected: device.id == model.selectedDeviceID
                        ) {
                            model.selectedDeviceID = device.id
                        }
                    }
                }
            }
            .fixedSize(horizontal: true, vertical: false)
            Spacer(minLength: 12)
            StatusCapsule(device: model.selectedDevice)
        }
    }
}

/// Row of selectable highlight-color dots in the top bar.
struct HighlightColorPicker: View {
    private let palette = HighlightPalette.shared

    var body: some View {
        HStack(spacing: 6) {
            ForEach(HighlightColor.allCases) { option in
                let isSelected = palette.selection == option
                Button {
                    palette.selection = option
                } label: {
                    Circle()
                        .fill(option.color)
                        .frame(width: 13, height: 13)
                        .overlay(
                            Circle().strokeBorder(Color.black.opacity(0.28), lineWidth: 0.5)
                        )
                        .frame(width: 24, height: 24)
                        .overlay {
                            if isSelected {
                                Circle()
                                    .strokeBorder(Color.white.opacity(0.92), lineWidth: 1.5)
                                    .padding(1)
                                    .shadow(color: option.color.opacity(0.9), radius: 5)
                            }
                        }
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help(option.title)
                .accessibilityLabel(option.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Capsule().fill(KipTheme.cardFill))
        .overlay(Capsule().strokeBorder(KipTheme.cardStroke, lineWidth: 1))
    }
}

/// One card per controller currently connected to this Mac (not a platform category tab).
struct ConnectedDeviceCard: View {
    let device: ControllerDeviceInfo
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 5) {
                deviceThumbnail
                    .frame(height: 30)
                Text(localizedDeviceName(device.name))
                    .font(.system(size: 11.5, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? KipTheme.textPrimary : KipTheme.textSecondary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .padding(.horizontal, 14)
            .frame(minWidth: 136, maxWidth: 190, minHeight: 72, maxHeight: 72)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? KipTheme.raisedFill : KipTheme.subtleFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        isSelected ? KipTheme.raisedStroke : KipTheme.cardStroke.opacity(0.7),
                        lineWidth: 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var deviceThumbnail: some View {
        let art = ControllerArt.Kind.artwork(for: device.model)
        if let image = art.image() {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(height: 30)
                .opacity(isSelected ? 1 : 0.75)
        } else {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 22))
                .foregroundStyle(KipTheme.textTertiary)
        }
    }
}

struct StatusCapsule: View {
    let device: ControllerDeviceInfo?

    var body: some View {
        HStack(spacing: 8) {
            if let device {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 12, weight: .medium))
                Text(L10n.t("已连接", "Connected"))
                    .font(.system(size: 12.5, weight: .medium))
                if device.transport != .unknown {
                    Text("·")
                        .foregroundStyle(KipTheme.textTertiary)
                    Text(device.transport.displayName)
                        .font(.system(size: 12.5))
                }
                if let battery = device.battery, battery.level > 0 {
                    Text("·")
                        .foregroundStyle(KipTheme.textTertiary)
                    Image(systemName: batterySymbol(for: battery))
                        .font(.system(size: 13))
                    Text("\(Int((battery.level * 100).rounded()))%")
                        .font(.system(size: 12.5, weight: .medium))
                        .monospacedDigit()
                }
            }
        }
        .foregroundStyle(KipTheme.textPrimary)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Capsule().fill(KipTheme.cardFill))
        .overlay(Capsule().strokeBorder(KipTheme.cardStroke, lineWidth: 1))
    }

    private func batterySymbol(for battery: ControllerBattery) -> String {
        if battery.state == .charging { return "battery.100percent.bolt" }
        switch battery.level {
        case 0.75...: return "battery.100percent"
        case 0.5..<0.75: return "battery.75percent"
        case 0.25..<0.5: return "battery.50percent"
        case 0.1..<0.25: return "battery.25percent"
        default: return "battery.0percent"
        }
    }
}

struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 42))
                .foregroundStyle(KipTheme.textTertiary)
            Text(L10n.t("未检测到手柄", "No controller detected"))
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(KipTheme.textPrimary)
            Text(L10n.t(
                "请通过蓝牙或 USB 连接 Xbox Series X|S 手柄，连接后会自动出现在这里并开始测试",
                "Connect an Xbox Series X|S controller over Bluetooth or USB. It will appear here automatically and testing will begin."
            ))
                .font(.system(size: 12.5))
                .foregroundStyle(KipTheme.textSecondary)

        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .testerCard()
    }
}
