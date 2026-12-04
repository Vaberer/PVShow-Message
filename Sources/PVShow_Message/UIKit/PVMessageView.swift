#if canImport(UIKit)
import UIKit

/// The view of one message: a label in a rounded box.
final class PVMessageView: UIView {
    let message: PVMessage
    let label = UILabel()
    private let borderColor: UIColor
    var onTap: (() -> Void)?

    init(message: PVMessage, style: PVMessageStyle) {
        self.message = message
        self.borderColor = style.borderColor
        super.init(frame: .zero)

        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = style.backgroundColor
        layer.cornerRadius = style.cornerRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = style.borderWidth
        layer.masksToBounds = true

        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = message.text
        label.font = style.font
        label.adjustsFontForContentSizeCategory = true
        label.textColor = style.textColor
        label.textAlignment = .center
        label.numberOfLines = 0
        addSubview(label)

        let padding = style.padding
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: padding),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -padding),
            label.topAnchor.constraint(equalTo: topAnchor, constant: padding),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -padding),
        ])

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))

        isAccessibilityElement = true
        accessibilityLabel = message.text
        accessibilityTraits = [.staticText, .button]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    @objc func handleTap() {
        onTap?()
    }

    override func accessibilityActivate() -> Bool {
        onTap?()
        return true
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        // A CGColor does not follow light and dark mode by itself.
        layer.borderColor = borderColor.resolvedColor(with: traitCollection).cgColor
    }
}
#endif
