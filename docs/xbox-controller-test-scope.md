# XBOX 手柄测试范围调研（第一期）

调研日期：2026-12-30 · 状态：结论已梳理，尚未开始实现

## 结论摘要

- 标准 XBOX 手柄可以通过 Apple GameController 读取，第一期可测：**全部标准按键、Share / Elite 背键（按能力显示）、左右摇杆、LT/RT 模拟量、采样率（轮询率）、电量、震动**。
- **左马达 / 右马达独立震动**：系统能力上支持按执行器位置（`GCHapticsLocality.leftHandle` / `.rightHandle`）分别建引擎，但是否真的独立取决于手柄在运行时上报的 `controller.haptics.supportedLocalities`；不支持时只能退回 `.default` 整体震动。KipDeck 现有的 `RumblePlayer` 用的就是这套逻辑。
- **扳机震动（Xbox Impulse Trigger）**：系统有 `.leftTrigger` / `.rightTrigger` 两个 locality，但同样只在 `supportedLocalities` 包含它们时才可用；GameController 没有 XBOX 专用的扳机震动 API（自适应扳机是 DualSense 专属的另一套 API）。目前没有可靠资料证明 macOS 把 XBOX 手柄的扳机马达暴露给了 GameController，所以按**能力探测**设计：支持才显示 LT/RT 震动按钮，不支持就明确标注不可测，待真机确认。
- **有线 USB 限制**：社区反馈（SDL，macOS Tahoe 26.1）XBOX Series 手柄走 USB 时系统只识别成 `Controller` 且 **GameController 震动不可用**；蓝牙连接正常。测试界面需要针对“震动不可用”给出提示，不承诺 USB 震动。
- **型号识别**：GameController 不对外提供 VID/PID，只能按 `productCategory` + `GCXboxGamepad` 暴露的能力推断：**有背键（`paddleButton1...4`）= Elite；无背键有 `buttonShare` = Xbox Series X|S（1914）；两者都没有 = Xbox One / One S（1708 等老款）**。这与 SDL 在 macOS 上的推断方式一致。

## 1. 可测项目（GameController 能读到的数据）

| 测试项 | 数据来源 / API | 说明 |
|---|---|---|
| 标准按键 | `GCExtendedGamepad`：`buttonA/B/X/Y`、`leftShoulder/rightShoulder`、`buttonOptions`(View)、`buttonMenu`(Menu)、`buttonHome`(Xbox 键)、`left/rightThumbstickButton`(L3/R3)、`dpad` 四方向 | `buttonHome` KipDeck 已在读取，预期可用（待真机确认） |
| Share 键 | `GCXboxGamepad.buttonShare`（macOS 12+） | 系统默认把 Share 保留为截图/录屏手势；要接管需设 `preferredSystemGestureState = .disabled` |
| Elite 背键 P1–P4 | `GCXboxGamepad.paddleButton1...4`（macOS 11+） | 仅默认配置（配置灯熄灭）下是独立按键；配置 1–3 会变成所映射按键的复制；手柄配置灯状态 Mac 读不到 |
| 左右摇杆 | `leftThumbstick` / `rightThumbstick` 的 x、y，范围 -1...1 | 可做 2D 轨迹盘 + 数值显示；没有原始 ADC 精度可读 |
| LT / RT 扳机 | `leftTrigger.value` / `rightTrigger.value`，0...1 | 模拟量百分比；XBOX 扳机带硬件行程 |
| 采样率（轮询率） | `valueChangedHandler` 回调时间戳 → `PollingRateTracker` | **只在有输入变化时才有回调**，静止时没有事件；需要提示用户转动摇杆/连按按键来测“持续输入时的采样率” |
| 电量 | `GCController.battery`：`batteryLevel`(0...1)、`batteryState` | 蓝牙下 KipDeck 已能读到 `batteryLevel`；USB 下可能为 nil 或状态未知 |
| 连接方式（蓝牙 / USB） | GameController **没有直接字段** | 只能启发式推断：如 USB 时 `vendorName` 可能退化为 `Controller`、充电状态等；更可靠的做法是用 IOKit 查对应 HID 设备的 `Transport`（待验证，首期可先显示“蓝牙 / 未知”） |
| 震动 | `controller.haptics.supportedLocalities` + `createEngine(withLocality:)` + Core Haptics 的 `CHHapticEngine` | 见第 2 节 |

