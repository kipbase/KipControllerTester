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

## macOS Switch Pro 面键映射与第三方手柄体感（2027-01-01 实测并修复）

- 探针实测（`swift scripts/probe-controller.swift [秒数]`，脚本里需 `GCController.shouldMonitorBackgroundEvents = true` 才能枚举到蓝牙手柄）：
  - 正版 Switch Pro：`productCategory = Switch Pro Controller`、profile `_GCNintendoSwitchGamepad`；按物理 A → `buttonA`、B → `buttonB`、X → `buttonX`、Y → `buttonY`（**按印字映射，不是按位置**）；`motion` 有真实读数。
  - 山寨 NS Pro：HID `057E:2006`（正版为 `057E:2009`）、同样 `Switch Pro Controller` / `_GCNintendoSwitchGamepad`；面键同样按印字映射；`motion` 正常。
- 因此 Tester 的 `.switch` 逻辑原先按物理位置理解 `buttonA/B/X/Y` 是错的（会把 A/B、X/Y 显示成对调）。修复：`GameControllerInputProvider.logicalFaceButton(for:brand:)` 对 `.switch` 交换 A/B、X/Y；`snapshot(from:controller:brand:...)` 增加 `brand` 参数；单测 `switchFaceButtonsFollowPrintedLetters`。
- 陀螺仪双源回退（`SwitchProHIDMotion.swift` + `GameControllerInputProvider`）：macOS 可能让 `GCMotion` 暴露且 `hasRotationRate = true` 但数值全 0（nxnative 文档 “Switch Pro Controller advertises motion but sends zeroes”），朋友的魔派赤兔 2 Lite 即此类。实现参照 nxnative：
  - `GCMotion` 活性检查：记录第一帧旋转速率，任一分量发生变化才标记为 live；live 后一直优先用 `GCMotion`（仅加速度变化不算）。
  - `IOHIDManager` 以非独占、仅匹配 `057E:2009` 的方式监听 `0x30` 报告（≥49 字节），匹配回调中跳过 `GCSyntheticDevice` 合成设备（与 nxnative 一致），自行解码最后一帧 IMU（3 帧 × 6 个 little-endian int16，accel `1/4096 G`、gyro `0.070 deg/s/count`，换算到 Switch 坐标系）；全 0 块丢弃，重复计数器跳过；样本 300ms 过期，设备在线窗口 1s。
  - 仅当「恰好 1 个 `.switch` 控制器 + 恰好 1 个在线 HID 设备」时配对（不猜多设备）；`GCMotion` 未 live 且有新鲜 HID 样本时覆盖 snapshot 的 gyro/accel，HID 样本回调会主动触发一次 snapshot 更新。
  - 单测：`Tests/KipControllerTesterCoreTests/SwitchProMotionTests.swift`（解码、全 0 丢弃、错误报告 ID/短报告）。
  - 2027-01-01 实机验证：临时强制只走 HID `0x30`（忽略 GCMotion）时，用户手里的正版（057E:2009）与山寨（057E:2006）NS Pro 均能读出 `0x30` 数据，确认被动 HID 旁听链路可用；调试开关已回退，正式逻辑仍为 GC 优先、HID 仅 057E:2009 回退。
- 注意：KipDeck 嵌入 Tester 走 `ControllerHubInputProvider`（`GamepadButton` → `ControllerButton` 1:1 映射），目前没有对 `.switch` 做 A/B、X/Y 交换；若内嵌窗口也测 Switch 手柄可能同样对调。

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
