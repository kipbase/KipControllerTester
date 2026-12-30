import AppKit
import SwiftUI

/// Static metadata shown in the About window and shared with the host app.
public enum KipControllerTesterInfo {
    public static let displayName = "KipControllerTester"
    public static let githubURL = URL(string: "https://github.com/kipbase/KipControllerTester")!
    public static let githubAddress = "github.com/kipbase/KipControllerTester"
    public static let licenseName = "AGPL-3.0"
    public static let copyright = "© 2026 Kipbase"

    /// Keep in sync with MARKETING_VERSION in project.yml; used when embedded in a host app
    /// (standalone runs read the version from the app bundle).
    static let fallbackVersion = "0.1.0"

    public static var version: String {
        if Bundle.main.bundleIdentifier == "com.kipbase.KipControllerTester",
           let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
           !version.isEmpty {
            return version
        }
        return fallbackVersion
    }
}

/// App icon bundled with the UI module so the About window works both standalone and embedded.
enum AppIconMark {
    static let image: NSImage? = {
        if let url = Bundle.module.url(forResource: "app-icon", withExtension: "png"),
           let image = NSImage(contentsOf: url) {
            return image
        }
        return nil
    }()
}

/// Compact macOS-style About panel: icon, name, version, description, GitHub link and license.
struct AboutView: View {
    private let settings = AppSettings.shared

    var body: some View {
        let _ = settings.language
        VStack(spacing: 0) {
            iconMark
                .padding(.top, 34)

            Text(KipControllerTesterInfo.displayName)
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(KipTheme.textPrimary)
                .padding(.top, 14)

            Text("\(L10n.t("版本", "Version")) \(KipControllerTesterInfo.version)")
                .font(.system(size: 12))
                .foregroundStyle(KipTheme.textSecondary)
                .padding(.top, 3)

            Text(L10n.t(
                "KipDeck 内置的手柄测试工具，支持 XBOX、PlayStation 与 Switch 手柄的按键、摇杆、扳机、震动和轮询率测试，也可以单独运行。",
                "The controller tester built for KipDeck. Test buttons, sticks, triggers, rumble, and polling rate on Xbox, PlayStation, and Switch controllers — it also runs as a standalone app."
            ))
                .font(.system(size: 12.5))
                .foregroundStyle(KipTheme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
                .padding(.horizontal, 4)

            Link(destination: KipControllerTesterInfo.githubURL) {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.system(size: 11.5, weight: .medium))
                    Text(KipControllerTesterInfo.githubAddress)
                        .font(.system(size: 12.5, weight: .medium))
                }
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
            .controlSize(.regular)
            .padding(.top, 18)
            .help(L10n.t("在 GitHub 上查看源代码", "View source on GitHub"))
            .accessibilityLabel(L10n.t("GitHub 仓库", "GitHub repository"))

            Spacer(minLength: 18)

            Rectangle()
                .fill(KipTheme.cardStroke)
                .frame(height: 1)
                .padding(.bottom, 12)

            VStack(spacing: 4) {
                Text("\(KipControllerTesterInfo.copyright) · \(L10n.t("基于 AGPL-3.0 许可证开源", "Open source under AGPL-3.0"))")
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textSecondary)

                Text(L10n.t(
                    "非官方工具，与 Microsoft、Sony、Nintendo 无关。",
                    "Unofficial tool. Not affiliated with Microsoft, Sony, or Nintendo."
                ))
                    .font(.system(size: 11))
                    .foregroundStyle(KipTheme.textTertiary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 18)
        .frame(width: 390)
        .frame(maxHeight: .infinity)
        .background(AppBackground())
        .background(AboutWindowBridge())
    }

    @ViewBuilder
    private var iconMark: some View {
        if let image = AppIconMark.image {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
                .frame(width: 116, height: 116)
                .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
                .accessibilityHidden(true)
        } else {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 64))
                .foregroundStyle(KipTheme.textTertiary)
                .frame(width: 116, height: 116)
        }
    }
}

private struct AboutWindowBridge: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { syncWindow(for: view) }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { syncWindow(for: nsView) }
    }

    private func syncWindow(for view: NSView) {
        guard let window = view.window else { return }
        window.title = L10n.t("关于 KipControllerTester", "About KipControllerTester")
        AppSettings.shared.applyAppearance()
    }
}

/// About panel opened by the info button in the main top bar (and the app menu item).
@MainActor
public final class AboutWindowController {
    public static let shared = AboutWindowController()

    private var window: NSWindow?

    private init() {}

    public func show() {
        if window == nil {
            let hosting = NSHostingView(rootView: AboutView())
            let panel = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 390, height: 448),
                styleMask: [.titled, .closable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            panel.title = L10n.t("关于 KipControllerTester", "About KipControllerTester")
            panel.titleVisibility = .hidden
            panel.titlebarAppearsTransparent = true
            panel.isMovableByWindowBackground = true
            panel.isReleasedWhenClosed = false
            panel.contentView = hosting
            panel.center()
            window = panel
        }
        AppSettings.shared.applyAppearance()
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
