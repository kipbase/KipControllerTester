# KipControllerTester — AI 协作规范

本文件约束在本仓库内工作的 AI Agent（包括豆包工作、Codex、Claude Code、Cursor 等）。

## 项目概况

- KipDeck 的内置手柄测试工具，做成可复用的 Swift Package + 独立 macOS App。
- 本仓库是**独立的 git 仓库**（`kipbase/KipControllerTester`），不与 KipDeck 同仓库、不要把源码放进 `/Users/kipbase/KipDeck`；嵌入 KipDeck 时由 KipDeck 以 Swift Package 依赖引用本仓库。
- Bundle ID：`com.kipbase.KipControllerTester`；显示名 `KipControllerTester`；macOS 26+ / arm64 / Swift 6；UI 为深色 Liquid Glass 设计（已锁定，不用调整）。
- 支持 XBOX、PlayStation、Switch 三类手柄；第二阶段扩展 Elite P1–P4、Share、DualSense Edge 背键。

## 目录结构

- `Package.swift`：Swift Package，产品 `KipControllerTesterCore`、`KipControllerTesterUI`（模块名带完整前缀，避免嵌入 KipDeck 时 `Core`/`UI` 这种通用模块名冲突）。
  - `Sources/KipControllerTesterCore/`：GameController 输入采集、采样、诊断模型；不依赖 SwiftUI。已先落数据模型与 `ControllerInputProvider` 协议。
  - `Sources/KipControllerTesterUI/`：刚定稿的沉稳版深色 Liquid Glass SwiftUI 测试界面，只依赖 Core 抽象出的输入提供者（当前是占位根视图 + `Theme.swift`）。
- `App/Sources/`：独立 macOS App 薄壳入口（`KipControllerTesterApp.swift`）。
- `project.yml`：XcodeGen 工程定义（目标 `KipControllerTester`，Bundle ID `com.kipbase.KipControllerTester`，菜单栏 App 以外无其他 target）。
- `Resources/Assets.xcassets`、`scripts/build.sh`（输出 `dist/KipControllerTester.app`，不压缩 zip）、`scripts/probe-controller.swift`（实机探针，打印 GameController 原始字段）。
- `docs/design/ui-mockup-calm.png`：新版「大气沉稳」设计基准（用户已认可，旧的高饱和霓虹设计稿作废）。
- `docs/xbox-controller-test-scope.md`：XBOX 第一期可测试范围 / 震动能力 / 型号识别调研结论。

## 常用命令

```bash
swift test                    # Core 单元测试
./scripts/build.sh            # Release 构建 + 签名 → dist/KipControllerTester.app
swift scripts/probe-controller.swift   # 连上手柄后打印 vendorName / supportedLocalities / 电量等原始字段
```

## 关键约束：避免多个输入所有者

- 独立 App：使用自己的 `GameControllerInputProvider` 接管 `GCController.valueChangedHandler`。
- 嵌入 KipDeck：必须通过 `ControllerInputProvider` 适配 KipDeck 现有的 `ControllerHub` / `GamepadStateReading`，**不能**两边同时抢 `valueChangedHandler`。
- 嵌入串流时，测试界面要暂停向主机发送按键并暂停游戏震动，避免测试按键同时控制游戏或与游戏抢震动控制权。

## 已知手柄协议与扩展按键事实

- 标准 XBOX、PlayStation、Switch 手柄可通过 Apple GameController 读取。
- KipDeck 的 `GamepadStateReading` 目前只读标准按键/摇杆/扳机，还没有读 Elite 背键或 `buttonShare`。
- `GCXboxGamepad` 在 macOS 11+ 提供 `paddleButton1...4`，macOS 12+ 提供 `buttonShare`；Apple 文档说明四颗 Elite 背键只在默认 mapping profile 下可直接寻址。
- 第三方私有 HID 协议的背键不一定能通过 GameController 读到。
- macOS 会把 `buttonShare` 保留为截图/录屏手势；接管时可能需要 `preferredSystemGestureState = .disabled`。
- 用户目前有 iXSX 手柄（带 Share 键），没有 Xbox Elite 真机；Elite P1–P4 先用 mock/诊断覆盖，待真机验证。

## UI 规范

- 以 `docs/design/ui-mockup-calm.png` 为准：深石墨灰低饱和背景、克制的深色毛玻璃卡片 + 极细描边、选中态用柔和中性高亮，不要高饱和极光、霓虹外发光、荧光边框或发光手柄主图（用户明确否定过「炫酷过头」）。
- 布局沿用：三平台标签页（XBOX / PlayStation / Switch，当前只做 XBOX 能力）+ 手柄正视图 + 摇杆/扳机/震动测试卡片 + 底部轮询率/按键/电量。
- 颜色集中在 `Sources/KipControllerTesterUI/Theme.swift`，不要在视图里写死颜色。
- 优先原生 SwiftUI 控件；README 中英文同步维护。

## XBOX 范围提醒

- 详细结论见 `docs/xbox-controller-test-scope.md`。核心原则：震动能力按 `controller.haptics.supportedLocalities` 探测（含 `leftHandle`/`rightHandle`/`leftTrigger`/`rightTrigger` 才显示对应按钮，否则退回整体震动或不显示扳机震动）；型号按 `GCXboxGamepad` 是否有 `paddleButton1...4` / `buttonShare` 推断；不要依赖 `vendorName` / VID/PID。
- 实现 XBOX 输入时先跑 `scripts/probe-controller.swift` 验证真机字段。

## 协作偏好

- 每完成一个相关功能模块就自动整理并 `git commit`，同时 `git push` 到 GitHub `kipbase/KipControllerTester`，不要积攒大量未提交改动。
- 发版/打标签流程复用 KipDeck 习惯：先询问 major / minor / patch 版本再打 tag。
- 修改后简述改了什么即可，默认不贴代码 diff，除非用户要求。
- 涉及删除、清理系统或用户文件的操作，先列出清单让用户确认。
- 许可证：AGPL-3.0（与 KipDeck 一致）。
