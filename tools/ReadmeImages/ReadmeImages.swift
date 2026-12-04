// Renders the README images with SwiftUI's ImageRenderer and the real PVMessageBubble:
// resources/banner-{light,dark}.png (1280×640, also the social preview) and resources/showcase-{light,dark}.png.
//
// The file is compiled into the example app (see Example/project.yml). Run the app in a simulator, then from the
// repository root:
//   xcrun simctl launch booted com.vaberer.PVShowMessageExample -renderReadmeImages
//   cp "$(xcrun simctl get_app_container booted com.vaberer.PVShowMessageExample data)"/Documents/*.png resources/

import PVShow_Message
import SwiftUI
import UIKit

enum ReadmeImages {
    @MainActor
    static func renderIfRequested() {
        guard ProcessInfo.processInfo.arguments.contains("-renderReadmeImages") else { return }
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        for dark in [false, true] {
            let p = Palette(dark: dark)
            let scheme: ColorScheme = dark ? .dark : .light
            save(Banner(p: p).environment(\.colorScheme, scheme), folder, "banner-\(dark ? "dark" : "light").png")
            save(Showcase(p: p).environment(\.colorScheme, scheme), folder, "showcase-\(dark ? "dark" : "light").png")
        }
        print("README images written to \(folder.path)")
    }

    @MainActor
    private static func save(_ view: some View, _ folder: URL, _ name: String) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        try! renderer.uiImage!.pngData()!.write(to: folder.appendingPathComponent(name))
    }
}

private struct Palette {
    let dark: Bool
    var bg: Color { dark ? Color(red: 0.05, green: 0.07, blue: 0.09) : Color(red: 0.97, green: 0.97, blue: 0.98) }
    var card: Color { dark ? Color(red: 0.09, green: 0.11, blue: 0.14) : .white }
    var stroke: Color { dark ? Color.white.opacity(0.08) : Color.black.opacity(0.07) }
    var text: Color { dark ? Color(white: 0.94) : Color(white: 0.1) }
    var secondary: Color { dark ? Color(white: 0.62) : Color(white: 0.4) }
    let accent = Color(red: 0.94, green: 0.32, blue: 0.22)   // Swift orange-red
    var keyword: Color { dark ? Color(red: 0.99, green: 0.47, blue: 0.66) : Color(red: 0.66, green: 0.05, blue: 0.57) }
    var type: Color { dark ? Color(red: 0.55, green: 0.8, blue: 1) : Color(red: 0.11, green: 0.36, blue: 0.62) }
    var string: Color { dark ? Color(red: 0.99, green: 0.55, blue: 0.4) : Color(red: 0.77, green: 0.1, blue: 0.09) }
}

/// The styles shown in the images, the same as in the README.
private enum Styles {
    static func standard(_ size: CGFloat) -> PVMessageStyle {
        PVMessageStyle(font: .systemFont(ofSize: size), padding: size * 0.5)
    }
    static func indigo(_ size: CGFloat) -> PVMessageStyle {
        PVMessageStyle(backgroundColor: .systemIndigo, font: .systemFont(ofSize: size, weight: .semibold),
                       cornerRadius: size, padding: size * 0.7)
    }
    static func outlined(_ size: CGFloat) -> PVMessageStyle {
        PVMessageStyle(backgroundColor: .secondarySystemGroupedBackground, textColor: .label, font: .systemFont(ofSize: size),
                       cornerRadius: size * 0.7, borderWidth: 2, borderColor: .systemOrange, padding: size * 0.7)
    }
}

private func bubble(_ text: String, _ style: PVMessageStyle) -> some View {
    var style = style
    style.maxWidth = 600
    return PVMessageBubble(message: PVMessage(text: text), style: style)
}

private struct Banner: View {
    let p: Palette
    var body: some View {
        HStack(spacing: 40) {
            VStack(alignment: .leading, spacing: 22) {
                Image(systemName: "text.bubble.fill")
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 76, height: 76)
                    .background(LinearGradient(colors: [p.accent, .orange], startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                Text("PVShow Message")
                    .font(.system(size: 60, weight: .bold, design: .rounded))
                    .foregroundStyle(p.text)
                Text("Queued messages with a tap event\nfor SwiftUI and UIKit. Swift 6.")
                    .font(.system(size: 26))
                    .foregroundStyle(p.secondary)
                    .lineSpacing(6)
                HStack(spacing: 10) {
                    chip("SwiftUI · UIKit"); chip("Swift 6"); chip("iOS 15+")
                }
                .padding(.top, 6)
            }
            .frame(width: 600, alignment: .leading)

            // A queue: the message on screen, then the ones that wait.
            VStack(spacing: 24) {
                bubble("All data has been updated", Styles.standard(26))
                bubble("Order 42 is on its way", Styles.indigo(24))
                    .scaleEffect(0.94).opacity(0.8)
                bubble("Tap me for my identifier", Styles.outlined(24))
                    .scaleEffect(0.88).opacity(0.55)
            }
            .frame(width: 470, height: 380)
            .background(p.card, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(p.stroke))
        }
        .padding(.horizontal, 70)
        .frame(width: 1280, height: 640)
        .background(p.bg)
    }

    func chip(_ s: String) -> some View {
        Text(s).font(.system(size: 17, weight: .medium)).foregroundStyle(p.text)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(p.card, in: Capsule()).overlay(Capsule().stroke(p.stroke))
    }
}

private struct CodeLine: View {
    let parts: [(String, Color)]
    var body: some View {
        parts.reduce(Text("")) { $0 + Text($1.0).foregroundColor($1.1) }
            .font(.system(size: 19, design: .monospaced))
    }
}

private struct Showcase: View {
    let p: Palette
    var body: some View {
        let rows: [([(String, Color)], AnyView)] = [
            ([("showMessage", p.type), ("(", p.text), ("\"All data has been updated\"", p.string), (")", p.text)],
             AnyView(bubble("All data has been updated", Styles.standard(17)))),
            ([("showMessage", p.type), ("(", p.text), ("\"Order 42\"", p.string), (", identifier: ", p.text), ("\"order-42\"", p.string), (")", p.text)],
             AnyView(bubble("Order 42", Styles.standard(17)))),
            ([(".showsMessages", p.type), ("(style: .", p.text), ("init", p.keyword), ("(backgroundColor: .", p.text), ("systemIndigo", p.keyword), ("))", p.text)],
             AnyView(bubble("Saved", PVMessageStyle(backgroundColor: .systemIndigo, font: .systemFont(ofSize: 17))))),
            ([("PVMessageStyle", p.type), ("(backgroundColor: .", p.text), ("systemOrange", p.keyword), (", cornerRadius: 12)", p.text)],
             AnyView(bubble("Rounded", PVMessageStyle(backgroundColor: .systemOrange, font: .systemFont(ofSize: 17), cornerRadius: 12)))),
            ([("PVShowMessage", p.type), (".instance.", p.text), ("showMessage", p.type), ("(text: ", p.text), ("\"From UIKit\"", p.string), (")", p.text)],
             AnyView(bubble("From UIKit", Styles.standard(17)))),
        ]
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.offset) { i, row in
                HStack {
                    CodeLine(parts: row.0).frame(width: 800, alignment: .leading)
                    Spacer()
                    row.1.frame(width: 260)
                }
                .padding(.horizontal, 32).frame(height: 76)
                if i < rows.count - 1 { Rectangle().fill(p.stroke).frame(height: 1) }
            }
        }
        .background(p.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(p.stroke))
        .padding(4)
        .frame(width: 1152)
    }
}
