# KipControllerTester

[English](README.md) | 简体中文

一个独立的 macOS 手柄测试工具，同时也是可复用的 Swift Package，支持 XBOX、PlayStation、Switch
三类手柄，并可作为内置测试窗口嵌入 KipDeck。

> 早期骨架：当前仓库包含 `KipControllerTesterCore` 的数据模型与 `ControllerInputProvider` 协议，
> 测试界面与独立 App 随后补齐。

## 架构

- `KipControllerTesterCore` — 手柄输入模型、轮询率统计与 `ControllerInputProvider` 抽象，不依赖 SwiftUI。
- `KipControllerTesterUI` — 已锁定的深色 Liquid Glass 测试界面（规划中）。
- 独立 App — 包在 Swift Package 外的 macOS 薄壳（规划中）。
- KipDeck 嵌入 — 通过 `ControllerInputProvider` 复用 KipDeck 既有的 `ControllerHub` / `GamepadStateReading`，避免两边同时接管 `GCController.valueChangedHandler`。

## 构建与测试

```bash
swift test
```

## 许可证

AGPL-3.0，见 [LICENSE](LICENSE)。
