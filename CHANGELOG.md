# Changelog

All notable changes to KipControllerTester are documented in this file.

This project follows [Semantic Versioning](https://semver.org/) and the format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.3] - 2027-01-01

### Added

- Home button (Xbox / PS / Home) support: the tester claims the button from macOS system gestures so presses light up the Home card instead of opening Games or the Game Overlay.
- Home Button Overrides guidance: when macOS still reserves the Home button, the test panel shows a short card explaining how to add KipControllerTester under System Settings → Game Controllers → Home Button Overrides, with a button that opens that settings page directly (macOS 27+).

### Changed

- `scripts/probe-controller.swift` now claims the Home button and prints its system gesture state so probing matches the app.

## [0.1.2] - 2027-01-01

### Added

- Passive HID `0x30` motion fallback for Switch Pro controllers (`057E:2009`): when GameController's `GCMotion` never produces live rotation-rate data (seen on some third-party NS-mode controllers), KipControllerTester listens non-exclusively to the HID input reports the system driver already receives and decodes their gyroscope / accelerometer samples. It sends no commands to the controller.
- Motion source selection: GameController motion stays preferred once its rotation rate proves live; HID samples are used only as a fallback when exactly one Switch Pro controller and one non-synthetic HID device are present.

### Fixed

- Switch Pro Controller face buttons now follow their printed labels; A/B and X/Y were swapped because macOS maps them by legend rather than physical position.
- `scripts/probe-controller.swift` now monitors background controller events so Bluetooth controllers are listed reliably.

## [0.1.1] - 2026-12-31

### Added

- Xbox Elite Wireless Controller Series 1 and Series 2 detection using Microsoft HID product IDs with a product-name fallback; third-party controllers with paddles are not labeled as official Elite models.
- Dedicated Xbox Elite artwork and test layout: redesigned LB / RB contours and the four P1–P4 paddles displayed beside the controller, with live pressed-state highlights and paddle input mapping.
- Hotspot calibration support for Xbox Elite, including the four paddle contours.
- Extra buttons beyond the standard layout now appear as neutral `B1`–`Bn` tiles in a four-column grid in the right column.
- Mock modes for Xbox Elite (`elite`, `elite-all`, `elite-animated`) and a seven-controller showcase set, with neutral third-party device names.
- GitHub Actions release workflow: pushing a `v*` tag runs tests, builds an ad-hoc signed app, packages a DMG with its SHA-256 checksum, and publishes it to GitHub Releases.

### Changed

- The connected-controller strip scrolls horizontally when many controllers are connected.
- Removed decorative info icons from test-card headers.

### Fixed

- Filtered analog stick direction and touchpad axis regions out of the extra-buttons list on real controllers.
- Official Xbox Elite paddles are shown only in the dedicated Elite artwork instead of being duplicated in the generic extra-buttons card.

## [0.1.0] - 2026-12-31

### Added

- Standalone macOS app for testing Xbox, PlayStation (DualSense), and Nintendo Switch Pro controllers over Bluetooth and USB.
- Connected-controller list with model artwork, connection transport, and battery level, plus an empty state when no controller is attached.
- Controller artwork with live pressed-button highlights and five selectable highlight colors.
- Stick, trigger, rumble, adaptive-trigger, touchpad, motion, and lightbar test cards, offering only the capabilities each controller reports.
- Polling rate, pressed-button count, and battery diagnostics in the status bar.
- `KipControllerTesterCore` input model, GameController and mock input providers, polling-rate tracker, and unit tests.
- `KipControllerTesterUI` reusable Liquid Glass test interface (standalone browser view and embeddable single-device panel) with light / dark / system appearance and Simplified Chinese / English localization.
- `ControllerInputProvider` abstraction so KipDeck can embed the tester as its built-in controller test window.
- Settings and About windows, app icon, and hotspot calibration tooling for controller artwork.
- Release build script producing a signed `dist/KipControllerTester.app`.
