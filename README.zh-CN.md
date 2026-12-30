# KipControllerTester

[English](README.md) | 简体中文

一个独立的 macOS 手柄测试工具，同时也是可复用的 Swift Package，支持 XBOX、PlayStation、Switch
三类手柄，并可作为内置测试窗口嵌入 KipDeck。

> 早期阶段：项目结构、Core 数据模型与最小的独立 App 壳已就绪；XBOX 手柄的测试范围已经调研完成
> （见 `docs/xbox-controller-test-scope.md`），接下来实现真正的测试界面。

## 结构

- `KipControllerTesterCore` — 手柄输入模型、轮询率统计与 `ControllerInputProvider` 抽象，不依赖 SwiftUI。
- `KipControllerTesterUI` — 已定稿的沉稳版深色 Liquid Glass 测试界面（目前含 `Theme.swift` 与占位根视图）。
- `App/` + `project.yml` — 独立的 macOS App 薄壳（XcodeGen）。
- KipDeck 嵌入 — 通过 `ControllerInputProvider` 复用 KipDeck 既有的 `ControllerHub` / `GamepadStateReading`，避免两边同时接管 `GCController.valueChangedHandler`。

## 构建与测试

```bash
swift test                              # Core 单元测试
./scripts/build.sh                      # Release 构建 + 签名 → dist/KipControllerTester.app
swift scripts/probe-controller.swift    # 连上手柄后打印 GameController 原始字段
```

## 文档

- `docs/xbox-controller-test-scope.md` — XBOX 手柄可测试范围（震动 / 扳机震动 / 型号识别）与第一期范围。
- `docs/design/ui-mockup-calm.png` — 已认可的沉稳版深色界面设计稿。

## 许可证

AGPL-3.0，见 [LICENSE](LICENSE)。
