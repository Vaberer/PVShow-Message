#if canImport(UIKit)
import SwiftUI

extension View {
    /// Shows the messages sent with `@Environment(\.showMessage)` from this view and its children
    /// over this view, one after another.
    ///
    /// ```swift
    /// ContentView()
    ///     .showsMessages { identifier in
    ///         print("Tapped \(identifier ?? "")")
    ///     }
    /// ```
    /// - Parameters:
    ///   - style: How the messages look.
    ///   - onTap: Called with the identifier when a message is tapped.
    public func showsMessages(
        style: PVMessageStyle = PVMessageStyle(),
        onTap: (@MainActor (String?) -> Void)? = nil
    ) -> some View {
        modifier(ShowsMessagesModifier(style: style, onTap: onTap))
    }
}

/// Drives the messages of one ``SwiftUI/View/showsMessages(style:onTap:)``.
@MainActor
final class MessageCenter: ObservableObject {
    @Published private(set) var visible: PVMessage?
    var style = PVMessageStyle()

    private(set) lazy var scheduler = MessageScheduler { [unowned self] message in
        await self.present(message)
    }

    func show(_ message: PVMessage, style: PVMessageStyle) {
        self.style = style
        scheduler.show(message)
    }

    private func present(_ message: PVMessage) async {
        UIAccessibility.post(notification: .announcement, argument: message.text)
        visible = message
        await (style.animationDuration + style.displayDuration).sleep()
        visible = nil
        await PVMessageStyle.dismissDuration.sleep()
    }
}

struct ShowsMessagesModifier: ViewModifier {
    let style: PVMessageStyle
    let onTap: (@MainActor (String?) -> Void)?

    @StateObject private var center = MessageCenter()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .overlay(alignment: style.position == .top ? .top : .bottom) {
                ZStack {
                    if let message = center.visible {
                        PVMessageBubble(message: message, style: style) {
                            onTap?(message.identifier)
                        }
                        .padding(.horizontal, 16)
                        .padding(style.position == .top ? .top : .bottom, style.distanceFromEdge)
                        .transition(transition)
                        .id(message.id)
                    }
                }
                .animation(animation, value: center.visible)
            }
            .environment(\.showMessage, action)
    }

    private var action: ShowMessageAction {
        let center = center
        let style = style
        return ShowMessageAction(
            show: { center.show($0, style: style) },
            removeAll: { center.scheduler.removePending() }
        )
    }

    private var transition: AnyTransition {
        reduceMotion ? .opacity : .move(edge: style.position == .top ? .top : .bottom).combined(with: .opacity)
    }

    private var animation: Animation {
        if reduceMotion { return .easeInOut(duration: 0.3) }
        return .spring(response: min(style.animationDuration, 0.6), dampingFraction: 0.6)
    }
}

/// The SwiftUI view of one message. It looks like the UIKit one.
public struct PVMessageBubble: View {
    let message: PVMessage
    let style: PVMessageStyle
    let onTap: () -> Void

    /// Use it to show a message your own way, for example in a list of past messages.
    public init(message: PVMessage, style: PVMessageStyle = PVMessageStyle(), onTap: @escaping () -> Void = {}) {
        self.message = message
        self.style = style
        self.onTap = onTap
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: style.cornerRadius, style: .continuous)
        Text(message.text)
            .font(Font(style.font as CTFont))
            .foregroundColor(Color(uiColor: style.textColor))
            .multilineTextAlignment(.center)
            .padding(style.padding)
            .background(Color(uiColor: style.backgroundColor), in: shape)
            .overlay(shape.strokeBorder(Color(uiColor: style.borderColor), lineWidth: style.borderWidth))
            .frame(maxWidth: style.maxWidth)
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(shape)
            .onTapGesture(perform: onTap)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
    }
}
#endif
