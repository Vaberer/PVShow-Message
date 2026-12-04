#if canImport(UIKit)
import SwiftUI
import Testing
import UIKit
import PVShow_Message

// The examples from README.md. They only have to compile.

private struct ContentView: View {
    @Environment(\.showMessage) private var showMessage

    var body: some View {
        Button("Refresh") {
            showMessage("All data has been updated")
        }
    }
}

private struct RootView: View {
    var body: some View {
        ContentView()
            .showsMessages { identifier in
                print("Tapped message \(identifier ?? "")")
            }
    }
}

private struct StyledView: View {
    var body: some View {
        ContentView()
            .showsMessages(style: PVMessageStyle(
                backgroundColor: .systemIndigo,
                font: .preferredFont(forTextStyle: .headline),
                cornerRadius: 16,
                position: .bottom
            ))
    }
}

private struct OrdersView: View {
    @Environment(\.showMessage) private var showMessage

    var body: some View {
        Button("Order") {
            showMessage("Order 42 is on its way", identifier: "order-42")
        }
        Button("Clear") {
            showMessage.removeAllMessages()
        }
    }
}

@MainActor
private final class ViewController: UIViewController, PVShowMessageDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        PVShowMessage.instance.delegate = self

        PVShowMessage.instance.showMessage(text: "All data has been updated\nYou have fresh data")
        PVShowMessage.instance.showMessage(text: "My Text", identifier: "identifier")

        PVShowMessage.instance.onTap = { identifier in
            print("Tapped message \(identifier ?? "")")
        }
        PVShowMessage.instance.removeAllMessages()

        var style = PVMessageStyle()
        style.backgroundColor = .black
        style.borderColor = .clear
        style.borderWidth = 3
        style.cornerRadius = 0
        style.font = .systemFont(ofSize: 20)
        style.textColor = .white
        style.distanceFromEdge = 200
        style.displayDuration = 3
        style.position = .top
        style.animationDuration = 1.5
        PVShowMessage.instance.style = style

        PVShowMessage.instance.style.backgroundColor = .systemRed

        var style2 = PVMessageStyle()
        style2.font = .systemFont(ofSize: 20)
        style2.position = .bottom
        style2.displayDuration = 3
        PVShowMessage.instance.style = style2

        PVShowMessage.instance.window = view.window
        _ = PVShowMessage()
        _ = PVMessageBubble(message: PVMessage(text: "A"), style: PVMessageStyle())
    }

    func didTapToMessage(_ identifier: String?) {
        print("Tapped to a message with identifier: \(identifier ?? "nil")")
    }
}

@Test func readmeExamplesCompile() {}
#endif
