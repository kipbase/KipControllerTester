# KipControllerTester — AI 协作规范

本文件约束在本仓库内工作的 AI Agent（包括豆包工作、Codex、Claude Code、Cursor 等）。

## 项目概况

- KipDeck 的内置手柄测试工具，做成可复用的 Swift Package + 独立 macOS App。
- 本仓库是**独立的 git 仓库**（`kipbase/KipControllerTester`），不与 KipDeck 同仓库、不要把源码放进 `/Users/kipbase/KipDeck`；嵌入 KipDeck 时由 KipDeck 以 Swift Package 依赖引用本仓库。
- Bundle ID：`com.kipbase.KipControllerTester`；显示名 `KipControllerTester`；macOS 26+ / arm64 / Swift 6；UI 为沉稳的 Liquid Glass 风格（支持明亮 / 暗黑 / 跟随系统，已定稿，不用整体调整）。
- 支持 Xbox、PlayStation（DualSense）、Switch Pro 三类手柄；已通过能力探测优雅降级，未知手柄走通用兜底。

## 目录结构

- `Package.swift`：Swift Package，产品 `KipControllerTesterCore`、`KipControllerTesterUI`（模块名带完整前缀，避免嵌入 KipDeck 时 `Core`/`UI` 这种通用模块名冲突）。
  - `Sources/KipControllerTesterCore/`：GameController 输入采集、采样、诊断模型；不依赖 SwiftUI。
  - `Sources/KipControllerTesterUI/`：Liquid Glass SwiftUI 测试界面（独立浏览视图、可嵌入单设备面板、设置 / 关于窗口），只依赖 Core 抽象出的输入提供者。
- `App/Sources/`：独立 macOS App 薄壳入口（`KipControllerTesterApp.swift`）。
- `project.yml`：XcodeGen 工程定义（目标 `KipControllerTester`，Bundle ID `com.kipbase.KipControllerTester`，菜单栏 App 以外无其他 target）。
- `Resources/Assets.xcassets`（独立 App 的 AppIcon 图标集）、`Sources/KipControllerTesterUI/Resources/`（手柄图片与关于窗口用 `app-icon.png`，通过 `Bundle.module` 加载）、`scripts/build.sh`（输出 `dist/KipControllerTester.app`，不压缩 zip）、`scripts/probe-controller.swift`（实机探针，打印 GameController 原始字段）。
- `docs/design/ui-mockup-calm.png`：新版「大气沉稳」设计基准（用户已认可，旧的高饱和霓虹设计稿作废）。
- `docs/images/screenshot-main.png`：README 使用的主界面截图（无手柄 mock 模式）。
- `docs/xbox-controller-test-scope.md`：XBOX 第一期可测试范围 / 震动能力 / 型号识别调研结论。
- `docs/roadmap-v1.md`：第一版开发流程与当前进度。
- `CHANGELOG.md`：版本更新记录（Keep a Changelog 格式），发版前补当前版本条目。

## 常用命令

```bash
swift test                    # Core 单元测试
./scripts/build.sh            # Release 构建 + 签名 → dist/KipControllerTester.app
swift scripts/probe-controller.swift   # 连上手柄后打印 vendorName / supportedLocalities / 电量等原始字段
```

## KipDeck 接入兼容性（硬性要求，所有功能都必须考虑）

这个项目的每一层设计都要保证既能独立 App 运行，也能被 KipDeck 直接引用嵌入；写新功能前先过一遍这一节：

