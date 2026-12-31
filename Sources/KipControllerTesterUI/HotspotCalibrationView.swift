import AppKit
import SwiftUI
import KipControllerTesterCore

/// Developer calibration editor for controller artwork hotspots.
/// Launch by setting `KIPCONTROLLERTESTER_CALIBRATE=1`; adjust hotspots to line up with the
/// artwork, then save. The exported JSON is applied back into `ControllerArt` by hand.
public struct HotspotCalibrationView: View {
    private enum ArtChoice: String, CaseIterable, Identifiable {
        case dualSense
        case xbox
        case xboxElite
        case switchPro

        var id: String { rawValue }

        var title: String {
            switch self {
            case .dualSense: "DualSense"
            case .xbox: "Xbox"
            case .xboxElite: "Xbox Elite"
            case .switchPro: "Switch Pro"
            }
        }

        var kind: ControllerArt.Kind {
            switch self {
            case .dualSense: .dualSense
            case .xbox: .xboxSeriesX
            case .xboxElite: .xboxElite
            case .switchPro: .switchPro
            }
        }

        var brand: ControllerBrand {
            switch self {
            case .dualSense: .playStation
            case .xbox, .xboxElite: .xbox
            case .switchPro: .switch
            }
        }

        init?(kind: ControllerArt.Kind) {
            switch kind {
            case .dualSense: self = .dualSense
            case .xboxSeriesX: self = .xbox
            case .xboxElite: self = .xboxElite
            case .switchPro: self = .switchPro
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
        var corner: Double?
        var rotation: Double?
        var points: [[Double]]?
    }

    private struct CalibrationExport: Codable {
        var revision: Int?
        var dualSense: [HotspotDTO]
        var xboxSeriesX: [HotspotDTO]
        var xboxElite: [HotspotDTO]?
        var switchPro: [HotspotDTO]?
    }

    private enum SpotShape: String, CaseIterable, Identifiable {
        case circle
        case roundedRect

        var id: String { rawValue }

        var title: String {
            switch self {
            case .circle: L10n.t("圆形", "Circle")
            case .roundedRect: L10n.t("矩形", "Rectangle")
            }
        }
    }

    private static let currentRevision = 6

    private let palette = HighlightPalette.shared
    private let settings = AppSettings.shared
    @State private var art: ArtChoice = .dualSense
    @State private var dualSpots: [ButtonHotspot] = ControllerArt.dualSenseHotspots
    @State private var xboxSpots: [ButtonHotspot] = ControllerArt.xsxHotspots
    @State private var eliteSpots: [ButtonHotspot] = ControllerArt.eliteHotspots
    @State private var switchSpots: [ButtonHotspot] = ControllerArt.switchProHotspots
    @State private var selected: ControllerButton? = .touchpad
    @State private var dragOrigin: ButtonHotspot?
    @State private var resizeOrigin: ButtonHotspot?
    @State private var statusMessage = ""
    @State private var keyMonitor: Any?
    @State private var diameterText = ""
    @State private var widthText = ""
    @State private var heightText = ""
    @State private var cornerText = ""
    @State private var rotationText = ""

    private var saveURL: URL {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory())
        return support
            .appendingPathComponent("KipControllerTester", isDirectory: true)
            .appendingPathComponent("hotspot-calibration.json")
    }

    public init(initialArt: ControllerArt.Kind = .dualSense) {
        _art = State(initialValue: ArtChoice(kind: initialArt) ?? .dualSense)
    }

