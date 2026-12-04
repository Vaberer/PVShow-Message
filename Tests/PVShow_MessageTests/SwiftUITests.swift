#if canImport(UIKit)
import SwiftUI
import Testing
@testable import PVShow_Message

@MainActor
@Suite("SwiftUI")
struct SwiftUITests {

    @Test func centerShowsMessagesOneAfterAnother() async {
        let center = MessageCenter()
        let style = PVMessageStyle(animationDuration: 0.01, displayDuration: 0.01)
        center.show(PVMessage(text: "A"), style: style)
        center.show(PVMessage(text: "B"), style: style)
        await Task.yield()
        #expect(center.visible?.text == "A")
        #expect(center.scheduler.pending.map(\.text) == ["B"])

        await center.scheduler.task?.value
        #expect(center.visible == nil)
        #expect(center.scheduler.current == nil)
    }

    @Test func defaultActionUsesTheSharedInstance() async {
        let action = EnvironmentValues().showMessage
        let shared = PVShowMessage.instance
        action("Over the window", identifier: "w")
        action("Second")
        #expect(shared.isShowingMessage)
        action.removeAllMessages()
        #expect(shared.pendingMessages.isEmpty)
        await shared.scheduler.task?.value
    }

    @Test func modifierRendersInAHostingController() {
        let host = UIHostingController(rootView: Text("Content").showsMessages())
        host.view.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        host.view.layoutIfNeeded()
        #expect(host.view.bounds.width == 390)
    }
}
#endif