XBOX 手柄没有的项：触控板、体感（不纳入 XBOX 测试范围）。

## 2. 震动专项

### 2.1 API 事实

- `GCDeviceHaptics.supportedLocalities` 返回设备上真正存在的执行器位置（macOS 11+ 可用）。
- `GCHapticsLocality` 可选位置：`.default`、`.all`（系统保证一定支持）、`.handles`、`.leftHandle`、`.rightHandle`、`.triggers`、`.leftTrigger`、`.rightTrigger`。
- 用某个 locality 调 `createEngine(withLocality:)` 得到 `CHHapticEngine`，再播放 `CHHapticEvent(.hapticContinuous)`（`hapticIntensity` 0...1 + `hapticSharpness`）即可控制强度和手感；时长由 pattern 的 `duration` 控制。
- 注意：`CHHapticEngine.capabilitiesForHardware().supportsHaptics` 说的是**这台电脑本身**能不能震动，不代表手柄支持；判断手柄要用 `supportedLocalities`。

### 2.2 左 / 右马达能否独立震动

- **能独立的前提**是 `supportedLocalities` 里同时有 `.leftHandle` 和 `.rightHandle`，此时可以分别建引擎，做「左马达 / 右马达」两个独立按钮和强度测试。
- 如果没有，只能拿 `.default` 或 `.all` 做整体震动，界面应如实显示“该手柄在 macOS 未暴露独立握柄马达”。
- KipDeck 的 `RumblePlayer` 已经按 `[.leftHandle, .rightHandle, .leftTrigger, .rightTrigger]` 里有哪个就建哪个引擎、否则回退 `.default` 的方式实现，可以继续沿用同一套策略。

### 2.3 扳机震动能否测试

- 硬件上 Xbox One / Series / Elite 手柄确有 LT/RT 脉冲扳机马达。
- macOS 侧唯一入口是 `.leftTrigger` / `.rightTrigger` locality；GameController 没有给 XBOX 暴露单独的扳机震动 API。
- 判断标准同样看 `supportedLocalities` 是否包含 `.leftTrigger` / `.rightTrigger`（Mozilla 在 macOS 上实现 `trigger-rumble` 也是按这个判断的）。
- 结论：**设计成能力驱动**——支持就出现 LT/RT 扳机震动测试按钮；不支持就隐藏或在震动卡片里写明“系统未暴露扳机马达”。**待真机读取 `supportedLocalities` 最终确认**。

### 2.4 已知限制

- 有线 USB 的 XBOX 手柄在 macOS 上 GameController 不支持震动（社区在 macOS Tahoe 26.1 上确认），蓝牙正常。
- 嵌入 KipDeck 时不需要做“暂停串流输入 / 暂停游戏震动”的逻辑：KipDeck 串流期间会用遮罩层覆盖整个主窗口禁止操作，KipDeck 设置里的手柄列表也不保留单独的“测试振动”按钮，统一通过一个按钮打开 tester 窗口（详见 `AGENTS.md` 的接入兼容性一节）。
- 震动只做“按住/短按固定时长 + 强度”这类测试，不做波形编辑器。

## 3. 型号识别

### 3.1 识别条件（按 `GCXboxGamepad` 运行时能力）