- **输入所有者唯一**：独立 App 用自带的 `GameControllerInputProvider` 接管 `GCController.valueChangedHandler`；嵌入 KipDeck 时必须通过 `ControllerInputProvider` 适配 KipDeck 现有的 `ControllerHub` / `GamepadStateReading`，**不能**两边同时抢 `valueChangedHandler`。
- **不需要做“暂停串流输入 / 暂停游戏震动”的逻辑**：KipDeck 在串流期间会用遮罩层覆盖整个主窗口，用户无法在主界面操作；KipDeck 设置的手柄列表也不保留单独的“测试振动”按钮，统一通过一个按钮打开独立的 tester 窗口。因此测试窗口在嵌入模式下可以正常读取输入和测试震动，不要额外加 gating / 暂停代码。
- **UI 与输入解耦**：`KipControllerTesterUI` 只能依赖 `KipControllerTesterCore` 的抽象（`ControllerInputProvider` 及数据模型），不能直接用 `GCController.current`、不能假设存在某个全局单例；所有视图/窗口通过注入 provider 创建，KipDeck 传入自己的适配 provider，独立 App 传入 GameController provider。
- **资源与身份不自带 App 假设**：资源用 `Bundle.module`（不要用 `Bundle.main`），不依赖独立 App 的 Info.plist、AppDelegate、bundle id 或 app icon；嵌入时由宿主窗口托管生命周期。
- **能力可能不完整**：KipDeck 的 `ControllerHub` / `GamepadStateReading` 目前只读标准按键/摇杆/扳机，没有 Share 与背键；provider 协议与 UI 必须按 `ControllerDeviceInfo` 能力标记优雅降级（没上报的按键/震动能力不显示或禁用），不能因为宿主 provider 不提供某个能力就崩或显示错误。
- **公开入口清晰稳定**：对外暴露一个公开的 SwiftUI 根视图（以及后续的窗口/面板入口）和公开的 provider 协议；新增公开类型注意命名避免与 KipDeck 冲突（模块名已带 `KipControllerTester` 前缀）。
- **不引入冲突依赖**：纯 Swift，不引入 C 依赖 / 桥接头文件 / 与 KipDeck 重复的第三方包；平台与并发设置与 KipDeck 保持一致（macOS 26+、arm64、Swift 6）。
- **Mock provider 内置**：Core/UI 要自带 mock 输入提供者，既用于独立 App 的预览模式，也方便 KipDeck 嵌入和 UI 开发不依赖真机。
- **集成改动在 KipDeck 仓库做**：本仓库不修改 `/Users/kipbase/KipDeck` 的源码；接入时在 KipDeck 以 Swift Package 依赖引用本仓库并写适配器。

## 已知手柄协议与扩展按键事实

- 标准 XBOX、PlayStation、Switch 手柄可通过 Apple GameController 读取。
- KipDeck 的 `GamepadStateReading` 目前只读标准按键/摇杆/扳机，还没有读 Elite 背键或 `buttonShare`。
- `GCXboxGamepad` 在 macOS 11+ 提供 `paddleButton1...4`，macOS 12+ 提供 `buttonShare`；Apple 文档说明四颗 Elite 背键只在默认 mapping profile 下可直接寻址。
- 第三方私有 HID 协议的背键不一定能通过 GameController 读到。
- macOS 会把 `buttonShare` 保留为截图/录屏手势；接管时可能需要 `preferredSystemGestureState = .disabled`。
- 用户目前有 iXSX 手柄（带 Share 键），没有 Xbox Elite 真机；Elite P1–P4 先用 mock/诊断覆盖，待真机验证。

## 待验证问题：第三方 NS 模式手柄的映射与体感（2027-01-01 记录）

