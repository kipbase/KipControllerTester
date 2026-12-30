# KipControllerTester

English | [简体中文](README.zh-CN.md)

A standalone macOS controller test tool and reusable Swift Package for XBOX, PlayStation, and
Switch controllers. It is also designed to be embedded into KipDeck as a built-in controller
test window.

> Early scaffold: this repository currently contains the `KipControllerTesterCore` data model
> and `ControllerInputProvider` protocol. The UI and standalone app are coming next.

## Architecture

- `KipControllerTesterCore` — controller input model, polling-rate diagnostics, and the
  `ControllerInputProvider` abstraction. No SwiftUI dependency.
- `KipControllerTesterUI` — the locked dark Liquid Glass test interface (planned).
- Standalone app — thin macOS shell around the package (planned).
- KipDeck embedding — reuses KipDeck's `ControllerHub` / `GamepadStateReading` through
  `ControllerInputProvider`, so only one owner taps `GCController.valueChangedHandler`.

## Build & Test

```bash
swift test
```

## License

AGPL-3.0. See [LICENSE](LICENSE).
