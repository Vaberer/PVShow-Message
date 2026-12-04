import PVShow_Message
import SwiftUI

@main
struct PVShowMessageExampleApp: App {
    init() {
        ReadmeImages.renderIfRequested()
    }

    @State private var tab = ProcessInfo.processInfo.arguments.contains("-uikit") ? 1 : 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $tab) {
                SwiftUIExamplesView()
                    .tabItem { Label("SwiftUI", systemImage: "swift") }
                    .tag(0)
                UIKitExamplesView()
                    .ignoresSafeArea()
                    .tabItem { Label("UIKit", systemImage: "square.stack.3d.up") }
                    .tag(1)
            }
        }
    }
}
