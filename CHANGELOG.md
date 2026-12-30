# Changelog

All notable changes to KipControllerTester are documented in this file.

This project follows [Semantic Versioning](https://semver.org/) and the format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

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