    public var body: some View {
        let _ = settings.language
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
        .frame(minWidth: 1120, minHeight: 760)
        .onAppear {
            settings.applyAppearance()
            loadSaved()
            if !spots.contains(where: { $0.button == selected }) {
                selected = spots.first?.button
            }
            syncSizeFields()
            installKeyMonitor()
        }
        .onChange(of: selected) { _, _ in
            syncSizeFields()
        }
        .onChange(of: settings.appearance) { _, _ in
            settings.applyAppearance()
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
        case .xboxElite: eliteSpots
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
                Text(L10n.t("热区校准", "Hotspot Calibration"))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
            }
            Spacer()
            Text(L10n.t("拖动框移动，拖右下角圆点调大小；改完点右侧保存", "Drag a box to move it, drag the lower-right dot to resize; save from the sidebar when done"))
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
                        .fill(isSelected ? palette.color.opacity(0.10) : Color.clear)
                        .overlay {
                            shape.stroke(
                                isSelected ? palette.color : KipTheme.calibrationOutline,
                                lineWidth: isSelected ? 2 : 1
                            )
                        }
                        .contentShape(shape)
                        .onTapGesture {
                            endEditing()
                            selected = spot.button
                        }
                        .gesture(moveGesture(for: spot, artSize: artSize))
                    if isSelected && showsResizeHandle(spot) {
                        Circle()
                            .fill(palette.color)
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
            Picker(L10n.t("手柄", "Controller"), selection: $art) {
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
                case .xboxElite: eliteSpots
                case .switchPro: switchSpots
                }
                selected = list.first?.button
                syncSizeFields()
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(L10n.t("操作", "How To"))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(KipTheme.textPrimary)
                Text(L10n.t(
                    "1. 在列表或图上点选要调的按键\n2. 拖动框子移动位置，拖右下角圆点调整大小\n3. 方向键微调 1 像素，Shift + 方向键一次 10 像素\n4. 下方可切换圆形/矩形，输入直径、宽高、圆角、旋转角度\n5. 全部调好后点“保存对齐结果”",
                    "1. Pick a button in the list or on the artwork\n2. Drag the box to move it, drag its lower-right dot to resize\n3. Arrow keys nudge 1 px; Shift + arrow keys nudge 10 px\n4. Switch circle/rectangle below and enter diameter, width, height, corner radius, rotation\n5. Save alignment from the sidebar when finished"
                ))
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
                Button(L10n.t("恢复默认", "Restore Defaults")) {
                    resetCurrentArt()
                }
                Spacer()
                Button(L10n.t("保存对齐结果", "Save Alignment")) {
                    save()
                }
                .buttonStyle(.borderedProminent)
                .tint(palette.color.opacity(0.85))
            }
        }
        .padding(16)
        .testerCard()
    }

    private func spotRow(_ spot: ButtonHotspot) -> some View {
        let isSelected = selected == spot.button
        return Button {
            endEditing()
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
                        .foregroundStyle(palette.color)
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
        let text: String
        switch spot.kind {
        case let .circle(x, y, r):
            text = String(format: "x %.3f  y %.3f  r %.3f", x, y, r)
        case let .roundedRect(x, y, w, h, corner, rotation):
            text = String(format: "x %.3f  y %.3f  w %.3f  h %.3f  corner %.3f  rot %.1f°", x, y, w, h, corner, rotation)
        case let .polygon(points):
            let box = polygonBounds(points)
            let pixels = art.kind.pixelSize
            text = String(
                format: L10n.t("轮廓 %d 点  %d×%d px  x %.3f y %.3f", "Contour %d pts  %d×%d px  x %.3f y %.3f"),
                points.count,
                Int((box.width * pixels.width).rounded()),
                Int((box.height * pixels.height).rounded()),
                box.midX,
                box.midY
            )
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
            Text(L10n.t("形状与尺寸（原图像素）", "Shape & Size (source pixels)"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(KipTheme.textSecondary)
            if case .polygon = spot.kind {
                Text(L10n.t("手绘轮廓：拖动整体移动，拖右下角圆点或输入宽高缩放", "Traced contour: drag to move, drag the lower-right dot or enter width/height to scale"))
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Picker(L10n.t("形状", "Shape"), selection: Binding(
                    get: {
                        if case .circle = spot.kind { return SpotShape.circle }
                        return .roundedRect
                    },
                    set: { changeShape(to: $0) }
                )) {
                    ForEach(SpotShape.allCases) { shape in
                        Text(shape.title).tag(shape)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            switch spot.kind {
            case .circle:
                sizeField(L10n.t("直径", "Diameter"), text: $diameterText)
            case let .roundedRect(_, _, w, h, _, _):
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 10) {
                        sizeField(L10n.t("宽", "Width"), text: $widthText)
                        sizeField(L10n.t("高", "Height"), text: $heightText)
                    }
                    sizeField(L10n.t("圆角", "Corner"), text: $cornerText, rangeHint: cornerRangeHint(w: w, h: h))
                    sizeField(L10n.t("旋转", "Rotation"), text: $rotationText, rangeHint: "-180°–180°", unit: "°")
                }
            case .polygon:
                HStack(spacing: 10) {
                    sizeField(L10n.t("宽", "Width"), text: $widthText)
                    sizeField(L10n.t("高", "Height"), text: $heightText)
                }
            }
            Text(L10n.t("输入后即时生效，可用它把相似按键调成同一尺寸", "Applied as you type; useful for matching similar buttons to the same size"))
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
        .onChange(of: cornerText) { _, _ in applySizeInput() }
        .onChange(of: rotationText) { _, _ in applySizeInput() }
    }

    private func cornerRangeHint(w: CGFloat, h: CGFloat) -> String {
        let pixels = art.kind.pixelSize
        let maxCorner = max(0, Int((min(w * pixels.width, h * pixels.height) / 2).rounded()))
        return "0–\(maxCorner) px"
    }

    private func sizeField(_ title: String, text: Binding<String>, rangeHint: String? = nil, unit: String = "px") -> some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 12))
                .foregroundStyle(KipTheme.textSecondary)
            TextField("", text: text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 12, design: .monospaced))
                .multilineTextAlignment(.trailing)
                .frame(minWidth: 48)
            Text(unit)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(KipTheme.textTertiary)
            if let rangeHint {
                Text(rangeHint)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(KipTheme.textTertiary)
            }
        }
    }

