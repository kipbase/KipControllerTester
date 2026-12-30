import SwiftUI
import KipControllerTesterCore

// MARK: - Adaptive triggers (DualSense)

struct AdaptiveTriggerCard: View {
    enum Mode: String, CaseIterable, Identifiable {
        case off, feedback, weapon, vibration, slope

        var id: String { rawValue }

        var title: String {
            switch self {
            case .off: L10n.t("关闭", "Off")
            case .feedback: L10n.t("恒压", "Feedback")
            case .weapon: L10n.t("武器", "Weapon")
            case .vibration: L10n.t("震动", "Vibration")
            case .slope: L10n.t("斜坡", "Slope")
            }
        }

        var hint: String {
            switch self {
            case .off: L10n.t("选择 L2 或 R2 与效果后，拉动该扳机感受阻力", "Pick L2 or R2 and an effect, then pull that trigger to feel resistance.")
            case .feedback: L10n.t("越过起始位置后持续提供恒定阻力", "Provides constant resistance after the start position.")
            case .weapon: L10n.t("在起始到结束位置之间提供阻力，越过结束位置后突然释放", "Resists between start and end positions, then releases suddenly past the end.")
            case .vibration: L10n.t("越过起始位置后扳机持续震动", "Vibrates continuously after the start position.")
            case .slope: L10n.t("从起始位置开始阻力逐渐增强", "Resistance increases gradually from the start position.")
            }
        }
    }

    @Bindable var model: ControllerTesterModel
    let brand: ControllerBrand

    @State private var side: AdaptiveTriggerSide = .left
    @State private var mode: Mode = .off
    @State private var startPosition: Double = 0.35
    @State private var strength: Double = 0.70

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(
                title: L10n.t("自适应扳机", "Adaptive Triggers"),
                helpText: L10n.t("通过 GCDualSenseAdaptiveTrigger 给 L2 / R2 设置阻力效果，切换手柄或退出应用时会关闭。", "Applies resistance to L2 / R2 with GCDualSenseAdaptiveTrigger. Turned off when switching controllers or quitting.")
            )

