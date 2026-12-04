#if canImport(UIKit)
import UIKit

/// Receives taps on messages shown by ``PVShowMessage``.
@MainActor
public protocol PVShowMessageDelegate: AnyObject {
    func didTapToMessage(_ identifier: String?)
}

/// Shows messages over the whole window, one after another, from UIKit or anywhere else.
///
/// ```swift
/// PVShowMessage.instance.showMessage(text: "All data has been updated")
/// ```
///
/// In SwiftUI you can use `@Environment(\.showMessage)` instead, see ``ShowMessageAction``.
@MainActor
public final class PVShowMessage {

    /// The shared instance. It shows messages in the key window.
    public static let instance = PVShowMessage()

    /// How the messages look. Changes apply to the next message.
    public var style = PVMessageStyle()

    /// Called when a message is tapped, with its identifier.
    public weak var delegate: PVShowMessageDelegate?

    /// Called when a message is tapped, with its identifier. Called after the delegate.
    public var onTap: (@MainActor (String?) -> Void)?

    /// The window to show the messages in. `nil` means the key window of the active scene.
    public var window: UIWindow?

    /// `true` while a message is on screen.
    public var isShowingMessage: Bool { scheduler.current != nil }

    /// The messages waiting to be shown.
    public var pendingMessages: [PVMessage] { scheduler.pending }

    private(set) lazy var scheduler = MessageScheduler { [unowned self] message in
        await self.present(message)
    }

    public init() {}

    /// Shows a message. If another message is on screen, it waits until that one is gone.
    /// - Parameters:
    ///   - text: The text of the message.
    ///   - identifier: Returned to the delegate and ``onTap`` when the message is tapped.
    public func showMessage(text: String, identifier: String? = nil) {
        scheduler.show(PVMessage(text: text, identifier: identifier))
    }

    /// Removes the messages that wait to be shown. The message on screen finishes.
    public func removeAllMessages() {
        scheduler.removePending()
    }

    func didTap(_ message: PVMessage) {
        delegate?.didTapToMessage(message.identifier)
        onTap?(message.identifier)
    }

    // MARK: - Presentation

    private func present(_ message: PVMessage) async {
        guard let window = window ?? Self.keyWindow() else { return }
        let style = style
        let reduceMotion = UIAccessibility.isReduceMotionEnabled

        let view = PVMessageView(message: message, style: style)
        view.onTap = { [weak self] in self?.didTap(message) }
        window.addSubview(view)

        let guide = window.safeAreaLayoutGuide
        let shown: NSLayoutConstraint
        let hidden: NSLayoutConstraint
        switch style.position {
        case .top:
            shown = view.topAnchor.constraint(equalTo: guide.topAnchor, constant: style.distanceFromEdge)
            hidden = view.bottomAnchor.constraint(equalTo: window.topAnchor)
        case .bottom:
            shown = view.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -style.distanceFromEdge)
            hidden = view.topAnchor.constraint(equalTo: window.bottomAnchor)
        }
        NSLayoutConstraint.activate([
            view.centerXAnchor.constraint(equalTo: window.centerXAnchor),
            view.widthAnchor.constraint(lessThanOrEqualToConstant: style.maxWidth),
            view.leadingAnchor.constraint(greaterThanOrEqualTo: guide.leadingAnchor, constant: 16),
            view.heightAnchor.constraint(lessThanOrEqualTo: guide.heightAnchor, constant: -2 * style.distanceFromEdge),
            reduceMotion ? shown : hidden,
        ])
        if reduceMotion { view.alpha = 0 }
        window.layoutIfNeeded()

        UIAccessibility.post(notification: .announcement, argument: message.text)

        // Come in
        if reduceMotion {
            await Self.animate(duration: min(style.animationDuration, 0.3)) {
                view.alpha = 1
            }
        } else {
            hidden.isActive = false
            shown.isActive = true
            await Self.animate(duration: style.animationDuration, spring: true) {
                window.layoutIfNeeded()
            }
        }

        await style.displayDuration.sleep()

        // Go away
        if reduceMotion {
            await Self.animate(duration: 0.3) {
                view.alpha = 0
            }
        } else {
            shown.isActive = false
            hidden.isActive = true
            await Self.animate(duration: PVMessageStyle.dismissDuration) {
                view.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
                window.layoutIfNeeded()
            }
        }
        view.removeFromSuperview()
    }

    /// Runs a UIKit animation and returns when it has finished.
    private static func animate(duration: TimeInterval, spring: Bool = false, _ animations: @escaping @MainActor () -> Void) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            if spring {
                UIView.animate(
                    withDuration: duration, delay: 0,
                    usingSpringWithDamping: 0.5, initialSpringVelocity: 10,
                    options: [.allowUserInteraction, .curveEaseOut],
                    animations: animations,
                    completion: { _ in continuation.resume() }
                )
            } else {
                UIView.animate(
                    withDuration: duration, delay: 0,
                    options: [.allowUserInteraction],
                    animations: animations,
                    completion: { _ in continuation.resume() }
                )
            }
        }
    }

    private static func keyWindow() -> UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
    }
}

// MARK: - 1.x API

extension PVShowMessage {

    @available(*, deprecated, renamed: "PVMessagePosition")
    public typealias InitialPosition = PVMessagePosition

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.backgroundColor")
    public static var cBackgroundColor: UIColor {
        get { instance.style.backgroundColor }
        set { instance.style.backgroundColor = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.textColor")
    public static var cTextColor: UIColor {
        get { instance.style.textColor }
        set { instance.style.textColor = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.cornerRadius")
    public static var cCornerRadius: CGFloat {
        get { instance.style.cornerRadius }
        set { instance.style.cornerRadius = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.font")
    public static var cFont: UIFont {
        get { instance.style.font }
        set { instance.style.font = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.borderWidth")
    public static var cBorderWidth: CGFloat {
        get { instance.style.borderWidth }
        set { instance.style.borderWidth = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.borderColor")
    public static var cBorderColor: UIColor {
        get { instance.style.borderColor }
        set { instance.style.borderColor = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.distanceFromEdge, now measured from the safe area")
    public static var cPositionFromEdge: CGFloat {
        get { instance.style.distanceFromEdge }
        set { instance.style.distanceFromEdge = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.position")
    public static var cInitialPosition: PVMessagePosition {
        get { instance.style.position }
        set { instance.style.position = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.displayDuration")
    public static var cExtraShowTimeForMessage: Double {
        get { instance.style.displayDuration }
        set { instance.style.displayDuration = newValue }
    }

    @available(*, deprecated, message: "Use PVShowMessage.instance.style.animationDuration")
    public static var cAnimationDuration: Double {
        get { instance.style.animationDuration }
        set { instance.style.animationDuration = newValue }
    }
}
#endif