- 现象 1（朋友的魔派赤兔 2 Lite，模式开关 NS 档、蓝牙连 Mac）：Tester 把它显示为 NS Pro，但按物理 A（右侧）会点亮手柄图下方的 B，X/Y 同样对调；陀螺仪测不出来。
- 现象 2（用户的山寨 NS Pro，名字同样是 “Pro Controller”）：Tester 里 XYAB 同样相反，但陀螺仪正常（GameController 给出了可用的 motion 数据）。
- 用户的（正版）Switch Pro 在同一台 Mac 上 ABXY 显示正确——原生设备与现有 `.switch` 位置假设一致（待用探针确认两者 VID/PID 与按物理 A 时触发的 GC 按钮）。
- 第三方手柄陀螺仪机制（据 nxnative 文档，seedds/nxnative）：macOS GameController 对 Switch Pro 兼容手柄（`057E:2009`，如 8BitDo、GameSir Nova、Xtreme XTRE041）会出现 “advertises motion but sends zeroes”——`GCMotion` 暴露但加速度/旋转速率全 0，而底层 HID `0x30` 报告里其实有真实 IMU；nxnative 用 `IOHIDManager` 非独占监听 `057E:2009` 的 `0x30` 报告自己解码来绕过（也有克隆手柄在 GameController 下摇杆恒 0 的记录）。nxnative 打包的 Switch 移植游戏里陀螺仪能用，就是走了这条自己读 HID 的路。
- 结论：ABXY 反不是单个手柄故障，而是第三方 NS 模式手柄的共性问题（Tester 按物理位置显示，而这些手柄在 macOS 下按印字/字母顺序映射）；陀螺仪测不测得到则取决于该设备是否提供可用的非零 `GCMotion`（魔派属全 0 一类，需自读 HID `0x30`；山寨那颗给了正常数据，所以能显示）。
- 下一步：给 `scripts/probe-controller.swift` 增加 HID VID/PID、`productCategory`、`controller.motion` / `motion.hasRotationRate`、按物理 A 时触发的 GC 按钮打印，分别用正版 Switch Pro、山寨 NS Pro、魔派各跑一遍，再定 Tester 修复方案（第三方 NS 模式的按键映射处理；魔派体感若要测需评估直接读 HID `0x30`）。
- 用户确认后再改产品代码。

## UI 规范

- 以 `docs/design/ui-mockup-calm.png` 为准：深石墨灰低饱和背景、克制的毛玻璃卡片 + 极细描边、选中态用柔和中性高亮，不要高饱和极光、霓虹外发光、荧光边框或发光手柄主图（用户明确否定过「炫酷过头」）。明亮 / 暗黑模式都要适配。
- 布局沿用：已连接设备卡片列表（不是平台固定页签）+ 手柄正视图 + 摇杆/扳机/震动测试卡片 + 底部轮询率/按键/电量。
- 颜色集中在 `Sources/KipControllerTesterUI/Theme.swift`，不要在视图里写死颜色；优先原生 SwiftUI 控件（Liquid Glass `.glassEffect` / `.glass` 按钮），不要给原生控件硬设固定宽度导致右侧对不齐；README 中英文同步维护。

## XBOX 范围提醒

- 详细结论见 `docs/xbox-controller-test-scope.md`。核心原则：震动能力按 `controller.haptics.supportedLocalities` 探测（含 `leftHandle`/`rightHandle`/`leftTrigger`/`rightTrigger` 才显示对应按钮，否则退回整体震动或不显示扳机震动）；型号按 `GCXboxGamepad` 是否有 `paddleButton1...4` / `buttonShare` 推断；不要依赖 `vendorName` / VID/PID。
- 实现 XBOX 输入时先跑 `scripts/probe-controller.swift` 验证真机字段。

## 协作偏好

- 每完成一个相关功能模块就自动整理并 `git commit` 到本地，不要自动 `git push`（用户反馈 git 操作慢；等用户明确要求推送或发版时再 push），不要积攒大量未提交改动。
- 发版/打标签流程复用 KipDeck 习惯：先询问 major / minor / patch 版本再打 `vX.Y.Z` tag；版本号在 `project.yml` 的 `MARKETING_VERSION`，并同步 `CHANGELOG.md` 与 `AboutView.swift` 里的 `fallbackVersion`。
- 修改后简述改了什么即可，默认不贴代码 diff，除非用户要求。
- 涉及删除、清理系统或用户文件的操作，先列出清单让用户确认。
- 许可证：AGPL-3.0（与 KipDeck 一致）。
