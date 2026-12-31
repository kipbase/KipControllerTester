# Changelog

All notable changes to KipControllerTester are documented in this file.

This project follows [Semantic Versioning](https://semver.org/) and the format
follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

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
