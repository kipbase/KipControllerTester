# 第一版开发流程（仅 XBOX Series X|S 手柄）

目标：第一版先只支持带 Share 的 Xbox Series X|S 手柄，独立 App 与 KipDeck 嵌入两种模式共用同一套测试界面。

## 步骤

1. **Core 输入层（独立模式 GameController 采集）** — ✅ 已完成
   - `GameControllerInputProvider`：枚举与监听 Xbox 手柄，读取按键 / 摇杆 / 扳机 / Share、电量、`supportedLocalities` 能力，维护 `ControllerInputProvider` 回调（`devices` / `snapshot`）。
   - 型号识别 `ControllerModel.xbox(hasPaddles:hasShare:)`，能力模型 `ControllerCapabilities`（按键集合、震动位置集合）。
   - 按 locality 的震动引擎（`CHHapticEngine`，支持 `whole` / `leftHandle` / `rightHandle` / `leftTrigger` / `rightTrigger`，能力驱动）。
   - `MockControllerInputProvider`（预览 / 测试 / KipDeck 适配演示用）+ 单元测试。
2. **图片资源处理** — 把 `~/Downloads/xsx.jpg` 抠成透明底 PNG，放进 `KipControllerTesterUI` 资源（`Bundle.module`），供深色界面使用。
3. **单手柄测试面板（UI 主体）** — 按 `docs/design/ui-mockup-calm.png` 实现测试内容视图：手柄正视图（按键高亮）+ 摇杆盘 + 扳机条 + 震动卡片 + 底部轮询率/按键/电量；全部由注入的 `ControllerInputProvider` 驱动，先用 Mock 预览验收。
4. **独立 App 浏览模式** — 顶部平台页签 + 设备列表 + 空状态；选中设备显示测试面板；接上 `GameControllerInputProvider`，`./scripts/build.sh` 出包并实际打开验收。
5. **真机验证与校准** — 接上 XSX 手柄跑 `scripts/probe-controller.swift`，确认 `buttonShare`、`supportedLocalities`（左右马达 / 扳机马达是否暴露）、震动强度与时长体感、蓝牙/有线差异，按实测修正 UI 能力展示。
6. **KipDeck 嵌入接口** — 暴露单设备测试面板入口 + 独立窗口创建入口（无平台页签/列表），写清适配 `ControllerInputProvider` 的接入说明；KipDeck 侧接入改动在 KipDeck 仓库完成。
7. **收尾** — App 图标、README / AGENTS 同步、Release 构建。

## 不在第一版

- PlayStation / Switch 手柄
- Xbox Elite 背键、老款 Xbox One 专属适配（能力已预留）
- 体感、灯效、自适应扳机、触控板
- 自研 HID/GIP 驱动、修复有线 USB 震动
