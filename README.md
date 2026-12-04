<picture>
  <source media="(prefers-color-scheme: dark)" srcset="resources/banner-dark.png">
  <img alt="PVShow Message: queued messages with a tap event for SwiftUI and UIKit" src="resources/banner-light.png" width="100%">
</picture>

<p align="center">
  <a href="https://github.com/Vaberer/PVShow-Message/actions/workflows/ci.yml"><img alt="CI" src="https://github.com/Vaberer/PVShow-Message/actions/workflows/ci.yml/badge.svg"></a>
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white">
  <img alt="Platforms" src="https://img.shields.io/badge/iOS-15%2B-blue">
  <img alt="Swift Package Manager" src="https://img.shields.io/badge/SPM-compatible-brightgreen">
  <a href="LICENSE"><img alt="MIT License" src="https://img.shields.io/badge/license-MIT-lightgrey"></a>
</p>

<p align="center">
  <a href="#installation">Installation</a> ·
  <a href="#swiftui">SwiftUI</a> ·
  <a href="#uikit">UIKit</a> ·
  <a href="#style">Style</a> ·
  <a href="#example-app">Example app</a> ·
  <a href="#migrating-from-1x">Migrating from 1.x</a>
</p>

Short messages over your app for SwiftUI and UIKit. Messages wait in a queue and come one after another,
and a tap tells you which message it was. One call to show a message, no view to add for UIKit.

```swift
import PVShow_Message

@Environment(\.showMessage) private var showMessage

showMessage("All data has been updated")
showMessage("Order 42 is on its way", identifier: "order-42")
```

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="resources/showcase-dark.png">
  <img alt="SwiftUI and UIKit code next to the messages it shows" src="resources/showcase-light.png" width="100%">
</picture>

## Features

- **Queue**: a new message waits until the one on screen is gone. Waiting messages can be removed.
- **Tap event**: every message can carry an identifier that comes back when it is tapped.
- **SwiftUI**: `@Environment(\.showMessage)` and `.showsMessages()` for messages over a single view.
- **UIKit**: `PVShowMessage.instance.showMessage(text:)` over the key window, with a delegate or a closure.
- **Accessible**: VoiceOver reads each message, the font follows Dynamic Type, Reduce Motion fades.
- **Swift 6** with strict concurrency, safe area aware, no dependencies.

<p align="center">
  <img width="300" src="resources/pvshow_message.gif" alt="Three messages shown one after another in the example app"/>
</p>

## Installation

### Swift Package Manager

In Xcode choose **File › Add Package Dependencies…** and enter:

```
https://github.com/Vaberer/PVShow-Message
```

Or add it to `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/Vaberer/PVShow-Message.git", from: "2.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "PVShow_Message", package: "PVShow-Message"),
    ]),
]
```

| Requirement | Version |
|---|---|
| Xcode | 16 or newer (Swift 6), tested with 27.2 |
| iOS / iPadOS | 15+ |

### CocoaPods

