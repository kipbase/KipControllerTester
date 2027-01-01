import SwiftUI
import KipControllerTesterCore

// MARK: - Card chrome

extension View {
    func testerCard(cornerRadius: CGFloat = KipTheme.cardCornerRadius) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(KipTheme.cardFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(KipTheme.cardStroke, lineWidth: 1)
            )
    }
}

struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [KipTheme.backgroundTop, KipTheme.backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct CardHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(KipTheme.textPrimary)
    }
}

// MARK: - Test panel content

struct TesterPanelContent: View {
    @Bindable var model: ControllerTesterModel

    var body: some View {
        let device = model.selectedDevice
        let brand = device?.brand ?? .xbox
        let capabilities = device?.capabilities ?? ControllerCapabilities()

        HStack(alignment: .top, spacing: 18) {
            VStack(spacing: 16) {
                ArtworkCard(device: device, snapshot: model.snapshot)
                FooterStatsView(
                    pollingRate: model.pollingRate,
                    pressedCount: model.testedButtons.count + model.testedExtraButtons.count,
                    totalButtons: capabilities.buttons.count + capabilities.extraButtons.count,
                    battery: device?.battery
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Extra capability cards (adaptive triggers, touchpad, motion, lightbar) make
            // the right column taller than the window on shorter displays, so it scrolls.
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    if model.showsHomeButtonGuidance {
                        HomeButtonGuidanceCard {
                            _ = model.openHomeButtonOverrideSettings()
                        }
                    }
                    SticksCard(snapshot: model.snapshot, brand: brand)
                    TriggersCard(snapshot: model.snapshot, brand: brand)
                    if !capabilities.extraButtons.isEmpty {
                        ExtraButtonsCard(
                            buttons: capabilities.extraButtons,
                            pressed: model.snapshot.extraButtons
                        )
                    }
                    if capabilities.hasAdaptiveTriggers {
                        AdaptiveTriggerCard(model: model, brand: brand)
                    }
                    if capabilities.hasTouchpad {
                        TouchpadCard(snapshot: model.snapshot, brand: brand, showsMuteNote: brand == .playStation)
                    }
                    if capabilities.hasMotion {
                        MotionCard(snapshot: model.snapshot)
                    }
                    RumbleCard(
                        locations: capabilities.rumbleLocations,
                        hasDevice: device != nil,
                        onTrigger: { model.triggerRumble($0) }
                    )
                    if capabilities.hasLightbar {
                        LightbarCard(model: model)
                    }
                }
                .padding(.bottom, 2)
            }
            .frame(width: 330)
        }
    }
}

// MARK: - Home button override guidance

/// Shown while the app is not yet in System Settings → Game Controllers →
/// "Home Button Overrides", so macOS still consumes Home presses (Games / Game Overlay).
struct HomeButtonGuidanceCard: View {
    let onOpenSettings: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "house.fill")
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundStyle(KipTheme.accent)
                CardHeader(title: L10n.t("让 Home 键在测试中可用", "Make the Home button testable"))
            }

            Text(L10n.t(
                "macOS 默认把 Home 键留给系统，按下会打开“游戏”或游戏叠层。请前往“系统设置 → 游戏控制器 → 主屏幕按钮覆盖”，点“+”添加 KipControllerTester，即可在这里直接测试 Home 键。",
                "macOS reserves the Home button for the system, so pressing it opens Games or the Game Overlay. Go to System Settings → Game Controllers → Home Button Overrides, click “+” and add KipControllerTester to test the Home button here."
            ))
            .font(.system(size: 11.5))
            .foregroundStyle(KipTheme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)

            Button(action: onOpenSettings) {
                Label(L10n.t("打开系统设置…", "Open System Settings…"), systemImage: "gearshape")
                    .font(.system(size: 12.5, weight: .medium))
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
            .controlSize(.regular)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}

// MARK: - Artwork

struct ArtworkCard: View {
    let device: ControllerDeviceInfo?
    let snapshot: ControllerSnapshot