| 运行时条件 | 推断型号 | 按键特征 | 备注 |
|---|---|---|---|
| `paddleButton1...4 != nil` 且 `buttonShare != nil` | Xbox Elite 系列 2 / Elite 2 Core（第三方带背键+Share 手柄也会落在这里） | 标准键 + P1–P4 + Share | 需默认配置；无真机，先用 mock |
| `paddleButton1...4 != nil` 且 `buttonShare == nil` | Xbox Elite 系列 1（第三方带背键手柄同） | 标准键 + P1–P4 | 同上 |
| 无背键 且 `buttonShare != nil` | Xbox Series X\|S 手柄（型号 1914） | 标准键 + Share | 用户现有带 Share 的手柄应属此类 |
| 无背键 且 `buttonShare == nil` | Xbox One / Xbox One S（1698 / 1708 等老款） | 标准键，无 Share、无背键 | 最早的 Xbox One 手柄仅支持 USB |
| 非 `GCXboxGamepad` / `productCategory != GCProductCategoryXboxOne` | 其他 / 通用 HID 手柄 | 按实际 `extendedGamepad` 能力 | 只在 XBOX 标签页里展示 Xbox 手柄 |

### 3.2 识别时的注意事项

- `controller.vendorName` 只是展示用：可能为 nil、不保证唯一；“`Xbox Wireless Controller`”是常见蓝牙名称，USB 有线时甚至可能变成“`Controller`”。不能作为型号判据。
- `controller.productCategory`：Xbox 家族是 `GCProductCategoryXboxOne`（macOS 12+），只能说明是 Xbox 系，不细分代际。
- **GameController 不提供 VID/PID**（SDL/Godot 社区已确认 Apple 没有暴露），所以不要依赖 `045E:...` 这类 USB ID 来识别；它们只在用 IOKit HID 查连接方式时作参考（Microsoft 厂商 ID 0x045E；1708 蓝牙 02FD/0B20；1914 蓝牙 0B13、USB 0B12）。
- 第三方“Xbox 兼容手柄”（例如用户提到的 iXSX）会按它真实暴露的能力归类，界面优先显示读取到的 `vendorName`，型号名用推断档位即可，不硬编型号。
- 处于配置 1–3 的 Elite 手柄，Mac 收到的背键只是某个标准按键的复制，无法从系统层面区分“按了背键”还是“按了被映射的键”——界面需要一句提示：测背键请切回默认配置（配置灯熄灭）。

## 4. 第一期范围（XBOX）

**做：**

1. 设备信息：名称、推断型号档位、电量、能力标签（Share / 背键 / 独立握柄马达 / 扳机马达）
2. 按键测试：标准键 + view/menu/home + L3/R3 + D-pad；检测到 Share / P1–P4 时自动显示对应按键
3. 摇杆测试：左右 2D 轨迹盘 + x/y 数值 + 回中显示
4. 扳机测试：LT/RT 百分比与进度条
5. 统计：采样率（轮询率）、按键计数 / 总键数
6. 震动测试：左握柄 / 右握柄独立按钮（能力不支持时降级为整体），按能力显示 LT/RT 扳机马达按钮与“不支持”提示
7. 实机探针脚本：`scripts/probe-controller.swift`，用于把 `vendorName`、`productCategory`、`supportedLocalities`、电量等原始字段打印出来，作为上面各项结论的验收依据

**暂不做（后续阶段）：**

- PlayStation / Switch 手柄（第二、三期）
- Elite 真机验证（目前用 mock 覆盖；真机到手后再补）
- 自研 HID/GIP 驱动绕过 GameController（不做）
- 体感、灯效、自适应扳机、触控板
- 修复有线 USB 震动（受 macOS GameController 限制，不承诺）

## 5. 待真机验证清单

当前调研环境里蓝牙列表能看到 Pro Controller、Xbox Wireless Controller 等设备但都处于“未连接”，CLI 枚举到 0 个手柄，以下项目需要接上手柄后跑 `scripts/probe-controller.swift` 确认：

- [ ] 蓝牙 XBOX 手柄的 `supportedLocalities` 实际包含哪些（有没有左右握柄 / 左右扳机）
- [ ] USB 有线连接时：`vendorName`、`productCategory` 是什么，是否真的没有震动、`supportedLocalities` 是否为空
- [ ] `buttonShare` 读取前是否必须设 `preferredSystemGestureState = .disabled`，设置后是否还会触发系统截图
- [ ] `buttonHome`（Xbox 键）是否能正常收到回调
- [ ] 电量在蓝牙 / USB 下的数值与充电状态
- [ ] 蓝牙与 USB 的实测采样率区间
- [ ] Xbox Elite 真机：P1–P4 在默认配置 / 自定义配置下的表现

