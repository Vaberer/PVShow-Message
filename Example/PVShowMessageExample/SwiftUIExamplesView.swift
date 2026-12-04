import PVShow_Message
import SwiftUI

struct SwiftUIExamplesView: View {
    @State private var lastTap = "Tap a message"
    @State private var styleName = ExampleStyle.standard

    var body: some View {
        NavigationStack {
            MessageButtons(lastTap: lastTap, styleName: $styleName)
                .navigationTitle("SwiftUI")
        }
        // Messages sent from inside this view are shown over it.
        .showsMessages(style: styleName.style) { identifier in
            lastTap = "Tapped message \(identifier ?? "without identifier")"
        }
    }
}

enum ExampleStyle: String, CaseIterable, Identifiable {
    case standard = "Standard"
    case bottom = "From the bottom"
    case indigo = "Indigo"
    case outlined = "Outlined"

    var id: Self { self }

    var style: PVMessageStyle {
        var style: PVMessageStyle
        switch self {
        case .standard:
            style = PVMessageStyle()
        case .bottom:
            style = PVMessageStyle(position: .bottom, distanceFromEdge: 24)
        case .indigo:
            style = PVMessageStyle(
                backgroundColor: .systemIndigo,
                font: .preferredFont(forTextStyle: .headline),
                cornerRadius: 16,
                padding: 14
            )
        case .outlined:
            style = PVMessageStyle(
                backgroundColor: .secondarySystemGroupedBackground,
                textColor: .label,
                cornerRadius: 12,
                borderWidth: 2,
                borderColor: .systemOrange,
                padding: 12
            )
        }
        style.displayDuration = 1.5
        return style
    }
}

private struct MessageButtons: View {
    let lastTap: String
    @Binding var styleName: ExampleStyle
    @Environment(\.showMessage) private var showMessage
    @State private var counter = 0

    var body: some View {
        List {
            Section {
                Button("Show a message") {
                    counter += 1
                    showMessage("All data has been updated \(counter)×", identifier: "\(counter)")
                }
                Button("Show three messages") {
                    for text in ["Downloading…", "Saving…", "Done, you have fresh data"] {
                        counter += 1
                        showMessage(text, identifier: "\(counter)")
                    }
                }
                Button("Remove waiting messages", role: .destructive) {
                    showMessage.removeAllMessages()
                }
            } footer: {
                Text("Messages wait for each other. Tap a message to get its identifier.")
            }

            Section("Style") {
                Picker("Style", selection: $styleName) {
                    ForEach(ExampleStyle.allCases) { Text($0.rawValue) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }

            Section {
                Text(lastTap).foregroundStyle(.secondary)
            }
        }
        .task {
            // Used for the screenshot in the README.
            if ProcessInfo.processInfo.arguments.contains("-demo") {
                try? await Task.sleep(nanoseconds: 500_000_000)
                showMessage("All data has been updated\nYou have fresh data", identifier: "demo")
                showMessage("Messages wait for each other")
                showMessage("Tap a message to get its identifier")
            }
        }
    }
}