    var body: some View {
        VStack(spacing: 0) {
            if let device {
                Text(localizedDeviceName(device.name))
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
                    .padding(.top, 10)
                Text(subtitle(for: device))
                    .font(.system(size: 13))
                    .foregroundStyle(KipTheme.textSecondary)
                    .padding(.top, 6)
                if device.model == .generic {
                    Text(L10n.t("未识别的型号，按通用手柄布局测试，仅显示 macOS 暴露的能力", "Unrecognized model. Testing with the generic layout and only the capabilities macOS exposes."))
                        .font(.system(size: 11))
                        .foregroundStyle(KipTheme.textTertiary)
                        .padding(.top, 5)
                }

                Spacer(minLength: 10)

                let isElite = device.model.isXboxElite
                ControllerArtView(
                    pressedButtons: snapshot.buttons,
                    art: ControllerArt.Kind.artwork(for: device.model),
                    highlight: HighlightPalette.shared.color
                )
                    .frame(maxWidth: isElite ? 680 : 540, maxHeight: 430)
                    .padding(.horizontal, isElite ? 8 : 24)

                Spacer(minLength: 14)
            } else {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "gamecontroller")
                        .font(.system(size: 42, weight: .regular))
                        .foregroundStyle(KipTheme.textTertiary)
                    Text(L10n.t("未检测到手柄", "No controller detected"))
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(KipTheme.textPrimary)
                    Text(L10n.t("请通过蓝牙或 USB 连接手柄", "Connect a controller over Bluetooth or USB"))
                        .font(.system(size: 12.5))
                        .foregroundStyle(KipTheme.textSecondary)
                }
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .testerCard()
    }

    private func subtitle(for device: ControllerDeviceInfo) -> String {
        let vendor: String = switch device.brand {
        case .xbox: "Microsoft"
        case .playStation: "Sony"
        case .switch: "Nintendo"
        default: device.vendorName ?? device.brand.displayName
        }
        return vendor
    }
}

struct ControllerArtView: View {
    let pressedButtons: Set<ControllerButton>
    var art: ControllerArt.Kind = .xboxSeriesX
    let highlight: Color

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                if let image = art.image() {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size.width, height: size.height)
                }
                ForEach(art.hotspots) { spot in
                    if pressedButtons.contains(spot.button) {
                        ZStack {
                            // Soft outer bloom for a brighter halo on both light and dark shells.
                            HotspotShape(spot: spot, size: size)
                                .stroke(highlight.opacity(0.62), lineWidth: 5)
                                .blur(radius: 7)
                            HotspotShape(spot: spot, size: size)
                                .stroke(highlight.opacity(0.95), lineWidth: 2.2)
                                .shadow(color: highlight.opacity(0.90), radius: 14)
                                .shadow(color: highlight.opacity(0.55), radius: 4)
                        }
                    }
                }
            }
        }
        .aspectRatio(art.aspectRatio, contentMode: .fit)
    }
}

struct HotspotShape: Shape {
    let spot: ButtonHotspot
    let size: CGSize

    func path(in rect: CGRect) -> Path {
        switch spot.kind {
        case let .circle(x, y, r):
            let diameter = r * size.width * 2
            let origin = CGPoint(
                x: x * size.width - diameter / 2,
                y: y * size.height - diameter / 2
            )
            return Path(ellipseIn: CGRect(origin: origin, size: CGSize(width: diameter, height: diameter)))
        case let .roundedRect(x, y, w, h, corner, rotation):
            let width = w * size.width
            let height = h * size.height
            var path = Path(
                roundedRect: CGRect(x: -width / 2, y: -height / 2, width: width, height: height),
                cornerRadius: min(width, height) * min(max(corner, 0), 0.5)
            )
            if rotation != 0 {
                let radians = rotation * .pi / 180
                let transform = CGAffineTransform(rotationAngle: radians)
                    .concatenating(CGAffineTransform(translationX: x * size.width, y: y * size.height))
                path = path.applying(transform)
                return path
            }
            return path.applying(CGAffineTransform(translationX: x * size.width, y: y * size.height))
        case let .polygon(points):
            let pixelPoints = points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
            return Self.smoothedClosedPath(pixelPoints)
        }
    }

