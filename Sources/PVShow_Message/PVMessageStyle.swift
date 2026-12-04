#if canImport(UIKit)
import UIKit

/// How a message looks and moves. The same style works for UIKit and SwiftUI.
public struct PVMessageStyle: Sendable {
    public var backgroundColor: UIColor
    public var textColor: UIColor
    /// The default follows Dynamic Type.
    public var font: UIFont
    public var cornerRadius: CGFloat
    public var borderWidth: CGFloat
    public var borderColor: UIColor
    /// Space between the text and the edge of the message.
    public var padding: CGFloat
    /// The widest a message gets before the text wraps.
    public var maxWidth: CGFloat
    /// The edge the message comes from.
    public var position: PVMessagePosition
    /// Distance from the safe area at the top or bottom.
    public var distanceFromEdge: CGFloat
    /// How long the message takes to come in, in seconds.
    public var animationDuration: TimeInterval
    /// How long the message stays after it came in, in seconds.
    public var displayDuration: TimeInterval

    public init(
        backgroundColor: UIColor = UIColor(white: 0, alpha: 0.8),
        textColor: UIColor = .white,
        font: UIFont = .preferredFont(forTextStyle: .body),
        cornerRadius: CGFloat = 5,
        borderWidth: CGFloat = 0,
        borderColor: UIColor = .clear,
        padding: CGFloat = 8,
        maxWidth: CGFloat = 300,
        position: PVMessagePosition = .top,
        distanceFromEdge: CGFloat = 10,
        animationDuration: TimeInterval = 1,
        displayDuration: TimeInterval = 0.5
    ) {
        self.backgroundColor = backgroundColor
        self.textColor = textColor
        self.font = font
        self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth
        self.borderColor = borderColor
        self.padding = padding
        self.maxWidth = maxWidth
        self.position = position
        self.distanceFromEdge = distanceFromEdge
        self.animationDuration = animationDuration
        self.displayDuration = displayDuration
    }

    /// How long the message takes to go away, in seconds.
    static let dismissDuration: TimeInterval = 0.5
}
#endif