> [!NOTE]
> The CocoaPods trunk became [read-only on December 2, 2026](https://blog.cocoapods.org/CocoaPods-Specs-Repo/)
> and ends at 1.3.0. Install 2.x from the Git tag, or switch to Swift Package Manager.

```ruby
pod 'PVShow-Message',
    :git => 'https://github.com/Vaberer/PVShow-Message.git',
    :tag => '2.0.0'
```

With both, the module is `PVShow_Message`, the same as in 1.x.

## SwiftUI

Read the action from the environment and call it:

```swift
struct ContentView: View {
    @Environment(\.showMessage) private var showMessage

    var body: some View {
        Button("Refresh") {
            showMessage("All data has been updated")
        }
    }
}
```

Without anything else, the message is shown over the window by `PVShowMessage.instance`.
Add `.showsMessages()` to show the messages over one view, with its own queue, style and tap handler:

```swift
ContentView()
    .showsMessages { identifier in
        print("Tapped message \(identifier ?? "")")
    }
```

```swift
showMessage("Order 42 is on its way", identifier: "order-42")
showMessage.removeAllMessages()   // the waiting ones; the message on screen finishes
```

## UIKit

The 1.x API is still here. `PVShowMessage.instance` shows messages over the key window, also in scene-based
and SwiftUI apps:

```swift
PVShowMessage.instance.showMessage(text: "All data has been updated\nYou have fresh data")
PVShowMessage.instance.showMessage(text: "My Text", identifier: "identifier")
PVShowMessage.instance.removeAllMessages()
```

<details>
<summary><b>Tap on a message</b>: delegate or closure</summary>

```swift
final class ViewController: UIViewController, PVShowMessageDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        PVShowMessage.instance.delegate = self   // weak
    }

    func didTapToMessage(_ identifier: String?) {
        print("Tapped to a message with identifier: \(identifier ?? "nil")")
    }
}
```

```swift
PVShowMessage.instance.onTap = { identifier in
    print("Tapped message \(identifier ?? "")")
}
```
</details>

<details>
<summary><b>More</b>: another window, a separate queue, state</summary>

```swift
PVShowMessage.instance.window = myWindow           // nil: the key window of the active scene
let toasts = PVShowMessage()                       // a separate queue with its own style
PVShowMessage.instance.isShowingMessage
PVShowMessage.instance.pendingMessages
```
</details>

## Style

One `PVMessageStyle` for UIKit and SwiftUI:

```swift
// SwiftUI
ContentView()
    .showsMessages(style: PVMessageStyle(
        backgroundColor: .systemIndigo,
        font: .preferredFont(forTextStyle: .headline),
        cornerRadius: 16,
        position: .bottom
    ))

// UIKit
PVShowMessage.instance.style.backgroundColor = .systemRed
PVShowMessage.instance.style.displayDuration = 3
```

<details>
<summary><b>All properties</b> and their defaults</summary>

| Property | Default | |
|---|---|---|
| `backgroundColor` | black, 80 % | |
| `textColor` | white | |
| `font` | body, Dynamic Type | |
| `cornerRadius` | 5 | |
| `borderWidth`, `borderColor` | 0, clear | |
| `padding` | 8 | space around the text |
| `maxWidth` | 300 | longer text wraps |
| `position` | `.top` | or `.bottom` |
| `distanceFromEdge` | 10 | from the safe area |
| `animationDuration` | 1 s | coming in |
| `displayDuration` | 0.5 s | staying after it came in |

`PVMessageBubble(message:style:)` is the message view itself, if you want to show it your own way.
</details>

## Example app

[`Example/`](Example) is a SwiftUI app with a SwiftUI tab, a UIKit tab and a choice of styles.
Open `Example/PVShowMessageExample.xcodeproj` and run it.

## Migrating from 1.x

> [!TIP]
> 1.x code keeps compiling. Each deprecation warning names the replacement.

<details>
<summary><b>The most common changes</b></summary>

| 1.x | 2.0 |
|---|---|
| `PVShowMessage.cBackgroundColor = .black` | `PVShowMessage.instance.style.backgroundColor = .black` |
| `cTextColor`, `cFont`, `cCornerRadius` | `style.textColor`, `style.font`, `style.cornerRadius` |
| `cBorderWidth`, `cBorderColor` | `style.borderWidth`, `style.borderColor` |
| `cPositionFromEdge` | `style.distanceFromEdge`, now from the safe area |
| `cInitialPosition`, `PVShowMessage.InitialPosition` | `style.position`, `PVMessagePosition` |
| `cExtraShowTimeForMessage` | `style.displayDuration` |
| `cAnimationDuration` | `style.animationDuration` |
| `pod 'PVShow-Message', '~> 1.3'` | Swift Package Manager, or CocoaPods from the Git tag |

Changes that can need a small fix:

- **iOS 15 and Swift 6** (Xcode 16) are the minimum.
- **Main actor**: `PVShowMessage` and `PVShowMessageDelegate` are `@MainActor`. From background code call
  them with `await MainActor.run { … }`.
- **Weak delegate**: `PVShowMessageDelegate` is a class protocol. Keep a strong reference elsewhere, as you do
  with a view controller.
- **`PVShowMessage` is a `final` Swift class**, no longer an `NSObject` subclass visible from Objective-C.
- **Position**: `distanceFromEdge` is measured from the safe area. A large `cPositionFromEdge` used to get below
  the status bar can be made smaller.
</details>

## Contributing

Issues and pull requests are welcome. Run the tests with `swift test` (macOS, the queue) or
`xcodebuild test -scheme PVShow-Message -destination 'platform=iOS Simulator,name=iPhone 17'` (everything).
The example project is generated with [XcodeGen](https://github.com/yonaskolb/XcodeGen) from `Example/project.yml`.
The README images are rendered with SwiftUI and the real message view by
[`tools/ReadmeImages`](tools/ReadmeImages/ReadmeImages.swift), see the comment at its top.
See [CHANGELOG.md](CHANGELOG.md) for the release history.

## License

[MIT](LICENSE), © 2015–2026 Patrik Vaberer.

## Author

Made by [Patrik Vaberer](https://www.linkedin.com/in/vaberer). Version 2.0 was modernized with
[Claude Code](https://claude.com/claude-code).