    /// Smooth closed uniform cubic B-spline. Every segment is averaged from four adjacent
    /// control points, giving C2-continuous arcs with no local spikes at closely spaced or
    /// noisy contour vertices.
    private static func smoothedClosedPath(_ points: [CGPoint], samplesPerSegment: Int = 24) -> Path {
        var path = Path()
        let count = points.count
        guard count >= 3 else {
            guard let first = points.first else { return path }
            path.move(to: first)
            for point in points.dropFirst() { path.addLine(to: point) }
            path.closeSubpath()
            return path
        }

        for index in 0..<count {
            let p0 = points[index]
            let p1 = points[(index + 1) % count]
            let p2 = points[(index + 2) % count]
            let p3 = points[(index + 3) % count]

            for sample in 0..<samplesPerSegment {
                let t = CGFloat(sample) / CGFloat(samplesPerSegment)
                let t2 = t * t
                let t3 = t2 * t
                let b0 = (-t3 + 3 * t2 - 3 * t + 1) / 6
                let b1 = (3 * t3 - 6 * t2 + 4) / 6
                let b2 = (-3 * t3 + 3 * t2 + 3 * t + 1) / 6
                let b3 = t3 / 6
                let point = CGPoint(
                    x: b0 * p0.x + b1 * p1.x + b2 * p2.x + b3 * p3.x,
                    y: b0 * p0.y + b1 * p1.y + b2 * p2.y + b3 * p3.y
                )
                if index == 0 && sample == 0 {
                    path.move(to: point)
                } else {
                    path.addLine(to: point)
                }
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Sticks

struct SticksCard: View {
    let snapshot: ControllerSnapshot
    let brand: ControllerBrand

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(title: L10n.t("摇杆", "Sticks"))
            HStack(spacing: 16) {
                StickPadView(
                    title: L10n.t("左摇杆", "Left Stick"),
                    value: snapshot.leftStick,
                    isPressed: snapshot.buttons.contains(.leftThumb),
                    pressLabel: ControllerButton.leftThumb.label(for: brand)
                )
                StickPadView(
                    title: L10n.t("右摇杆", "Right Stick"),
                    value: snapshot.rightStick,
                    isPressed: snapshot.buttons.contains(.rightThumb),
                    pressLabel: ControllerButton.rightThumb.label(for: brand)
                )
            }
            .frame(maxWidth: .infinity)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}

struct StickPadView: View {
    let title: String
    let value: SIMD2<Float>
    let isPressed: Bool
    let pressLabel: String

    var body: some View {
        VStack(spacing: 8) {
            StickPadGraphic(value: value)
                .frame(width: 98, height: 98)
            Text(title)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(KipTheme.textPrimary)
            Text(String(format: "X %+.2f  Y %+.2f", value.x, value.y))
                .font(.system(size: 11))
                .monospacedDigit()
                .foregroundStyle(KipTheme.textSecondary)
            Text(isPressed ? L10n.t("\(pressLabel) 按下", "\(pressLabel) Pressed") : L10n.t("\(pressLabel) 未按下", "\(pressLabel) Released"))
                .font(.system(size: 10.5))
                .foregroundStyle(isPressed ? KipTheme.accent : KipTheme.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct StickPadGraphic: View {
    let value: SIMD2<Float>

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: side / 2, y: side / 2)
            let inset = side / 2 * 0.80
            let x = CGFloat(min(max(value.x, -1), 1))
            let y = CGFloat(min(max(value.y, -1), 1))
            let marker = CGPoint(x: center.x + x * inset, y: center.y - y * inset)

            ZStack {
                Circle()
                    .fill(KipTheme.diagramFill)
                Circle()
                    .strokeBorder(KipTheme.diagramStroke, lineWidth: 1)
                Circle()
                    .stroke(KipTheme.diagramGrid, lineWidth: 1)
                    .frame(width: side * 0.66, height: side * 0.66)
                Circle()
                    .stroke(KipTheme.diagramGrid.opacity(0.8), lineWidth: 1)
                    .frame(width: side * 0.33, height: side * 0.33)
                Path { path in
                    path.move(to: center)
                    path.addLine(to: marker)
                }
                .stroke(KipTheme.diagramLine, lineWidth: 1.2)
                Circle()
                    .fill(KipTheme.accent)
                    .frame(width: side * 0.09, height: side * 0.09)
                    .position(marker)
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

// MARK: - Triggers

struct TriggersCard: View {
    let snapshot: ControllerSnapshot
    let brand: ControllerBrand
    private let palette = HighlightPalette.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(title: L10n.t("扳机", "Triggers"))
            if brand == .switch {
                SwitchTriggerPair(
                    leftPressed: snapshot.leftTrigger > 0.5,
                    rightPressed: snapshot.rightTrigger > 0.5,
                    highlight: palette.color
                )
            } else {
                VStack(spacing: 10) {
                    TriggerRow(
                        label: brand.triggerLabel(left: true),
                        value: snapshot.leftTrigger
                    )
                    TriggerRow(
                        label: brand.triggerLabel(left: false),
                        value: snapshot.rightTrigger
                    )
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }
}

/// Switch triggers are digital, so show two shoulder pads that light up instead of fake analog bars.
struct SwitchTriggerPair: View {
    let leftPressed: Bool
    let rightPressed: Bool
    let highlight: Color

    var body: some View {
        HStack(spacing: 18) {
            SwitchTriggerPad(label: "ZL", isLeft: true, isPressed: leftPressed, highlight: highlight)
            SwitchTriggerPad(label: "ZR", isLeft: false, isPressed: rightPressed, highlight: highlight)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

struct SwitchTriggerPad: View {
    let label: String
    let isLeft: Bool
    let isPressed: Bool
    let highlight: Color

    var body: some View {
        let shape = SwitchTriggerSilhouette(isLeft: isLeft)
        ZStack {
            if isPressed {
                // Matches the pressed-hotspot treatment on the controller artwork.
                shape
                    .stroke(highlight.opacity(0.62), lineWidth: 5)
                    .blur(radius: 7)
            }
            shape
                .stroke(
                    isPressed ? highlight.opacity(0.95) : KipTheme.textSecondary.opacity(0.75),
                    lineWidth: isPressed ? 2.2 : 1.6
                )
                .shadow(color: isPressed ? highlight.opacity(0.90) : .clear, radius: 14)
                .shadow(color: isPressed ? highlight.opacity(0.55) : .clear, radius: 4)
            Text(label)
                .font(.system(size: 12.5, weight: .semibold))
                .foregroundStyle(isPressed ? highlight : KipTheme.textSecondary)
                .shadow(color: isPressed ? highlight.opacity(0.65) : .clear, radius: 6)
        }
        .frame(width: 104, height: 42)
        .animation(.easeOut(duration: 0.12), value: isPressed)
    }
}

/// Horizontal pill: fully rounded outer end, softly rounded inner end, symmetric top-to-bottom.
struct SwitchTriggerSilhouette: Shape {
    let isLeft: Bool

    func path(in rect: CGRect) -> Path {
        let outer = rect.height / 2
        let inner = rect.height * 0.14
        return UnevenRoundedRectangle(
            topLeadingRadius: isLeft ? outer : inner,
            bottomLeadingRadius: isLeft ? outer : inner,
            bottomTrailingRadius: isLeft ? inner : outer,
            topTrailingRadius: isLeft ? inner : outer,
            style: .continuous
        ).path(in: rect)
    }
}

struct TriggerRow: View {
    let label: String
    let value: Float

    private var clamped: CGFloat {
        CGFloat(min(max(value, 0), 1))
    }

    var body: some View {
        HStack(spacing: 12) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(KipTheme.textPrimary)
                .frame(width: 26, alignment: .leading)
            Text("\(Int((clamped * 100).rounded()))%")
                .font(.system(size: 12.5, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(KipTheme.textPrimary)
                .frame(width: 44, alignment: .leading)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(KipTheme.controlFill)
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [KipTheme.accent.opacity(0.72), KipTheme.accent.opacity(0.95)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: clamped > 0.005 ? max(10, geo.size.width * clamped) : 0)
                }
            }
            .frame(height: 18)
            .animation(.linear(duration: 0.06), value: clamped)
        }
    }
}

// MARK: - Extra buttons

struct ExtraButtonsCard: View {
    let buttons: [ExtraButton]
    let pressed: Set<String>
    private let palette = HighlightPalette.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(title: L10n.t("额外按键", "Extra Buttons"))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(minimum: 0), spacing: 8), count: 4),
                alignment: .leading,
                spacing: 8
            ) {
                ForEach(buttons) { button in
                    tile(for: button)
                }
            }

            Text(L10n.t("macOS 额外暴露的按键，无法判断具体位置与左右", "Additional buttons exposed by macOS; their physical location is unknown."))
                .font(.system(size: 11))
                .foregroundStyle(KipTheme.textTertiary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }

    private func tile(for button: ExtraButton) -> some View {
        let isPressed = pressed.contains(button.id)
        let highlight = palette.color
        let shape = RoundedRectangle(cornerRadius: 11, style: .continuous)
        return Text("B\(button.index)")
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(isPressed ? highlight : KipTheme.textSecondary)
            .lineLimit(1)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(shape.fill(isPressed ? highlight.opacity(0.14) : KipTheme.controlFill))
            .overlay(
                shape.strokeBorder(
                    isPressed ? highlight.opacity(0.92) : KipTheme.cardStroke,
                    lineWidth: isPressed ? 1.5 : 1
                )
            )
            .shadow(color: isPressed ? highlight.opacity(0.35) : .clear, radius: 8)
            .animation(.easeOut(duration: 0.12), value: isPressed)
    }
}

// MARK: - Rumble

struct RumbleCard: View {
    let locations: Set<ControllerRumbleLocation>
    let hasDevice: Bool
    let onTrigger: (ControllerRumbleLocation) -> Void

    private var orderedLocations: [ControllerRumbleLocation] {
        [.leftHandle, .rightHandle, .leftTrigger, .rightTrigger, .whole].filter { locations.contains($0) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(title: L10n.t("震动测试", "Rumble Test"))

            if !hasDevice {
                Text(L10n.t("连接手柄后可测试震动", "Connect a controller to test rumble"))
                    .font(.system(size: 12))
                    .foregroundStyle(KipTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else if orderedLocations.isEmpty {
                Text(L10n.t("当前连接未提供震动能力", "This connection does not expose rumble"))
                    .font(.system(size: 12))
                    .foregroundStyle(KipTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                VStack(spacing: 12) {
                    let items = orderedLocations
                    ForEach(Array(stride(from: 0, to: items.count, by: 2)), id: \.self) { index in
                        HStack(spacing: 12) {
                            rumbleButton(for: items[index])
                            if index + 1 < items.count {
                                rumbleButton(for: items[index + 1])
                            }
                        }
                    }
                }

                Text(hint)
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textTertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
    }

    private func rumbleButton(for location: ControllerRumbleLocation) -> some View {
        Button {
            onTrigger(location)
        } label: {
            HStack(spacing: 7) {
                Image(systemName: "waveform")
                    .font(.system(size: 12, weight: .medium))
                Text(title(for: location))
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(KipTheme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(RumbleButtonStyle())
        .frame(maxWidth: .infinity)
    }

    private var hint: String {
        let hasIndependentHandles = locations.contains(.leftHandle) && locations.contains(.rightHandle)
        if hasIndependentHandles {
            return L10n.t("点击测试马达震动", "Click to test the motor")
        }
        if orderedLocations.count == 1 && locations.contains(.whole) {
            return L10n.t("当前连接未暴露独立左右马达，仅支持整体震动", "This connection does not expose separate left/right motors; only whole-body rumble is available.")
        }
        return L10n.t("点击测试马达震动", "Click to test the motor")
    }

    private func title(for location: ControllerRumbleLocation) -> String {
        switch location {
        case .leftHandle: L10n.t("左马达", "Left Motor")
        case .rightHandle: L10n.t("右马达", "Right Motor")
        case .leftTrigger: L10n.t("左扳机", "Left Trigger")
        case .rightTrigger: L10n.t("右扳机", "Right Trigger")
        case .whole: L10n.t("整体震动", "Whole-Body Rumble")
        }
    }
}

struct RumbleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(configuration.isPressed ? KipTheme.pressedFill : KipTheme.controlFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(
                        configuration.isPressed ? KipTheme.pressedStroke : KipTheme.cardStroke,
                        lineWidth: 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
    }
}

// MARK: - Footer stats

struct FooterStatsView: View {
    let pollingRate: Double
    let pressedCount: Int
    let totalButtons: Int
    let battery: ControllerBattery?

    var body: some View {
        HStack(spacing: 0) {
            StatItem(icon: "waveform.path.ecg", text: L10n.t("轮询率 \(rateText)", "Polling \(rateText)"))
            statDivider
            StatItem(icon: "gamecontroller", text: L10n.t("按键 \(pressedCount)/\(totalButtons)", "Buttons \(pressedCount)/\(totalButtons)"))
            statDivider
            StatItem(icon: batterySymbol, text: L10n.t("电量 \(batteryText)", "Battery \(batteryText)"))
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var statDivider: some View {
        Rectangle()
            .fill(KipTheme.cardStroke)
            .frame(width: 1, height: 18)
    }

    private var rateText: String {
        guard pollingRate >= 1 else { return "-- Hz" }
        return "\(Int(pollingRate.rounded())) Hz"
    }

    private var batteryText: String {
        guard let battery, battery.level > 0 else { return "--" }
        return "\(Int((battery.level * 100).rounded()))%"
    }

    private var batterySymbol: String {
        guard let battery else { return "battery.0percent" }
        let level = battery.level
        if battery.state == .charging { return "battery.100percent.bolt" }
        switch level {
        case 0.75...: return "battery.100percent"
        case 0.5..<0.75: return "battery.75percent"
        case 0.25..<0.5: return "battery.50percent"
        case 0.1..<0.25: return "battery.25percent"
        default: return "battery.0percent"
        }
    }
}

struct StatItem: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .regular))
            Text(text)
                .font(.system(size: 13, weight: .medium))
                .monospacedDigit()
        }
        .foregroundStyle(KipTheme.textPrimary.opacity(0.88))
        .frame(maxWidth: .infinity)
    }
}
