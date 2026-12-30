# KipControllerTester

English | [简体中文](README.zh-CN.md)

A standalone macOS controller test tool and reusable Swift Package for XBOX, PlayStation, and
Switch controllers. It is also designed to be embedded into KipDeck as a built-in controller
test window.

> Early stage: the project structure, core data model, and a minimal app shell are in place.
> The XBOX test scope has been researched (`docs/xbox-controller-test-scope.md`); the real test
> UI is next.

## Structure

- `KipControllerTesterCore` — controller input model, polling-rate diagnostics, and the
  `ControllerInputProvider` abstraction. No SwiftUI dependency.
- `KipControllerTesterUI` — the locked calm dark Liquid Glass test interface (`Theme.swift` +
  placeholder root view for now).
- `App/` + `project.yml` — thin standalone macOS app shell (XcodeGen).
- KipDeck embedding — reuses KipDeck's `ControllerHub` / `GamepadStateReading` through
  `ControllerInputProvider`, so only one owner taps `GCController.valueChangedHandler`.

## Build & Test

```bash
swift test                              # Core unit tests
./scripts/build.sh                      # Release build + sign → dist/KipControllerTester.app
swift scripts/probe-controller.swift    # Print raw GameController fields for a connected pad
```

## Docs

- `docs/xbox-controller-test-scope.md` — what can be tested on XBOX pads (rumble/haptics,
  trigger vibration, model detection) and the phase-1 scope.
- `docs/design/ui-mockup-calm.png` — approved calm dark UI design reference.

## License

AGPL-3.0. See [LICENSE](LICENSE).
