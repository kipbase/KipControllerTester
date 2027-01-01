# KipControllerTester

English | [简体中文](README.zh-CN.md)

<img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_256.png" width="128" alt="KipControllerTester icon">

A native macOS controller test tool for Xbox (including Xbox Elite Series 1 and Series 2), PlayStation, and Nintendo Switch controllers.
Besides the standalone app, it ships as a reusable Swift Package (`KipControllerTesterCore` +
`KipControllerTesterUI`) that KipDeck embeds as its built-in controller test window.

> KipControllerTester is an unofficial tool and is not affiliated with Microsoft, Sony, or
> Nintendo. It reads controller input through Apple's GameController framework, so it shows
> whatever macOS exposes for each controller and degrades gracefully when a capability is
> missing.

## Screenshots

![KipControllerTester main window](docs/images/screenshot-en.png)

## Features

- **Connected controllers**: lists controllers attached over Bluetooth or USB, with model
  artwork, connection transport, and battery level; shows a clear empty state when none are
  connected.
- **Button test**: controller artwork with live pressed-state highlights for every button, with
  five selectable highlight colors. On Switch Pro controllers, face buttons follow their printed
  letters. Xbox Elite Series 1 / 2 controllers use dedicated artwork with calibrated LB / RB
  contours and the four P1–P4 paddles displayed beside the controller.
- **Home button**: Xbox / PS / Home presses reach the tester instead of macOS system gestures.
  When macOS still reserves the Home button, the test panel shows a short guide with a button
  that opens System Settings → Game Controllers → "Home Button Overrides" (macOS 27+).
- **Sticks**: raw left / right stick positions (-1.00 to +1.00) and press state.
- **Triggers**: analog travel for Xbox LT / RT and PlayStation L2 / R2, digital ZL / ZR for
  Switch, and DualSense adaptive-trigger resistance effects on L2 / R2.
- **Extra buttons**: when a controller exposes buttons beyond the standard layout (paddles,
  extra shoulder buttons, vendor/programmable buttons), they appear as neutral `B1`, `B2`,
  ... tiles in the right column. Physical location is not guessed; buttons mirrored onto an
  existing standard button cannot be distinguished. Official Xbox Elite paddles are shown in
  the dedicated Elite artwork instead of this card.
- **Rumble test**: triggers only the haptic localities the controller actually reports (whole
  controller, left / right handle, left / right trigger).
- **Motion**: gyroscope and accelerometer for DualSense and Switch Pro controllers. When a
  Switch Pro controller's GameController motion stays at zero (seen on some third-party NS-mode
  controllers), KipControllerTester passively listens to the HID `0x30` input reports the system
  driver already receives and decodes their IMU samples as a fallback; it is read-only and sends
  nothing to the controller.
- **PlayStation extras**: DualSense touchpad and lightbar color.
- **Diagnostics**: polling rate, pressed-button count, and battery level in the bottom status
  bar.
- **Interface**: restrained Liquid Glass design with light / dark / system appearance and
  Simplified Chinese / English, plus Settings and About windows.

## Requirements

- macOS 26 or later
- Apple Silicon (arm64)

> Building requires Xcode 27 (Swift 6) and
> [XcodeGen](https://github.com/yonaskolb/XcodeGen).

## Download

Grab the latest DMG from [GitHub Releases](https://github.com/kipbase/KipControllerTester/releases),
open it, and drag KipControllerTester into Applications.

The app is ad-hoc signed and not notarized with an Apple Developer ID. On first launch macOS will
block it: open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway**.
This is needed once per install or update.

Each release is tested, built, and packaged into a DMG by GitHub Actions when a `v*` tag is pushed.

## Build from Source

```bash
git clone https://github.com/kipbase/KipControllerTester.git
cd KipControllerTester
brew install xcodegen
swift test                       # Core unit tests
./scripts/build.sh               # Release build + sign → dist/KipControllerTester.app
open dist/KipControllerTester.app
```

`scripts/build.sh` regenerates the Xcode project with `xcodegen generate`, builds the Release
configuration, copies the app to `dist/KipControllerTester.app`, and signs it with a local
signing identity when available (ad-hoc otherwise).

## Usage

Connect a controller over Bluetooth or USB and it appears in the list automatically; select
it to start testing. Every card only offers what the connected controller reports, so Xbox,
DualSense, and Switch Pro controllers each get the relevant set of tests.

To inspect the raw fields macOS exposes for a connected pad, run:

```bash
swift scripts/probe-controller.swift
```

### Preview without hardware

```bash
open -n dist/KipControllerTester.app --env KIPCONTROLLERTESTER_MOCK_UI=1
```

`KIPCONTROLLERTESTER_MOCK_UI` accepts `1` (Xbox), `dualsense`, `switch`, `extra` (Xbox with
extra buttons), `elite` (Xbox Elite Series 2 with four paddles), `many` (seven mock controllers,
mixed with and without extra buttons), `both` (Xbox + DualSense), `triple` (all three), and
`-all` / `-animated` suffixes that press every button for screenshots or demo runs. `KIPCONTROLLERTESTER_OPEN_SETTINGS=1` and
`KIPCONTROLLERTESTER_OPEN_ABOUT=1` open the Settings / About windows on launch.
`KIPCONTROLLERTESTER_CALIBRATE=1` opens the hotspot calibration tool (`=elite` for Xbox Elite).

## Structure

- `KipControllerTesterCore` — controller input model, GameController and mock input providers,
  polling-rate tracker, and the `ControllerInputProvider` abstraction. No SwiftUI dependency.
- `KipControllerTesterUI` — the Liquid Glass test interface (browser view and embeddable
  single-device panel), theme colors in `Theme.swift`, and bundled controller artwork /
  app icon loaded from `Bundle.module`.
- `App/` + `project.yml` — thin standalone macOS app shell (XcodeGen), bundle ID
  `com.kipbase.KipControllerTester`.
- `Resources/Assets.xcassets` — app icon set used by the standalone app.

### Embedding in KipDeck

- Adapt KipDeck's `ControllerHub` / `GamepadStateReading` to `ControllerInputProvider` and pass
  that provider to the public views, so only one owner taps
  `GCController.valueChangedHandler`.
- `KipControllerTesterPanelView(provider:deviceID:)` renders the test panel for one device
  (no browser chrome) and is the intended entry point for KipDeck's test window; the
  standalone app uses `KipControllerTesterBrowserView(provider:)`.

## License

AGPL-3.0. See [LICENSE](LICENSE).
