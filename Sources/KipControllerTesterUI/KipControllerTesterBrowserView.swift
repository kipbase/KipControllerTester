import SwiftUI
import KipControllerTesterCore

/// Standalone mode: platform tabs + connected controller picker + test panel.
public struct KipControllerTesterBrowserView: View {
    @State private var model: ControllerTesterModel

    public init(provider: any ControllerInputProvider) {
        _model = State(initialValue: ControllerTesterModel(provider: provider))
    }

    public var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 18) {
                topBar
                tabAndStatusRow
                if model.selectedDevice != nil {
                    TesterPanelContent(model: model)
                } else {
                    EmptyStateCard()
                }
            }
            .padding(28)
        }
        .preferredColorScheme(.dark)
        .frame(minWidth: 1120, minHeight: 760)
        .onAppear { model.start() }
        .onDisappear { model.stop() }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            HStack(spacing: 9) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(KipTheme.textPrimary)
                Text("手柄测试")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
            }
            Spacer()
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
            }
        }
    }

    // MARK: Tabs + status

    private var tabAndStatusRow: some View {
        HStack(alignment: .top, spacing: 16) {
            HStack(spacing: 12) {
                PlatformTabCard(brand: .xbox, isSelected: true, isEnabled: true)
                PlatformTabCard(brand: .playStation, isSelected: false, isEnabled: false)
                PlatformTabCard(brand: .switch, isSelected: false, isEnabled: false)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 8) {
                StatusCapsule(device: model.selectedDevice)
                DevicePicker(model: model)
            }
        }
    }
}

struct PlatformTabCard: View {
    let brand: ControllerBrand
    let isSelected: Bool
    let isEnabled: Bool

    var body: some View {
        VStack(spacing: 5) {
            tabIcon
                .frame(height: 30)
            Text(brand.displayName)
                .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(labelColor)
        }
        .padding(.vertical, 9)
        .padding(.horizontal, 12)
        .frame(width: 136, height: 72)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(isSelected ? KipTheme.raisedFill : Color.white.opacity(0.03))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(
                    isSelected ? KipTheme.raisedStroke : KipTheme.cardStroke.opacity(0.7),
                    lineWidth: 1
                )
        )
        .opacity(isEnabled ? 1 : 0.55)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private var tabIcon: some View {
        if brand == .xbox, let image = ControllerArt.xsxImage() {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(height: 30)
                .opacity(isSelected ? 1 : 0.7)
        } else {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 22))
                .foregroundStyle(KipTheme.textTertiary)
        }
    }

    private var labelColor: Color {
        if isSelected { return KipTheme.textPrimary }
        return isEnabled ? KipTheme.textSecondary : KipTheme.textTertiary
    }
}

struct StatusCapsule: View {
    let device: ControllerDeviceInfo?

    var body: some View {
        HStack(spacing: 8) {
            if let device {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 12, weight: .medium))
                Text("已连接")
                    .font(.system(size: 12.5, weight: .medium))
                Text("·")
                    .foregroundStyle(KipTheme.textTertiary)
                Text(device.transport.displayName)
                    .font(.system(size: 12.5))
                if let battery = device.battery, battery.level > 0 {
                    Text("·")
                        .foregroundStyle(KipTheme.textTertiary)
                    Image(systemName: batterySymbol(for: battery))
                        .font(.system(size: 13))
                    Text("\(Int((battery.level * 100).rounded()))%")
                        .font(.system(size: 12.5, weight: .medium))
                        .monospacedDigit()
                }
            } else {
                Text("未连接")
                    .font(.system(size: 12.5, weight: .medium))
            }
        }
        .foregroundStyle(device == nil ? KipTheme.textSecondary : KipTheme.textPrimary)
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

struct DevicePicker: View {
    @Bindable var model: ControllerTesterModel

    var body: some View {
        if model.devices.isEmpty {
            Text("未连接手柄")
                .font(.system(size: 12.5))
                .foregroundStyle(KipTheme.textTertiary)
                .padding(.trailing, 4)
        } else {
            Picker(
                "手柄",
                selection: Binding(
                    get: { model.selectedDeviceID },
                    set: { model.selectedDeviceID = $0 }
                )
            ) {
                ForEach(model.devices) { device in
                    Text(device.name).tag(Optional(device.id))
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .fixedSize()
            .font(.system(size: 12.5))
        }
    }
}

struct EmptyStateCard: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "gamecontroller")
                .font(.system(size: 42))
                .foregroundStyle(KipTheme.textTertiary)
            Text("未检测到手柄")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(KipTheme.textPrimary)
            Text("请通过蓝牙或 USB 连接 Xbox Series X|S 手柄，连接后会自动出现在上方列表")
                .font(.system(size: 12.5))
                .foregroundStyle(KipTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .testerCard()
    }
}