            Picker(L10n.t("扳机", "Trigger"), selection: $side) {
                Text(brand.triggerLabel(left: true)).tag(AdaptiveTriggerSide.left)
                Text(brand.triggerLabel(left: false)).tag(AdaptiveTriggerSide.right)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                    GridItem(.flexible(), spacing: 8),
                ],
                spacing: 8
            ) {
                ForEach(Mode.allCases) { item in
                    Button {
                        select(item)
                    } label: {
                        Text(item.title)
                            .font(.system(size: 12.5, weight: item == mode ? .semibold : .medium))
                            .foregroundStyle(item == mode ? KipTheme.textPrimary : KipTheme.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 7)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(item == mode ? KipTheme.raisedFill : KipTheme.controlFill)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        item == mode ? KipTheme.raisedStroke : KipTheme.cardStroke,
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            VStack(spacing: 8) {
                TriggerParameterSlider(title: L10n.t("起始位置", "Start"), value: $startPosition) { applyCurrent() }
                TriggerParameterSlider(title: L10n.t("强度", "Strength"), value: $strength) { applyCurrent() }
            }

            Text(mode.hint)
                .font(.system(size: 10.5))
                .foregroundStyle(KipTheme.textTertiary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
        .onChange(of: side) { oldSide, _ in
            if oldSide != side {
                model.setAdaptiveTrigger(side: oldSide, effect: .off)
                applyCurrent()
            }
        }
    }

    private func select(_ newMode: Mode) {
        mode = newMode
        applyCurrent()
    }

    private func applyCurrent() {
        model.setAdaptiveTrigger(side: side, effect: currentEffect)
    }

    private var currentEffect: AdaptiveTriggerEffect {
        let start = Float(startPosition)
        let power = Float(strength)
        switch mode {
        case .off:
            return .off
        case .feedback:
            return .feedback(startPosition: start, resistiveStrength: power)
        case .weapon:
            return .weapon(
                startPosition: start,
                endPosition: min(0.98, start + 0.30),
                resistiveStrength: power
            )
        case .vibration:
            return .vibration(startPosition: start, amplitude: power, frequency: 0.6)
        case .slope:
            return .slopeFeedback(
                startPosition: start,
                endPosition: 0.98,
                startStrength: power * 0.25,
                endStrength: power
            )
        }
    }
}

private struct TriggerParameterSlider: View {
    let title: String
    @Binding var value: Double
    let onChange: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(KipTheme.textSecondary)
                .frame(width: 52, alignment: .leading)
            Slider(value: $value, in: 0...0.9)
                .controlSize(.small)
                .tint(KipTheme.accent)
                .onChange(of: value) { _, _ in onChange() }
            Text("\(Int((value * 100).rounded()))%")
                .font(.system(size: 11.5, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(KipTheme.textPrimary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}

// MARK: - Touchpad

struct TouchpadCard: View {
    let snapshot: ControllerSnapshot
    let brand: ControllerBrand
    let showsMuteNote: Bool

    private var isPressed: Bool {
        snapshot.buttons.contains(.touchpad)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                CardHeader(
                    title: ControllerButton.touchpad.label(for: brand),
                    helpText: L10n.t("显示触摸板两指位置（归一化 -1.00 ~ +1.00）与按下状态。", "Shows both touch positions (normalized -1.00 to +1.00) and press state.")
                )
                Spacer()
                Text(isPressed ? L10n.t("按下", "Pressed") : L10n.t("未按下", "Released"))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isPressed ? KipTheme.accent : KipTheme.textTertiary)
            }

            TouchpadPreview(
                primary: snapshot.touchPrimary,
                secondary: snapshot.touchSecondary,
                isPressed: isPressed
            )
            .frame(height: 118)
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                TouchCoordinateRow(title: L10n.t("手指 1", "Finger 1"), value: snapshot.touchPrimary, tint: KipTheme.accent)
                TouchCoordinateRow(title: L10n.t("手指 2", "Finger 2"), value: snapshot.touchSecondary, tint: KipTheme.textSecondary)
            }

            if showsMuteNote {
                Text(L10n.t("Mute 静音键与麦克风指示灯未被 macOS GameController 暴露，暂无法检测；PS 键可能被系统占用。", "The Mute button and microphone LED are not exposed by macOS GameController; the PS button may be reserved by the system."))
                    .font(.system(size: 10.5))
                    .foregroundStyle(KipTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}

private struct TouchpadPreview: View {
    let primary: SIMD2<Float>?
    let secondary: SIMD2<Float>?
    let isPressed: Bool

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(KipTheme.controlFill)
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(
                        isPressed ? KipTheme.accent.opacity(0.9) : KipTheme.cardStroke,
                        lineWidth: isPressed ? 1.5 : 1
                    )
                if let secondary {
                    touchDot(color: KipTheme.textSecondary.opacity(0.8), diameter: 10)
                        .position(point(for: secondary, in: size))
                }
                if let primary {
                    touchDot(color: KipTheme.accent, diameter: 12)
                        .position(point(for: primary, in: size))
                }
            }
        }
    }

    private func touchDot(color: Color, diameter: CGFloat) -> some View {
        Circle()
            .fill(color)
            .frame(width: diameter, height: diameter)
    }

    private func point(for value: SIMD2<Float>, in size: CGSize) -> CGPoint {
        let x = CGFloat(min(max(value.x, -1), 1))
        let y = CGFloat(min(max(value.y, -1), 1))
        return CGPoint(
            x: size.width * (x + 1) / 2,
            y: size.height * (1 - y) / 2
        )
    }
}

private struct TouchCoordinateRow: View {
    let title: String
    let value: SIMD2<Float>?
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(tint)
                .frame(width: 7, height: 7)
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(KipTheme.textSecondary)
            Spacer()
            if let value {
                Text(String(format: "X %+.2f   Y %+.2f", value.x, value.y))
                    .font(.system(size: 11.5))
                    .monospacedDigit()
                    .foregroundStyle(KipTheme.textPrimary)
            } else {
                Text(L10n.t("未触碰", "Not Touched"))
                    .font(.system(size: 11.5))
                    .foregroundStyle(KipTheme.textTertiary)
            }
        }
    }
}

// MARK: - Motion (gyroscope + accelerometer)

struct MotionCard: View {
    let snapshot: ControllerSnapshot

