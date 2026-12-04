#if canImport(UIKit)
import Testing
import UIKit
@testable import PVShow_Message

@MainActor
@Suite("UIKit")
struct UIKitTests {

    final class Delegate: PVShowMessageDelegate {
        var tapped: [String?] = []
        func didTapToMessage(_ identifier: String?) { tapped.append(identifier) }
    }

    /// A presenter with its own window and short animations.
    func makePresenter() -> (PVShowMessage, UIWindow) {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIViewController()
        window.makeKeyAndVisible()
        let presenter = PVShowMessage()
        presenter.window = window
        presenter.style.animationDuration = 0.01
        presenter.style.displayDuration = 0.01
        return (presenter, window)
    }

    func messageViews(in window: UIWindow) -> [PVMessageView] {
        window.subviews.compactMap { $0 as? PVMessageView }
    }

    @Test func showsOneMessageAtATime() async {
        let (presenter, window) = makePresenter()
        presenter.showMessage(text: "First")
        presenter.showMessage(text: "Second", identifier: "2")
        #expect(presenter.isShowingMessage)
        #expect(presenter.pendingMessages.map(\.text) == ["Second"])

        await Task.yield()
        let views = messageViews(in: window)
        #expect(views.count == 1)
        #expect(views.first?.label.text == "First")
        #expect(views.first?.accessibilityLabel == "First")

        await presenter.scheduler.task?.value
        #expect(!presenter.isShowingMessage)
        #expect(messageViews(in: window).isEmpty)
    }

    @Test func waitsForTheAnimationBeforeRemovingTheMessage() async {
        let (presenter, window) = makePresenter()
        presenter.style.animationDuration = 0.4
        presenter.style.displayDuration = 0
        presenter.showMessage(text: "Animated")
        try? await Task.sleep(nanoseconds: 200_000_000)
        #expect(messageViews(in: window).count == 1)
        await presenter.scheduler.task?.value
        #expect(messageViews(in: window).isEmpty)
    }

    @Test func tapCallsDelegateAndClosure() async {
        let (presenter, window) = makePresenter()
        let delegate = Delegate()
        var tapped: [String?] = []
        presenter.delegate = delegate
        presenter.onTap = { tapped.append($0) }

        presenter.showMessage(text: "Tap me", identifier: "id")
        await Task.yield()
        messageViews(in: window).first?.handleTap()
        #expect(delegate.tapped == ["id"])
        #expect(tapped == ["id"])

        await presenter.scheduler.task?.value
    }

    @Test func delegateIsWeak() {
        let presenter = PVShowMessage()
        var delegate: Delegate? = Delegate()
        presenter.delegate = delegate
        delegate = nil
        #expect(presenter.delegate == nil)
    }

    @Test func removeAllMessagesKeepsTheCurrentOne() async {
        let (presenter, _) = makePresenter()
        presenter.showMessage(text: "A")
        presenter.showMessage(text: "B")
        presenter.showMessage(text: "C")
        presenter.removeAllMessages()
        #expect(presenter.isShowingMessage)
        #expect(presenter.pendingMessages.isEmpty)
        await presenter.scheduler.task?.value
        #expect(!presenter.isShowingMessage)
    }

    @Test func messageIsBelowTheSafeAreaAndNotTooWide() async {
        let (presenter, window) = makePresenter()
        presenter.style.animationDuration = 0
        presenter.style.displayDuration = 1
        presenter.showMessage(text: String(repeating: "A long message that wraps. ", count: 10))
        try? await Task.sleep(nanoseconds: 100_000_000)
        let view = try! #require(messageViews(in: window).first)
        #expect(view.frame.width <= 300)
        #expect(view.frame.minY >= window.safeAreaInsets.top + 10 - 0.5)
        #expect(view.frame.midX == window.bounds.midX)
        presenter.removeAllMessages()
        await presenter.scheduler.task?.value
    }

    @Test func styleIsApplied() {
        var style = PVMessageStyle()
        style.backgroundColor = .red
        style.textColor = .yellow
        style.cornerRadius = 12
        style.borderWidth = 2
        let view = PVMessageView(message: PVMessage(text: "A"), style: style)
        #expect(view.backgroundColor == .red)
        #expect(view.label.textColor == .yellow)
        #expect(view.layer.cornerRadius == 12)
        #expect(view.layer.borderWidth == 2)
        #expect(view.label.numberOfLines == 0)
    }

    @available(*, deprecated)
    @Test func oneXPropertiesForwardToTheStyle() {
        let saved = PVShowMessage.instance.style
        defer { PVShowMessage.instance.style = saved }

        PVShowMessage.cBackgroundColor = .black
        PVShowMessage.cTextColor = .green
        PVShowMessage.cCornerRadius = 0
        PVShowMessage.cFont = .systemFont(ofSize: 20)
        PVShowMessage.cBorderWidth = 3
        PVShowMessage.cBorderColor = .blue
        PVShowMessage.cPositionFromEdge = 200
        PVShowMessage.cExtraShowTimeForMessage = 3
        PVShowMessage.cInitialPosition = .bottom
        PVShowMessage.cAnimationDuration = 1.5

        let style = PVShowMessage.instance.style
        #expect(style.backgroundColor == .black)
        #expect(style.textColor == .green)
        #expect(style.cornerRadius == 0)
        #expect(style.font.pointSize == 20)
        #expect(style.borderWidth == 3)
        #expect(style.borderColor == .blue)
        #expect(style.distanceFromEdge == 200)
        #expect(style.displayDuration == 3)
        #expect(style.position == .bottom)
        #expect(style.animationDuration == 1.5)
        #expect(PVShowMessage.cInitialPosition == PVShowMessage.InitialPosition.bottom)
    }
}
#endif
