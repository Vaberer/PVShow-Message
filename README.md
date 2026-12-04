# PVShow Message

[![CI](https://github.com/Vaberer/PVShow-Message/actions/workflows/ci.yml/badge.svg)](https://github.com/Vaberer/PVShow-Message/actions/workflows/ci.yml)
![Swift 6](https://img.shields.io/badge/Swift-6-orange.svg)
![Platforms](https://img.shields.io/badge/platforms-iOS%2015%2B-blue.svg)
![SPM](https://img.shields.io/badge/SPM-compatible-brightgreen.svg)
![CocoaPods](https://img.shields.io/badge/CocoaPods-2.0.0-brightgreen.svg)

Short messages over your app for SwiftUI and UIKit. Messages wait in a queue and come one after another,
and a tap tells you which message it was. Swift 6 with strict concurrency.

```swift
@Environment(\.showMessage) private var showMessage

Button("Refresh") {
    showMessage("All data has been updated")
}
```

<p align="center">
  <img width="300" src="resources/pvshow_message.gif" alt="Three messages shown one after another"/>
</p>

## What's new in 2.0

- **SwiftUI**: `@Environment(\.showMessage)` and the `.showsMessages()` modifier.
- **Swift 6**, strict concurrency, `@MainActor` API, iOS 15+.
- **Swift Package Manager**, and still CocoaPods.
- **Works in scene-based and SwiftUI apps.** 1.x looked for `UIApplication.shared.delegate.window` and showed
  nothing when the app had no such window.
- **Safe area**: the message stays below the notch or Dynamic Island and above the home indicator.
- **Accessibility**: VoiceOver reads each message, the font follows Dynamic Type, Reduce Motion fades instead of
  bouncing.
- **`PVMessageStyle`**: one value for the look, for UIKit and SwiftUI. The 1.x `cBackgroundColor`, … still compile.
- **Weak delegate** and a closure, `onTap`.
- **Tests** with Swift Testing, CI on macOS and the iOS Simulator, and an example app.

## Requirements

- Xcode 16 or newer (Swift 6). Tested with Xcode 27.2.
- iOS 15.

## Installation

### Swift Package Manager

In Xcode: **File › Add Package Dependencies…** and enter `https://github.com/Vaberer/PVShow-Message`.

Or in `Package.swift`:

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

### CocoaPods

```ruby
pod 'PVShow-Message', '~> 2.0'
```

The CocoaPods trunk announced that it will
[stop accepting new versions](https://blog.cocoapods.org/CocoaPods-Specs-Repo/). Until it does, new versions are
published there too. After that, use Swift Package Manager, or point CocoaPods to the repository:
`pod 'PVShow-Message', :git => 'https://github.com/Vaberer/PVShow-Message.git', :tag => '2.0.0'`.

With both, the import is the same as in 1.x:

```swift
import PVShow_Message
```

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

Without anything else, the message is shown over the window by `PVShowMessage.instance` (see UIKit below).
To show the messages over a view, with their own style and tap handler, add `.showsMessages()` to that view.
All views inside it share one queue:

```swift
ContentView()
    .showsMessages { identifier in
        print("Tapped message \(identifier ?? "")")
    }
```

A message can carry an identifier, which comes back when it is tapped. Messages that wait can be removed:

```swift
showMessage("Order 42 is on its way", identifier: "order-42")
showMessage.removeAllMessages()   // the message on screen finishes
```

### Style

```swift
ContentView()
    .showsMessages(style: PVMessageStyle(
        backgroundColor: .systemIndigo,
        font: .preferredFont(forTextStyle: .headline),
        cornerRadius: 16,
        position: .bottom
    ))
```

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

## UIKit

The 1.x API is still here. `PVShowMessage.instance` shows messages over the key window:

```swift
PVShowMessage.instance.showMessage(text: "All data has been updated\nYou have fresh data")
```

### Tap on a message

Attach an identifier to the message and it comes back to the delegate:

```swift
PVShowMessage.instance.showMessage(text: "My Text", identifier: "identifier")
```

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

Or with a closure:

```swift
PVShowMessage.instance.onTap = { identifier in
    print("Tapped message \(identifier ?? "")")
}
```

### Style

```swift
PVShowMessage.instance.style.backgroundColor = .systemRed

var style = PVMessageStyle()
style.font = .systemFont(ofSize: 20)
style.position = .bottom
style.displayDuration = 3
PVShowMessage.instance.style = style
```

### Removing messages from the queue

The messages that wait are removed, the message on screen finishes:

```swift
PVShowMessage.instance.removeAllMessages()
```

`PVShowMessage.instance.window` picks another window, and `PVShowMessage()` creates a separate queue.

## Example app

[`Example/`](Example) is a SwiftUI app with a SwiftUI tab and a UIKit tab, and a choice of styles.
Open `Example/PVShowMessageExample.xcodeproj` and run it. The project is generated with
[XcodeGen](https://github.com/yonaskolb/XcodeGen) from `Example/project.yml`.

## Migrating from 1.x

Your 1.x code keeps compiling. `showMessage(text:identifier:)`, `removeAllMessages()`, the delegate and the
`c…` properties are still there; the properties are deprecated and point to `PVMessageStyle`.

| 1.x | 2.0 |
|---|---|
| `PVShowMessage.cBackgroundColor = .black` | `PVShowMessage.instance.style.backgroundColor = .black` |
| `cTextColor`, `cFont`, `cCornerRadius` | `style.textColor`, `style.font`, `style.cornerRadius` |
| `cBorderWidth`, `cBorderColor` | `style.borderWidth`, `style.borderColor` |
| `cPositionFromEdge` | `style.distanceFromEdge` |
| `cInitialPosition`, `PVShowMessage.InitialPosition` | `style.position`, `PVMessagePosition` |
| `cExtraShowTimeForMessage` | `style.displayDuration` |
| `cAnimationDuration` | `style.animationDuration` |

Changes that can need a small fix:

- **iOS 15 and Swift 6** (Xcode 16) are the minimum.
- **Main actor.** `PVShowMessage` and `PVShowMessageDelegate` are `@MainActor`. Call them from the main thread,
  or with `await MainActor.run { … }` from background code.
- **The delegate is weak**, and `PVShowMessageDelegate` is a class protocol. Keep a strong reference to the
  delegate elsewhere, as you do with a view controller.
- **`PVShowMessage` is a `final` Swift class**, no longer an `NSObject` subclass visible from Objective-C.
- **Position**: `distanceFromEdge` is measured from the safe area, not from the edge of the window. If you used a
  large `cPositionFromEdge` to get below the status bar, make it smaller.
- **Default font** is the body text style with Dynamic Type (17 pt at the default size, like 1.x).
- Remove `.swift-version` from your setup if you copied the file by hand. Copy the whole `Sources/PVShow_Message`
  folder instead, or better, use Swift Package Manager.

## License

PVShow Message is available under the [MIT license](LICENSE).

## Author

Patrik Vaberer · [LinkedIn](https://www.linkedin.com/in/vaberer) · [GitHub](https://github.com/Vaberer)

Version 2.0 was modernized with the help of [Claude Code](https://claude.com/claude-code).
