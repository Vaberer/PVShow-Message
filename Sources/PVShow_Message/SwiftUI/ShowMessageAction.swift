#if canImport(UIKit)
import SwiftUI

/// Shows a message, read it from the environment:
///
/// ```swift
/// @Environment(\.showMessage) private var showMessage
///
/// Button("Save") {
///     showMessage("Saved", identifier: "saved")
/// }
/// ```
///
/// Inside a view with ``SwiftUI/View/showsMessages(style:onTap:)`` the message is shown over that view.
/// Elsewhere it is shown over the window by ``PVShowMessage/instance``.
public struct ShowMessageAction: Sendable {
    private let show: @MainActor @Sendable (PVMessage) -> Void
    private let removeAll: @MainActor @Sendable () -> Void

    init(
        show: @escaping @MainActor @Sendable (PVMessage) -> Void,
        removeAll: @escaping @MainActor @Sendable () -> Void
    ) {
        self.show = show
        self.removeAll = removeAll
    }

    /// Shows a message. If another message is on screen, it waits until that one is gone.
    @MainActor
    public func callAsFunction(_ text: String, identifier: String? = nil) {
        show(PVMessage(text: text, identifier: identifier))
    }

    /// Removes the messages that wait to be shown. The message on screen finishes.
    @MainActor
    public func removeAllMessages() {
        removeAll()
    }

    /// Shows the messages over the window with ``PVShowMessage/instance``.
    static let window = ShowMessageAction(
        show: { PVShowMessage.instance.showMessage(text: $0.text, identifier: $0.identifier) },
        removeAll: { PVShowMessage.instance.removeAllMessages() }
    )
}

extension EnvironmentValues {
    /// Shows a message. See ``ShowMessageAction``.
    @Entry public var showMessage: ShowMessageAction = .window
}
#endif