    /// Releases the text field's key focus so arrow keys return to moving the selected hotspot.
    private func endEditing() {
        if NSApp.keyWindow?.firstResponder is NSTextView {
            NSApp.keyWindow?.makeFirstResponder(nil)
        }
    }

    private func changeShape(to shape: SpotShape) {
        guard let spot = selectedSpot else { return }
        let pixels = art.kind.pixelSize
        switch (spot.kind, shape) {
        case let (.circle(x, y, r), .roundedRect):
            let diameter = r * 2 * pixels.width
            updateSpot(ButtonHotspot(
                button: spot.button,
                kind: .roundedRect(
                    x: x,
                    y: y,
                    w: diameter / pixels.width,
                    h: diameter / pixels.height,
                    corner: 0.5,
                    rotation: 0
                )
            ))
        case let (.roundedRect(x, y, w, h, _, _), .circle):
            let averageDiameter = (w * pixels.width + h * pixels.height) / 2
            let newRadius = max(0.002, min(0.5, (averageDiameter / 2) / pixels.width))
            updateSpot(ButtonHotspot(button: spot.button, kind: .circle(x: x, y: y, r: newRadius)))
        default:
            return
        }
        syncSizeFields()
    }

    private func syncSizeFields() {
        guard let spot = selectedSpot else {
            diameterText = ""
            widthText = ""
            heightText = ""
            cornerText = ""
            rotationText = ""
            return
        }
        let pixels = art.kind.pixelSize
        switch spot.kind {
        case let .circle(_, _, r):
            diameterText = String(Int((r * 2 * pixels.width).rounded()))
            widthText = ""
            heightText = ""
            cornerText = ""
            rotationText = ""
        case let .roundedRect(_, _, w, h, corner, rotation):
            let widthPx = w * pixels.width
            let heightPx = h * pixels.height
            widthText = String(Int(widthPx.rounded()))
            heightText = String(Int(heightPx.rounded()))
            cornerText = String(Int((min(widthPx, heightPx) * min(max(corner, 0), 0.5)).rounded()))
            rotationText = String(format: "%.1f", rotation)
            diameterText = ""
        case let .polygon(points):
            let box = polygonBounds(points)
            widthText = String(Int((box.width * pixels.width).rounded()))
            heightText = String(Int((box.height * pixels.height).rounded()))
            diameterText = ""
            cornerText = ""
            rotationText = ""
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
        case let .roundedRect(x, y, w, h, corner, rotation):
            var newWidthPx = w * pixels.width
            var newHeightPx = h * pixels.height
            if let width = Double(widthText), width >= 4 {
                newWidthPx = max(2, min(pixels.width, width))
            }
            if let height = Double(heightText), height >= 4 {
                newHeightPx = max(2, min(pixels.height, height))
            }
            var newCorner = corner
            if let cornerValue = Double(cornerText), cornerValue >= 0 {
                let maxCorner = min(newWidthPx, newHeightPx) / 2
                newCorner = min(max(cornerValue, 0), maxCorner) / min(newWidthPx, newHeightPx)
            }
            let maxAllowedCornerPx = min(newWidthPx, newHeightPx) / 2
            if newCorner * min(newWidthPx, newHeightPx) > maxAllowedCornerPx {
                newCorner = 0.5
            }
            newCorner = min(max(newCorner, 0), 0.5)
            var newRotation = rotation
            if let rotationValue = Double(rotationText), rotationValue.isFinite {
                newRotation = min(max(rotationValue, -180), 180)
            }
            let newW = newWidthPx / pixels.width
            let newH = newHeightPx / pixels.height
            if abs(newW - w) > 0.00001 || abs(newH - h) > 0.00001
                || abs(newCorner - corner) > 0.00001 || abs(newRotation - rotation) > 0.001 {
                updateSpot(ButtonHotspot(
                    button: spot.button,
                    kind: .roundedRect(x: x, y: y, w: newW, h: newH, corner: newCorner, rotation: newRotation)
                ))
            }
        case let .polygon(points):
            let box = polygonBounds(points)
            var newWidthPx = box.width * pixels.width
            var newHeightPx = box.height * pixels.height
            if let width = Double(widthText), width >= 4 {
                newWidthPx = max(4, min(pixels.width, width))
            }
            if let height = Double(heightText), height >= 4 {
                newHeightPx = max(4, min(pixels.height, height))
            }
            let newW = newWidthPx / pixels.width
            let newH = newHeightPx / pixels.height
            if abs(newW - box.width) > 0.00001 || abs(newH - box.height) > 0.00001 {
                updateSpot(ButtonHotspot(
                    button: spot.button,
                    kind: .polygon(points: scaledPolygon(points, width: newW, height: newH))
                ))
            }
        }
    }

