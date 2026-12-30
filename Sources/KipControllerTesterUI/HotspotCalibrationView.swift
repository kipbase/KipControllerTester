import AppKit
import SwiftUI
import KipControllerTesterCore

/// Developer calibration editor for controller artwork hotspots.
/// Launch by setting `KIPCONTROLLERTESTER_CALIBRATE=1`; drag boxes to line up with the
/// artwork, then save. The exported JSON is applied back into `ControllerArt` by hand.
public struct HotspotCalibrationView: View {
    private enum ArtChoice: String, CaseIterable, Identifiable {
        case dualSense
        case xbox
        case switchPro

        var id: String { rawValue }

        var title: String {
            switch self {
            case .dualSense: "DualSense"
            case .xbox: "Xbox"
            case .switchPro: "Switch Pro"
            }
        }

        var kind: ControllerArt.Kind {
            switch self {
            case .dualSense: .dualSense
            case .xbox: .xboxSeriesX
            case .switchPro: .switchPro
            }
        }

        var brand: ControllerBrand {
            switch self {
            case .dualSense: .playStation
            case .xbox: .xbox
            case .switchPro: .switch
            }
        }
    }

    private struct HotspotDTO: Codable {
        var button: String
        var kind: String
        var x: Double
        var y: Double
        var r: Double?
        var w: Double?
        var h: Double?
    }

    private struct CalibrationExport: Codable {
        var dualSense: [HotspotDTO]
        var xboxSeriesX: [HotspotDTO]
        var switchPro: [HotspotDTO]?
    }

    @State private var art: ArtChoice = .dualSense
    @State private var dualSpots: [ButtonHotspot] = ControllerArt.dualSenseHotspots
    @State private var xboxSpots: [ButtonHotspot] = ControllerArt.xsxHotspots
    @State private var switchSpots: [ButtonHotspot] = ControllerArt.switchProHotspots
    @State private var selected: ControllerButton? = .touchpad
    @State private var dragOrigin: ButtonHotspot?
    @State private var resizeOrigin: ButtonHotspot?
    @State private var statusMessage = ""
    @State private var keyMonitor: Any?
    @State private var diameterText = ""
    @State private var widthText = ""
    @State private var heightText = ""