## 可参考的开源项目

| 项目 | 方向 | 许可 | 参考价值 |
|---|---|---|---|
| [ViniZap4/ControlDeck](https://github.com/ViniZap4/ControlDeck) | macOS 手柄管理/测试（SwiftUI + GameController/IOKit/CoreHID） | MIT | 最接近的同类实现：已做实时输入显示、Button Test、按 locality（left/right handle、triggers）的 CoreHaptics Rumble Test（强度/锐度/时长滑杆 + 脉冲/渐变）、传输方式图标与电量、摇杆死区与校准 |
| [ryleighnewman/InputConfig](https://github.com/ryleighnewman/InputConfig) | macOS 手柄/输入映射器（Swift，256★） | MIT | 对 Mac 手柄行为摸得最透的实战代码与文档：Elite 背键在默认/自定义配置下的表现、各手柄蓝牙/USB 行为、HID/GameController 兼容细节 |
| [megatih/GameControllerDiagnostics](https://github.com/megatih/GameControllerDiagnostics) | macOS 全项手柄诊断（Swift） | GPL-3.0 | 同为“测试每个输入/传感器/马达”的定位：摇杆、按键、体感、震动、自适应扳机、灯条 |
| [FlickerSoul/GameControllerExp](https://github.com/FlickerSoul/GameControllerExp) | macOS 手柄调试工具（Swift） | 无许可 | 实时按键/扳机/摇杆/体感显示与 DualSense 自适应扳机调试；无许可证只能看思路，不能拷贝代码 |
| [SDL](https://github.com/libsdl-org/SDL)（`src/joystick/apple/SDL_mfijoystick.m`） | 跨平台输入库的 macOS GameController 后端 | zlib | 型号推断（按 `Button Share` / `paddleButtonOne` 是否存在）、`supportedLocalities` 遍历、各平台 profile 兼容处理 |

注意：本项目是 AGPL-3.0，可以复用 MIT 代码（保留版权声明）；GPL-3.0 与 AGPL-3.0 兼容；**无许可证的项目不要拷贝代码**。另外 `scripts/probe-controller.swift` 的思路也与社区探针（如 GameController native probe gist）一致。

## 参考

- Apple GameController：`GCDeviceHaptics` / `GCHapticsLocality` / `supportedLocalities`
  https://developer.apple.com/documentation/gamecontroller/gcdevicehaptics
  https://developer.apple.com/cn/documentation/gamecontroller/gchapticslocality
- Apple `GCXboxGamepad`（`paddleButton1...4`、`buttonShare` 与系统手势说明）
  https://developer.apple.com/cn/documentation/gamecontroller/gcxboxgamepad
  https://developer.apple.com/cn/documentation/gamecontroller/gcxboxgamepad/buttonshare
- Apple `GCDeviceBattery`
  https://developer.apple.com/documentation/gamecontroller/gcdevicebattery
- SDL：Xbox Series X 手柄 USB 连接 macOS 无震动、识别名退化
  https://github.com/libsdl-org/SDL/issues/14800
- SDL：macOS 上按 `paddleButton1` / `Button Share` 推断 Xbox 型号
  https://discourse.libsdl.org/t/sdl-improved-gccontroller-handling-on-apple-platforms-dcd21/47458
- Mozilla：macOS 上按 `supportedLocalities` 是否含 `leftTrigger/rightTrigger` 支持 trigger-rumble
  https://bugzilla.mozilla.org/show_bug.cgi?id=2053249
- InputConfig：Elite 背键在默认配置 / 自定义配置下的行为
  https://inputconfig.com/questions/xbox-elite-controller-on-mac
  https://inputconfig.com/questions/back-buttons-and-paddles-on-mac