    // MARK: - Layout helpers

    private func polygonBounds(_ points: [CGPoint]) -> CGRect {
        guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
              let minY = points.map(\.y).min(), let maxY = points.map(\.y).max()
        else { return .zero }
        return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    private func scaledPolygon(_ points: [CGPoint], width: CGFloat, height: CGFloat) -> [CGPoint] {
        let box = polygonBounds(points)
        guard box.width > 0.0001, box.height > 0.0001 else { return points }
        let sx = width / box.width
        let sy = height / box.height
        return points.map { point in
            CGPoint(
                x: box.midX + (point.x - box.midX) * sx,
                y: box.midY + (point.y - box.midY) * sy
            )
        }
    }

    private var sortedSpots: [ButtonHotspot] {
        spots.sorted { area($0) > area($1) }
    }

    private func area(_ spot: ButtonHotspot) -> CGFloat {
        switch spot.kind {
        case let .circle(_, _, r):
            return .pi * r * r
        case let .roundedRect(_, _, w, h, _, _):
            return w * h / art.kind.aspectRatio
        case let .polygon(points):
            guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
                  let minY = points.map(\.y).min(), let maxY = points.map(\.y).max()
            else { return 0 }
            return (maxX - minX) * (maxY - minY) / art.kind.aspectRatio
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

    private func showsResizeHandle(_ spot: ButtonHotspot) -> Bool {
        true
    }

    private func handlePoint(for spot: ButtonHotspot, artSize: CGSize) -> CGPoint {
        switch spot.kind {
        case let .circle(x, y, r):
            return CGPoint(x: (x + r) * artSize.width, y: y * artSize.height)
        case let .roundedRect(x, y, w, h, _, rotation):
            let center = CGPoint(x: x * artSize.width, y: y * artSize.height)
            let local = CGPoint(x: w / 2 * artSize.width, y: h / 2 * artSize.height)
            let radians = rotation * .pi / 180
            return CGPoint(
                x: center.x + local.x * cos(radians) - local.y * sin(radians),
                y: center.y + local.x * sin(radians) + local.y * cos(radians)
            )
        case let .polygon(points):
            let box = polygonBounds(points)
            return CGPoint(x: box.maxX * artSize.width, y: box.maxY * artSize.height)
        }
    }

    // MARK: - Editing

    private func moveGesture(for spot: ButtonHotspot, artSize: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 1, coordinateSpace: .named("artCanvas"))
            .onChanged { value in
                if dragOrigin == nil {
                    endEditing()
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
                    endEditing()
                    resizeOrigin = spot
                    selected = spot.button
                }
                guard let origin = resizeOrigin else { return }
                switch origin.kind {
                case let .circle(x, y, r):
                    let newRadius = max(0.002, r + value.translation.width / artSize.width)
                    updateSpot(ButtonHotspot(button: origin.button, kind: .circle(x: x, y: y, r: newRadius)))
                case let .roundedRect(x, y, w, h, corner, rotation):
                    let radians = rotation * .pi / 180
                    let localX = value.translation.width * cos(radians) + value.translation.height * sin(radians)
                    let localY = -value.translation.width * sin(radians) + value.translation.height * cos(radians)
                    let newWidth = max(0.004, w + 2 * localX / artSize.width)
                    let newHeight = max(0.004, h + 2 * localY / artSize.height)
                    updateSpot(ButtonHotspot(
                        button: origin.button,
                        kind: .roundedRect(x: x, y: y, w: newWidth, h: newHeight, corner: corner, rotation: rotation)
                    ))
                case let .polygon(points):
                    let box = polygonBounds(points)
                    let newWidth = max(0.004, box.width + 2 * value.translation.width / artSize.width)
                    let newHeight = max(0.004, box.height + 2 * value.translation.height / artSize.height)
                    updateSpot(ButtonHotspot(
                        button: origin.button,
                        kind: .polygon(points: scaledPolygon(points, width: newWidth, height: newHeight))
                    ))
                }
                syncSizeFields()
            }
            .onEnded { _ in resizeOrigin = nil }
    }

    private func moved(_ spot: ButtonHotspot, dx: CGFloat, dy: CGFloat) -> ButtonHotspot {
        switch spot.kind {
        case let .circle(x, y, r):
            return ButtonHotspot(
                button: spot.button,
                kind: .circle(x: min(max(x + dx, 0), 1), y: min(max(y + dy, 0), 1), r: r)
            )
        case let .roundedRect(x, y, w, h, corner, rotation):
            return ButtonHotspot(
                button: spot.button,
                kind: .roundedRect(
                    x: min(max(x + dx, 0), 1),
                    y: min(max(y + dy, 0), 1),
                    w: w,
                    h: h,
                    corner: corner,
                    rotation: rotation
                )
            )
        case let .polygon(points):
            let box = polygonBounds(points)
            let clampedDx = min(max(dx, -box.minX), 1 - box.maxX)
            let clampedDy = min(max(dy, -box.minY), 1 - box.maxY)
            return ButtonHotspot(
                button: spot.button,
                kind: .polygon(points: points.map { CGPoint(x: $0.x + clampedDx, y: $0.y + clampedDy) })
            )
        }
    }

    // MARK: - Keyboard nudging

    private func installKeyMonitor() {
        guard keyMonitor == nil else { return }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            let editingText = NSApp.keyWindow?.firstResponder is NSTextView
            if editingText {
                if event.keyCode == 36 || event.keyCode == 76 || event.keyCode == 53 {
                    endEditing()
                    return nil
                }
                if ![123, 124, 125, 126].contains(event.keyCode) {
                    return event
                }
            }
            guard flags.intersection([.command, .control, .option]).isEmpty else { return event }
            if editingText { endEditing() }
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
        case .xboxElite:
            if let index = eliteSpots.firstIndex(where: { $0.button == spot.button }) {
                eliteSpots[index] = spot
            }
        case .switchPro:
            if let index = switchSpots.firstIndex(where: { $0.button == spot.button }) {
                switchSpots[index] = spot
            }
        }
    }

    private func resetCurrentArt() {
        endEditing()
        switch art {
        case .dualSense:
            dualSpots = ControllerArt.dualSenseHotspots
        case .xbox:
            xboxSpots = ControllerArt.xsxHotspots
        case .xboxElite:
            eliteSpots = ControllerArt.eliteHotspots
        case .switchPro:
            switchSpots = ControllerArt.switchProHotspots
        }
        syncSizeFields()
        statusMessage = L10n.t("已恢复当前手柄的默认坐标", "Restored default coordinates for this controller")
    }

    // MARK: - Persistence

    private static func dto(for spot: ButtonHotspot) -> HotspotDTO {
        switch spot.kind {
        case let .circle(x, y, r):
            return HotspotDTO(
                button: spot.button.rawValue,
                kind: "circle",
                x: Double(x),
                y: Double(y),
                r: Double(r),
                w: nil,
                h: nil,
                corner: nil,
                rotation: nil,
                points: nil
            )
        case let .roundedRect(x, y, w, h, corner, rotation):
            return HotspotDTO(
                button: spot.button.rawValue,
                kind: "roundedRect",
                x: Double(x),
                y: Double(y),
                r: nil,
                w: Double(w),
                h: Double(h),
                corner: Double(corner),
                rotation: Double(rotation),
                points: nil
            )
        case let .polygon(points):
            return HotspotDTO(
                button: spot.button.rawValue,
                kind: "polygon",
                x: 0,
                y: 0,
                r: nil,
                w: nil,
                h: nil,
                corner: nil,
                rotation: nil,
                points: points.map { [Double($0.x), Double($0.y)] }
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
            return ButtonHotspot(
                button: button,
                kind: .roundedRect(
                    x: dto.x,
                    y: dto.y,
                    w: w,
                    h: h,
                    corner: dto.corner ?? 0.32,
                    rotation: dto.rotation ?? 0
                )
            )
        case "polygon":
            guard let raw = dto.points, raw.count >= 3 else { return nil }
            let points = raw.compactMap { pair -> CGPoint? in
                guard pair.count == 2 else { return nil }
                return CGPoint(x: pair[0], y: pair[1])
            }
            guard points.count == raw.count else { return nil }
            return ButtonHotspot(button: button, kind: .polygon(points: points))
        default:
            return nil
        }
    }

    private func save() {
        endEditing()
        let export = CalibrationExport(
            revision: Self.currentRevision,
            dualSense: dualSpots.map(Self.dto(for:)),
            xboxSeriesX: xboxSpots.map(Self.dto(for:)),
            xboxElite: eliteSpots.map(Self.dto(for:)),
            switchPro: switchSpots.map(Self.dto(for:))
        )
        do {
            let directory = saveURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(export)
            try data.write(to: saveURL, options: .atomic)
            statusMessage = L10n.t("已保存到 \(saveURL.path)", "Saved to \(saveURL.path)")
        } catch {
            statusMessage = L10n.t("保存失败：\(error.localizedDescription)", "Save failed: \(error.localizedDescription)")
        }
    }

    private func loadSaved() {
        guard let data = try? Data(contentsOf: saveURL),
              let export = try? JSONDecoder().decode(CalibrationExport.self, from: data)
        else { return }
        // Ignore legacy polygon data unless it was saved after rev 3 and the default is also a
        // polygon. Older files keep the freshly traced defaults; rounded-rect defaults ignore
        // the retired contour data entirely.
        func accept(_ saved: [HotspotDTO], over defaults: [ButtonHotspot]) -> [ButtonHotspot] {
            let loaded = saved.compactMap(Self.spot(from:))
            guard !loaded.isEmpty else { return defaults }
            var merged = defaults
            for spot in loaded {
                guard let index = merged.firstIndex(where: { $0.button == spot.button }) else { continue }
                if case let .polygon(savedPoints) = spot.kind {
                    guard case let .polygon(defaultPoints) = defaults[index].kind,
                          savedPoints.count == defaultPoints.count,
                          (export.revision ?? 0) >= 3
                    else { continue }
                } else if case .polygon = defaults[index].kind {
                    // A newly traced polygon replaces an older rounded-rectangle calibration for
                    // the same button.
                    continue
                }
                merged[index] = spot
            }
            return merged
        }
        let loadedDual = accept(export.dualSense, over: ControllerArt.dualSenseHotspots)
        let loadedXbox = accept(export.xboxSeriesX, over: ControllerArt.xsxHotspots)
        if !loadedDual.isEmpty { dualSpots = loadedDual }
        if !loadedXbox.isEmpty { xboxSpots = loadedXbox }
        if let savedElite = export.xboxElite, (export.revision ?? 0) >= 6 {
            let loadedElite = accept(savedElite, over: ControllerArt.eliteHotspots)
            if !loadedElite.isEmpty { eliteSpots = loadedElite }
        }
        if let savedSwitch = export.switchPro {
            let loadedSwitch = accept(savedSwitch, over: ControllerArt.switchProHotspots)
            if !loadedSwitch.isEmpty { switchSpots = loadedSwitch }
        }
        statusMessage = L10n.t("已载入上次保存的坐标", "Loaded previously saved coordinates")
    }
}
