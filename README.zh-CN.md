# KipControllerTester

[English](README.md) | 简体中文

<img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="128" alt="KipControllerTester 图标">

一个原生 macOS 手柄测试工具，支持 Xbox（含 Xbox Elite 1 代 / 2 代）、PlayStation、Nintendo Switch 三类手柄。除独立 App 外，
还以可复用的 Swift Package（`KipControllerTesterCore` + `KipControllerTesterUI`）形式提供，
可作为内置手柄测试窗口嵌入 KipDeck。

> KipControllerTester 是非官方工具，与 Microsoft、Sony、Nintendo 无关。它通过 Apple 的
> GameController 框架读取手柄输入，只能展示 macOS 为各手柄暴露的能力；缺失的能力会自动降级，不会显示错误。

## 界面截图

![KipControllerTester 主界面](docs/images/screenshot-zh-CN.png)

## 功能

- **已连接手柄**：列出当前通过蓝牙或 USB 连接的手柄，显示型号图、连接方式和电量；没有设备时显示空状态提示。
- **按键测试**：手柄正视图实时高亮按下的按键，提供 5 种高亮配色；Switch Pro 手柄的面键按印字对应。Xbox Elite 1 代 / 2 代使用专属手柄图，带校准后的 LB / RB 轮廓，并在手柄两侧显示 P1–P4 四个背键。
- **Home 键**：Xbox / PS / Home 键由测试工具接管，不再触发 macOS 系统手势；若系统仍占用 Home 键，测试面板会显示引导卡片，并可一键打开“系统设置 → 游戏控制器 → 主屏幕按钮覆盖”将其加入（macOS 27+）。
- **摇杆**：显示左右摇杆原始位置（-1.00 ~ +1.00）和按下状态。
- **扳机**：Xbox LT / RT 与 PlayStation L2 / R2 显示模拟行程，Switch 显示 ZL / ZR 数字按下状态；DualSense 支持 L2 / R2 自适应扳机阻力效果。
- **额外按键**：当手柄暴露标准布局之外的按键（背键、额外肩键、厂商自定义/可编程按键等）时，右侧会以中性的 `B1`、`B2` … 四列网格显示；不猜测具体位置，被固件映射成已有标准按键的背键无法区分。官方 Xbox Elite 的四个背键显示在专属手柄图两侧，不会重复出现在额外按键栏。
- **震动测试**：只提供手柄实际暴露的震动位置（整体、左 / 右握柄马达、左 / 右扳机马达）。
- **体感**：DualSense 与 Switch Pro 手柄的陀螺仪和加速度计；当 Switch Pro 手柄的 GameController 体感读数始终为 0（部分第三方 NS 模式手柄）时，会以只读方式旁听系统驱动已接收的 HID `0x30` 报告并解码其中的 IMU 数据作为回退，不向手柄发送任何命令。
- **PlayStation 扩展**：DualSense 触摸板与灯条颜色。
- **诊断信息**：底部状态栏显示轮询率、已按按键数和电量。
- **界面**：沉稳的 Liquid Glass 风格，支持明亮 / 暗黑 / 跟随系统外观与简体中文 / English，并提供设置和关于窗口。

## 系统要求

- macOS 26 及以上
- Apple Silicon（arm64）

> 构建需要 Xcode 27（Swift 6）和 [XcodeGen](https://github.com/yonaskolb/XcodeGen)。

## 下载安装

从 [GitHub Releases](https://github.com/kipbase/KipControllerTester/releases) 下载最新 DMG，打开后把 KipControllerTester 拖进 Applications 即可。

应用使用 ad-hoc 签名，尚未使用 Apple Developer ID 公证。首次打开时 macOS 会拦截：请前往 **系统设置 → 隐私与安全性**，拉到下方点击 **仍要打开**。每次安装或更新只需操作一次。

每次推送 `v*` 标签后，GitHub Actions 会自动运行测试、构建并打包 DMG 到对应的 GitHub Release。

## 从源码构建

```bash
git clone https://github.com/kipbase/KipControllerTester.git
cd KipControllerTester
brew install xcodegen
swift test                       # Core 单元测试
./scripts/build.sh               # Release 构建 + 签名 → dist/KipControllerTester.app
open dist/KipControllerTester.app
```

`scripts/build.sh` 会用 `xcodegen generate` 重新生成 Xcode 工程，构建 Release 配置，把 App 拷贝到
`dist/KipControllerTester.app`，并在本机存在签名证书时自动签名（否则退回 ad-hoc 签名）。

## 使用说明

通过蓝牙或 USB 连接手柄后，它会自动出现在设备列表中；选中即可开始测试。各测试卡片只会提供当前手柄
实际报告的能力，Xbox、DualSense、Switch Pro 手柄各自显示对应的测试项。

需要查看 macOS 为已连接手柄暴露的原始字段时，可以运行：

```bash
swift scripts/probe-controller.swift
```

### 无手柄预览

```bash
open -n dist/KipControllerTester.app --env KIPCONTROLLERTESTER_MOCK_UI=1
```

`KIPCONTROLLERTESTER_MOCK_UI` 支持 `1`（Xbox）、`dualsense`、`switch`、`extra`（带额外按键的 Xbox）、`elite`（带四个背键的 Xbox Elite 2 代 Mock）、`many`（七个 Mock 手柄，混合有/无额外按键）、`both`（Xbox + DualSense）、
`triple`（三款全部），以及 `-all` / `-animated` 后缀（按下全部按键，便于截图或演示）。
`KIPCONTROLLERTESTER_OPEN_SETTINGS=1`、`KIPCONTROLLERTESTER_OPEN_ABOUT=1` 可在启动时直接打开设置 / 关于窗口；
`KIPCONTROLLERTESTER_CALIBRATE=1` 打开热区校准工具（`=elite` 打开 Xbox Elite 校准）。

## 项目结构

- `KipControllerTesterCore` — 手柄输入模型、GameController 与 Mock 输入提供者、轮询率统计，以及 `ControllerInputProvider` 抽象，不依赖 SwiftUI。
- `KipControllerTesterUI` — Liquid Glass 测试界面（独立浏览视图与可嵌入的单设备测试面板）、`Theme.swift` 中的主题色，以及通过 `Bundle.module` 加载的手柄图片与应用图标。
- `App/` + `project.yml` — 独立的 macOS App 薄壳（XcodeGen），Bundle ID `com.kipbase.KipControllerTester`。
- `Resources/Assets.xcassets` — 独立 App 使用的 App 图标集。

### 嵌入 KipDeck

- 把 KipDeck 的 `ControllerHub` / `GamepadStateReading` 适配为 `ControllerInputProvider` 并传给公开视图，保证只有一方接管 `GCController.valueChangedHandler`。
- `KipControllerTesterPanelView(provider:deviceID:)` 渲染单个设备的测试面板（不含浏览外壳），是 KipDeck 测试窗口的推荐入口；独立 App 使用 `KipControllerTesterBrowserView(provider:)`。

## 许可证

AGPL-3.0，见 [LICENSE](LICENSE)。
