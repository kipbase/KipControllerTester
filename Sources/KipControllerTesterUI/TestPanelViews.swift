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
    var helpText: String?

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(KipTheme.textPrimary)
            if let helpText {
                Image(systemName: "info.circle")
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textTertiary)
                    .help(helpText)
            }
        }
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
                    pressedCount: model.testedButtons.count,
                    totalButtons: capabilities.buttons.count,
                    battery: device?.battery
                )
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Extra capability cards (adaptive triggers, touchpad, motion, lightbar) make
            // the right column taller than the window on shorter displays, so it scrolls.
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 14) {
                    SticksCard(snapshot: model.snapshot, brand: brand)
                    TriggersCard(snapshot: model.snapshot, brand: brand)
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

// MARK: - Artwork

struct ArtworkCard: View {
    let device: ControllerDeviceInfo?
    let snapshot: ControllerSnapshot

    var body: some View {
        VStack(spacing: 0) {
            if let device {
                Text(device.name)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
                    .padding(.top, 10)
                Text(subtitle(for: device))
                    .font(.system(size: 13))
                    .foregroundStyle(KipTheme.textSecondary)
                    .padding(.top, 6)
                if device.model == .generic {
                    Text("未识别的型号，按通用手柄布局测试，仅显示 macOS 暴露的能力")
                        .font(.system(size: 11))
                        .foregroundStyle(KipTheme.textTertiary)
                        .padding(.top, 5)
                }

                Spacer(minLength: 10)

                ControllerArtView(
                    pressedButtons: snapshot.buttons,
                    art: ControllerArt.Kind.artwork(for: device.model)
                )
                    .frame(maxWidth: 540, maxHeight: 430)
                    .padding(.horizontal, 24)

                Spacer(minLength: 14)
            } else {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "gamecontroller")
                        .font(.system(size: 42, weight: .regular))
                        .foregroundStyle(KipTheme.textTertiary)
                    Text("未检测到手柄")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(KipTheme.textPrimary)
                    Text("请通过蓝牙或 USB 连接手柄")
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
        return "\(vendor) · \(device.transport.displayName)"
    }
}

struct ControllerArtView: View {
    let pressedButtons: Set<ControllerButton>
    var art: ControllerArt.Kind = .xboxSeriesX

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
                        HotspotShape(spot: spot, size: size)
                            .stroke(KipTheme.pressedHighlight.opacity(0.78), lineWidth: 2)
                            .shadow(color: KipTheme.pressedHighlight.opacity(0.50), radius: 8)
                            .shadow(color: KipTheme.pressedHighlight.opacity(0.25), radius: 2)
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

    /// Interpolating centripetal Catmull-Rom spline rendered as a dense polyline. Curves pass
    /// through the original control points so calibration alignment stays intact while arcs
    /// become smooth instead of showing straight polygon edges.
    private static func smoothedClosedPath(_ points: [CGPoint], samplesPerSegment: Int = 12) -> Path {
        var path = Path()
        let count = points.count
        guard count >= 3 else {
            guard let first = points.first else { return path }
            path.move(to: first)
            for point in points.dropFirst() { path.addLine(to: point) }
            path.closeSubpath()
            return path
        }

        func knotDelta(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
            max(hypot(b.x - a.x, b.y - a.y), 0.001)
        }

        func interpolate(_ a: CGPoint, _ b: CGPoint, _ ta: CGFloat, _ tb: CGFloat, at t: CGFloat) -> CGPoint {
            let span = tb - ta
            guard span > 0 else { return a }
            let wa = (tb - t) / span
            let wb = (t - ta) / span
            return CGPoint(x: a.x * wa + b.x * wb, y: a.y * wa + b.y * wb)
        }

        for index in 0..<count {
            let p0 = points[(index - 1 + count) % count]
            let p1 = points[index]
            let p2 = points[(index + 1) % count]
            let p3 = points[(index + 2) % count]

            let t0: CGFloat = 0
            let t1 = t0 + sqrt(knotDelta(p0, p1))
            let t2 = t1 + sqrt(knotDelta(p1, p2))
            let t3 = t2 + sqrt(knotDelta(p2, p3))

            for sample in 0..<samplesPerSegment {
                let u = CGFloat(sample) / CGFloat(samplesPerSegment)
                let t = t1 + (t2 - t1) * u
                let a1 = interpolate(p0, p1, t0, t1, at: t)
                let a2 = interpolate(p1, p2, t1, t2, at: t)
                let a3 = interpolate(p2, p3, t2, t3, at: t)
                let b1 = interpolate(a1, a2, t0, t2, at: t)
                let b2 = interpolate(a2, a3, t1, t3, at: t)
                let c = interpolate(b1, b2, t1, t2, at: t)
                if index == 0 && sample == 0 {
                    path.move(to: c)
                } else {
                    path.addLine(to: c)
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
            CardHeader(title: "摇杆", helpText: "显示左右摇杆的原始位置，范围 -1.00 ~ +1.00。")
            HStack(spacing: 16) {
                StickPadView(
                    title: "左摇杆",
                    value: snapshot.leftStick,
                    isPressed: snapshot.buttons.contains(.leftThumb),
                    pressLabel: ControllerButton.leftThumb.label(for: brand)
                )
                StickPadView(
                    title: "右摇杆",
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
            Text(isPressed ? "\(pressLabel) 按下" : "\(pressLabel) 未按下")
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
                    .fill(Color.white.opacity(0.035))
                Circle()
                    .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                Circle()
                    .stroke(Color.white.opacity(0.055), lineWidth: 1)
                    .frame(width: side * 0.66, height: side * 0.66)
                Circle()
                    .stroke(Color.white.opacity(0.045), lineWidth: 1)
                    .frame(width: side * 0.33, height: side * 0.33)
                Path { path in
                    path.move(to: center)
                    path.addLine(to: marker)
                }
                .stroke(Color.white.opacity(0.22), lineWidth: 1.2)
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

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            CardHeader(
                title: "扳机",
                helpText: "显示 \(brand.triggerLabel(left: true)) / \(brand.triggerLabel(left: false)) 的模拟行程，0% ~ 100%。"
            )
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
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .testerCard()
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
            CardHeader(
                title: "震动测试",
                helpText: "按手柄在 macOS 上暴露的震动执行器测试，支持独立握柄马达时会分别显示左 / 右马达。"
            )

            if !hasDevice {
                Text("连接手柄后可测试震动")
                    .font(.system(size: 12))
                    .foregroundStyle(KipTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else if orderedLocations.isEmpty {
                Text("当前连接未提供震动能力")
                    .font(.system(size: 12))
                    .foregroundStyle(KipTheme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 12)
            } else {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12),
                    ],
                    spacing: 12
                ) {
                    ForEach(orderedLocations, id: \.self) { location in
                        Button {
                            onTrigger(location)
                        } label: {
                            HStack(spacing: 7) {
                                Image(systemName: "waveform")
                                    .font(.system(size: 12, weight: .medium))
                                Text(title(for: location))
                                    .font(.system(size: 13, weight: .medium))
                            }
                            .foregroundStyle(KipTheme.textPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(RumbleButtonStyle())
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

    private var hint: String {
        let hasIndependentHandles = locations.contains(.leftHandle) && locations.contains(.rightHandle)
        if hasIndependentHandles {
            return "点击测试马达震动"
        }
        if orderedLocations.count == 1 && locations.contains(.whole) {
            return "当前连接未暴露独立左右马达，仅支持整体震动"
        }
        return "点击测试马达震动"
    }

    private func title(for location: ControllerRumbleLocation) -> String {
        switch location {
        case .leftHandle: "左马达"
        case .rightHandle: "右马达"
        case .leftTrigger: "左扳机"
        case .rightTrigger: "右扳机"
        case .whole: "整体震动"
        }
    }
}

struct RumbleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(configuration.isPressed ? Color.white.opacity(0.16) : KipTheme.controlFill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(
                        configuration.isPressed ? Color.white.opacity(0.32) : KipTheme.cardStroke,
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
            StatItem(icon: "waveform.path.ecg", text: "轮询率 \(rateText)")
            statDivider
            StatItem(icon: "gamecontroller", text: "按键 \(pressedCount)/\(totalButtons)")
            statDivider
            StatItem(icon: batterySymbol, text: "电量 \(batteryText)")
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .testerCard(cornerRadius: 14)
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
