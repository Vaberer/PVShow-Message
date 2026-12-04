# Changelog

All notable changes to this project are documented here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versions follow [Semantic Versioning](https://semver.org).

## [2.0.0] - 2026-12-04

The first release since 2020. See [Migrating from 1.x](README.md#migrating-from-1x) to upgrade.

### Added
- SwiftUI: `@Environment(\.showMessage)` (`ShowMessageAction`) and `.showsMessages(style:onTap:)`.
- `PVMessageStyle` for UIKit and SwiftUI, with `padding` and `maxWidth`.
- `PVShowMessage.instance.onTap`, `window`, `isShowingMessage`, `pendingMessages`, and `PVShowMessage()` for a separate queue.
- `PVMessageBubble`, the message view for SwiftUI.
- VoiceOver announcements, Dynamic Type and Reduce Motion.
- Swift Package Manager.
- Tests with Swift Testing, GitHub Actions, SwiftUI example app.

### Changed
- Swift 6 with strict concurrency, `@MainActor` API, iOS 15 minimum.
- The delegate is weak and `PVShowMessageDelegate` is a class protocol.
- `PVShowMessage` is a `final` Swift class instead of an `NSObject` subclass.
- The distance from the edge is measured from the safe area.
- The default font is the body text style with Dynamic Type.

### Fixed
- Messages are shown in scene-based and SwiftUI apps. 1.x looked for the app delegate's window.
- The next message waits until the animations of the previous one have finished.

### Deprecated
- The static `c…` properties (`cBackgroundColor`, `cFont`, …). They forward to `PVShowMessage.instance.style`.

### Removed
- New versions on the CocoaPods trunk, which is read-only since December 2, 2026. Use the Git tag (see README).

## [1.3.0] - 2020-07-02

Last 1.x release: Swift 5, UIKit, CocoaPods.

[2.0.0]: https://github.com/Vaberer/PVShow-Message/releases/tag/2.0.0
[1.3.0]: https://github.com/Vaberer/PVShow-Message/tree/1.3.0