    private var saveURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory())
        return support
            .appendingPathComponent("KipControllerTester", isDirectory: true)
            .appendingPathComponent("hotspot-calibration.json")
    }

    public init() {}

    public var body: some View {
        ZStack {
            AppBackground()
            VStack(spacing: 18) {
                header
                HStack(spacing: 18) {
                    canvasCard
                    sidebar
                        .frame(width: 330)
                }
            }
            .padding(28)
        }
        .preferredColorScheme(.dark)
        .frame(minWidth: 1120, minHeight: 760)
        .onAppear {
            loadSaved()
            syncSizeFields()
            installKeyMonitor()
        }
        .onChange(of: selected) { _, _ in
            syncSizeFields()
        }
        .onDisappear {
            if let keyMonitor {
                NSEvent.removeMonitor(keyMonitor)
            }
            keyMonitor = nil
        }
    }

    private var spots: [ButtonHotspot] {
        switch art {
        case .dualSense: dualSpots
        case .xbox: xboxSpots
        case .switchPro: switchSpots
        }
    }

    private var selectedSpot: ButtonHotspot? {
        guard let selected else { return nil }
        return spots.first(where: { $0.button == selected })
    }

    private var header: some View {
        HStack {
            HStack(spacing: 9) {
                Image(systemName: "scope")
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(KipTheme.textPrimary)
                Text("热区校准")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
            }
            Spacer()
            Text("拖动框移动，拖右下角圆点调大小；改完点右侧保存")
                .font(.system(size: 12))
                .foregroundStyle(KipTheme.textSecondary)
        }
    }

    private var canvasCard: some View {
        GeometryReader { proxy in
            let container = proxy.size
            let artSize = fittedSize(in: container, aspect: art.kind.aspectRatio)
            ZStack {
                if let image = art.kind.image() {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: artSize.width, height: artSize.height)
                }
                ForEach(sortedSpots) { spot in
                    let shape = HotspotShape(spot: spot, size: artSize)
                    let isSelected = selected == spot.button
                    shape
                        .fill(isSelected ? KipTheme.pressedHighlight.opacity(0.10) : Color.clear)
                        .overlay {
                            shape.stroke(
                                isSelected ? KipTheme.pressedHighlight : Color.white.opacity(0.55),
                                lineWidth: isSelected ? 2 : 1
                            )
                        }
                        .contentShape(shape)
                        .onTapGesture { selected = spot.button }
                        .gesture(moveGesture(for: spot, artSize: artSize))
                    if isSelected {
                        Circle()
                            .fill(KipTheme.pressedHighlight)
                            .overlay(Circle().stroke(Color.black.opacity(0.55), lineWidth: 1))
                            .frame(width: 11, height: 11)
                            .position(handlePoint(for: spot, artSize: artSize))
                            .highPriorityGesture(resizeGesture(for: spot, artSize: artSize))
                    }
                }
            }
            .frame(width: artSize.width, height: artSize.height)
            .coordinateSpace(name: "artCanvas")
            .position(x: container.width / 2, y: container.height / 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .testerCard()
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("手柄", selection: $art) {
                ForEach(ArtChoice.allCases) { choice in
                    Text(choice.title).tag(choice)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .onChange(of: art) { _, newArt in
                let list: [ButtonHotspot] = switch newArt {
                case .dualSense: dualSpots
                case .xbox: xboxSpots
                case .switchPro: switchSpots
                }
                selected = list.first?.button
                syncSizeFields()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("操作")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
                Text("1. 在列表或图上点选要调的按键\n2. 拖动框子移动位置\n3. 拖动框子右下角绿色圆点调整大小\n4. 方向键微调 1 像素，Shift + 方向键一次 10 像素\n5. 也可在下方直接输入直径 / 宽高像素，让相似按键保持相同大小\n6. 全部调好后点“保存对齐结果”")
                    .font(.system(size: 12))
                    .foregroundStyle(KipTheme.textSecondary)
                    .lineSpacing(3)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(KipTheme.controlFill)
            )

            ScrollView {
                LazyVStack(spacing: 3) {
                    ForEach(spots) { spot in
                        spotRow(spot)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            if let selectedSpot {
                coordinateReadout(selectedSpot)
                sizeEditor(selectedSpot)
            }

            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textSecondary)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button("恢复默认") {
                    resetCurrentArt()
                }
                Spacer()
                Button("保存对齐结果") {
                    save()
                }
                .buttonStyle(.borderedProminent)
                .tint(KipTheme.pressedHighlight.opacity(0.85))
            }
        }
        .padding(16)
        .testerCard()
    }

    private func spotRow(_ spot: ButtonHotspot) -> some View {
        let isSelected = selected == spot.button
        return Button {
            selected = spot.button
        } label: {
            HStack(spacing: 8) {
                Text(spot.button.label(for: art.brand))
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(KipTheme.textPrimary)
                Text(spot.button.rawValue)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(KipTheme.textTertiary)
                Spacer(minLength: 0)
                if isSelected {
                    Image(systemName: "scope")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(KipTheme.pressedHighlight)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(isSelected ? KipTheme.controlFill : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func coordinateReadout(_ spot: ButtonHotspot) -> some View {
        let text: String = switch spot.kind {
        case let .circle(x, y, r):
            String(format: "x %.3f  y %.3f  r %.3f", x, y, r)
        case let .roundedRect(x, y, w, h):
            String(format: "x %.3f  y %.3f  w %.3f  h %.3f", x, y, w, h)
        }
        return Text(text)
            .font(.system(size: 12, design: .monospaced))
            .foregroundStyle(KipTheme.textPrimary)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(KipTheme.controlFill)
            )
    }

    private func sizeEditor(_ spot: ButtonHotspot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("尺寸（原图像素）")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(KipTheme.textSecondary)
            switch spot.kind {
            case .circle:
                sizeField("直径", text: $diameterText)
            case .roundedRect:
                HStack(spacing: 10) {
                    sizeField("宽", text: $widthText)
                    sizeField("高", text: $heightText)
                }
            }
            Text("输入后即时生效，可用它把相似按键调成同一尺寸")
                .font(.system(size: 10))
                .foregroundStyle(KipTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(KipTheme.controlFill)
        )
        .onChange(of: diameterText) { _, _ in applySizeInput() }
        .onChange(of: widthText) { _, _ in applySizeInput() }
        .onChange(of: heightText) { _, _ in applySizeInput() }
    }

    private func sizeField(_ title: String, text: Binding<String>) -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(KipTheme.textSecondary)
            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12, design: .monospaced))
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 54)
            Text("px")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(KipTheme.textTertiary)
        }
    }

    private func syncSizeFields() {
        guard let spot = selectedSpot else {
            diameterText = ""
            widthText = ""
            heightText = ""
            return
        }
        let pixels = art.kind.pixelSize
        switch spot.kind {
        case let .circle(_, _, r):
            diameterText = String(Int((r * 2 * pixels.width).rounded()))
            widthText = ""
            heightText = ""
        case let .roundedRect(_, _, w, h):
            widthText = String(Int((w * pixels.width).rounded()))
            heightText = String(Int((h * pixels.height).rounded()))
            diameterText = ""
        }
    }

    private func applySizeInput() {
        guard let spot = selectedSpot else { return }
        let pixels = art.kind.pixelSize
        switch spot.kind {
        case let .circle(x, y, r):
            guard let diameter = Double(diameterText), diameter >= 4 else { return }
            let newRadius = max(0.002, min(0.5, (diameter / 2) / pixels.width))
            if abs(newRadius - r) > 0.00001 {
                updateSpot(ButtonHotspot(button: spot.button, kind: .circle(x: x, y: y, r: newRadius)))
            }
        case let .roundedRect(x, y, w, h):
            var newWidth = w
            var newHeight = h
            if let width = Double(widthText), width >= 4 {
                newWidth = max(0.004, min(1, width / pixels.width))
            }
            if let height = Double(heightText), height >= 4 {
                newHeight = max(0.004, min(1, height / pixels.height))
            }
            if abs(newWidth - w) > 0.00001 || abs(newHeight - h) > 0.00001 {
                updateSpot(ButtonHotspot(button: spot.button, kind: .roundedRect(x: x, y: y, w: newWidth, h: newHeight)))
            }
        }
    }

    // MARK: - Layout helpers

    private var sortedSpots: [ButtonHotspot] {
        spots.sorted { area($0) > area($1) }
    }

    private func area(_ spot: ButtonHotspot) -> CGFloat {
        switch spot.kind {
        case let .circle(_, _, r):
            .pi * r * r
        case let .roundedRect(_, _, w, h):
            w * h / art.kind.aspectRatio
        }
    }

    private func fittedSize(in container: CGSize, aspect: CGFloat) -> CGSize {
        guard container.width > 0, container.height > 0 else { return .zero }
        let available = CGSize(width: container.width - 40, height: container.height - 40)
        if available.width / available.height > aspect {
            return CGSize(width: available.height * aspect, height: available.height)
        }
        return CGSize(width: available.width, height: available.width / aspect)
    }

    private func handlePoint(for spot: ButtonHotspot, artSize: CGSize) -> CGPoint {
        switch spot.kind {
        case let .circle(x, y, r):
            CGPoint(x: (x + r) * artSize.width, y: y * artSize.height)
        case let .roundedRect(x, y, w, h):
            CGPoint(x: (x + w / 2) * artSize.width, y: (y + h / 2) * artSize.height)
        }
    }

    // MARK: - Editing

    private func moveGesture(for spot: ButtonHotspot, artSize: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named("artCanvas"))
            .onChanged { value in
                if dragOrigin == nil {
                    dragOrigin = spot
                    selected = spot.button
                }
                guard let origin = dragOrigin else { return }
                let dx = value.translation.width / artSize.width
                let dy = value.translation.height / artSize.height
                updateSpot(moved(origin, dx: dx, dy: dy))
            }
            .onEnded { _ in dragOrigin = nil }
    }

    private func resizeGesture(for spot: ButtonHotspot, artSize: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("artCanvas"))
            .onChanged { value in
                if resizeOrigin == nil {
                    resizeOrigin = spot
                    selected = spot.button
                }
                guard let origin = resizeOrigin else { return }
                switch origin.kind {
                case let .circle(x, y, r):
                    let newRadius = max(0.002, r + value.translation.width / artSize.width)
                    updateSpot(ButtonHotspot(button: origin.button, kind: .circle(x: x, y: y, r: newRadius)))
                case let .roundedRect(x, y, w, h):
                    let newWidth = max(0.004, w + 2 * value.translation.width / artSize.width)
                    let newHeight = max(0.004, h + 2 * value.translation.height / artSize.height)
                    updateSpot(ButtonHotspot(button: origin.button, kind: .roundedRect(x: x, y: y, w: newWidth, h: newHeight)))
                }
                syncSizeFields()
            }
            .onEnded { _ in resizeOrigin = nil }
    }

    private func moved(_ spot: ButtonHotspot, dx: CGFloat, dy: CGFloat) -> ButtonHotspot {
        switch spot.kind {
        case let .circle(x, y, r):
            ButtonHotspot(
                button: spot.button,
                kind: .circle(x: min(max(x + dx, 0), 1), y: min(max(y + dy, 0), 1), r: r)
            )
        case let .roundedRect(x, y, w, h):
            ButtonHotspot(
                button: spot.button,
                kind: .roundedRect(x: min(max(x + dx, 0), 1), y: min(max(y + dy, 0), 1), w: w, h: h)
            )
        }
    }

    // MARK: - Keyboard nudging

    private func installKeyMonitor() {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // Let text fields receive arrow keys while editing pixel sizes.
            if NSApp.keyWindow?.firstResponder is NSTextView { return event }
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            guard flags.intersection([.command, .control, .option]).isEmpty else { return event }
            let step: CGFloat = flags.contains(.shift) ? 10 : 1
            switch event.keyCode {
            case 123:
                nudge(dx: -step, dy: 0)
                return nil
            case 124:
                nudge(dx: step, dy: 0)
                return nil
            case 125:
                nudge(dx: 0, dy: step)
                return nil
            case 126:
                nudge(dx: 0, dy: -step)
                return nil
            default:
                return event
            }
        }
    }

    /// Moves the selected hotspot by whole artwork pixels (normalized to the source image).
    private func nudge(dx: CGFloat, dy: CGFloat) {
        guard let spot = selectedSpot else { return }
        let pixels = art.kind.pixelSize
        updateSpot(moved(spot, dx: dx / pixels.width, dy: dy / pixels.height))
    }

    private func updateSpot(_ spot: ButtonHotspot) {
        switch art {
        case .dualSense:
            if let index = dualSpots.firstIndex(where: { $0.button == spot.button }) {
                dualSpots[index] = spot
            }
        case .xbox:
            if let index = xboxSpots.firstIndex(where: { $0.button == spot.button }) {
                xboxSpots[index] = spot
            }
        case .switchPro:
            if let index = switchSpots.firstIndex(where: { $0.button == spot.button }) {
                switchSpots[index] = spot
            }
        }
    }

    private func resetCurrentArt() {
        switch art {
        case .dualSense:
            dualSpots = ControllerArt.dualSenseHotspots
        case .xbox:
            xboxSpots = ControllerArt.xsxHotspots
        case .switchPro:
            switchSpots = ControllerArt.switchProHotspots
        }
        statusMessage = "已恢复当前手柄的默认坐标"
    }

    // MARK: - Persistence

    private static func dto(for spot: ButtonHotspot) -> HotspotDTO {
        switch spot.kind {
        case let .circle(x, y, r):
            HotspotDTO(
                button: spot.button.rawValue,
                kind: "circle",
                x: Double(x),
                y: Double(y),
                r: Double(r),
                w: nil,
                h: nil
            )
        case let .roundedRect(x, y, w, h):
            HotspotDTO(
                button: spot.button.rawValue,
                kind: "roundedRect",
                x: Double(x),
                y: Double(y),
                r: nil,
                w: Double(w),
                h: Double(h)
            )
        }
    }

    private static func spot(from dto: HotspotDTO) -> ButtonHotspot? {
        guard let button = ControllerButton(rawValue: dto.button) else { return nil }
        switch dto.kind {
        case "circle":
            guard let r = dto.r else { return nil }
            return ButtonHotspot(button: button, kind: .circle(x: dto.x, y: dto.y, r: r))
        case "roundedRect":
            guard let w = dto.w, let h = dto.h else { return nil }
            return ButtonHotspot(button: button, kind: .roundedRect(x: dto.x, y: dto.y, w: w, h: h))
        default:
            return nil
        }
    }

    private func save() {
        let export = CalibrationExport(
            dualSense: dualSpots.map(Self.dto(for:)),
            xboxSeriesX: xboxSpots.map(Self.dto(for:)),
            switchPro: switchSpots.map(Self.dto(for:))
        )
        do {
            let directory = saveURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(export)
            try data.write(to: saveURL, options: .atomic)
            statusMessage = "已保存到 \(saveURL.path)"
        } catch {
            statusMessage = "保存失败：\(error.localizedDescription)"
        }
    }

    private func loadSaved() {
        guard let data = try? Data(contentsOf: saveURL),
              let export = try? JSONDecoder().decode(CalibrationExport.self, from: data)
        else { return }
        let loadedDual = export.dualSense.compactMap(Self.spot(from:))
        let loadedXbox = export.xboxSeriesX.compactMap(Self.spot(from:))
        if !loadedDual.isEmpty { dualSpots = loadedDual }
        if !loadedXbox.isEmpty { xboxSpots = loadedXbox }
        if let savedSwitch = export.switchPro {
            let loadedSwitch = savedSwitch.compactMap(Self.spot(from:))
            if !loadedSwitch.isEmpty { switchSpots = loadedSwitch }
        }
        statusMessage = "已载入上次保存的坐标"
    }
}