    private static let radiansToDegrees = 180.0 / Double.pi

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(
                title: L10n.t("体感", "Motion"),
                helpText: L10n.t("陀螺仪显示三轴角速度（°/s），加速度计显示三轴加速度（g）。", "Gyroscope shows three-axis angular velocity (°/s); accelerometer shows three-axis acceleration (g).")
            )
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("陀螺仪 °/s", "Gyroscope °/s"))
                        .font(.system(size: 11))
                        .foregroundStyle(KipTheme.textSecondary)
                    MotionAxisBar(axis: "X", value: snapshot.gyro.x * 57.29578, range: 400, fractionDigits: 0)
                    MotionAxisBar(axis: "Y", value: snapshot.gyro.y * 57.29578, range: 400, fractionDigits: 0)
                    MotionAxisBar(axis: "Z", value: snapshot.gyro.z * 57.29578, range: 400, fractionDigits: 0)
                }
                .frame(maxWidth: .infinity)

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("加速度 g", "Accelerometer g"))
                        .font(.system(size: 11))
                        .foregroundStyle(KipTheme.textSecondary)
                    MotionAxisBar(axis: "X", value: snapshot.accel.x, range: 2, fractionDigits: 2)
                    MotionAxisBar(axis: "Y", value: snapshot.accel.y, range: 2, fractionDigits: 2)
                    MotionAxisBar(axis: "Z", value: snapshot.accel.z, range: 2, fractionDigits: 2)
                }
                .frame(maxWidth: .infinity)
            }
            Text(L10n.t("旋转或倾斜手柄查看读数变化", "Rotate or tilt the controller to see the readings change"))
                .font(.system(size: 10.5))
                .foregroundStyle(KipTheme.textTertiary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}

private struct MotionAxisBar: View {
    let axis: String
    let value: Float
    let range: Float
    let fractionDigits: Int

    private var fraction: CGFloat {
        CGFloat(min(abs(value) / max(range, 0.001), 1))
    }

    private var valueText: String {
        String(format: "%+.\(fractionDigits)f", value)
    }

    var body: some View {
        HStack(spacing: 6) {
            Text(axis)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundStyle(KipTheme.textSecondary)
                .frame(width: 10, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(KipTheme.controlFill)
                    Capsule()
                        .fill(KipTheme.accent.opacity(value >= 0 ? 0.85 : 0.45))
                        .frame(width: max(4, geo.size.width * fraction))
                }
            }
            .frame(height: 6)
            Text(valueText)
                .font(.system(size: 10.5))
                .monospacedDigit()
                .foregroundStyle(KipTheme.textPrimary)
                .frame(width: 38, alignment: .trailing)
        }
    }
}

// MARK: - Lightbar

struct LightbarCard: View {
    @Bindable var model: ControllerTesterModel

    @State private var selected: LightbarColor?

    private static let swatches: [(zh: String, en: String, color: LightbarColor)] = [
        ("白", "White", LightbarColor(red: 1.0, green: 1.0, blue: 1.0)),
        ("蓝", "Blue", LightbarColor(red: 0.15, green: 0.42, blue: 1.0)),
        ("青", "Cyan", LightbarColor(red: 0.10, green: 0.85, blue: 0.90)),
        ("绿", "Green", LightbarColor(red: 0.18, green: 0.85, blue: 0.35)),
        ("黄", "Yellow", LightbarColor(red: 1.0, green: 0.82, blue: 0.20)),
        ("红", "Red", LightbarColor(red: 1.0, green: 0.20, blue: 0.22)),
        ("紫", "Purple", LightbarColor(red: 0.62, green: 0.30, blue: 1.0)),
        ("熄灭", "Off", LightbarColor(red: 0, green: 0, blue: 0)),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(
                title: L10n.t("灯条颜色", "Lightbar Color"),
                helpText: L10n.t("通过 GCDeviceLight 设置灯条颜色；退出测试或断开手柄时恢复连接时的颜色。", "Sets the lightbar color through GCDeviceLight. Restored when testing ends or the controller disconnects.")
            )

            HStack(spacing: 8) {
                ForEach(Self.swatches, id: \.zh) { item in
                    Button {
                        selected = item.color
                        model.setLightbarColor(item.color)
                    } label: {
                        Circle()
                            .fill(Color(
                                red: Double(item.color.red),
                                green: Double(item.color.green),
                                blue: Double(item.color.blue)
                            ))
                            .frame(width: 20, height: 20)
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        selected == item.color ? KipTheme.accent : KipTheme.swatchStroke,
                                        lineWidth: selected == item.color ? 2 : 1
                                    )
                            )
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .help(L10n.t(item.zh, item.en))
                }
                Spacer(minLength: 4)
                Button(L10n.t("默认", "Default")) {
                    selected = nil
                    model.setLightbarColor(nil)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(KipTheme.textSecondary)
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(KipTheme.controlFill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .strokeBorder(KipTheme.cardStroke, lineWidth: 1)
                )
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}
