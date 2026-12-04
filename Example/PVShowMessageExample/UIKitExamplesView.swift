import PVShow_Message
import SwiftUI
import UIKit

/// The 1.x API: `PVShowMessage.instance` shows messages over the window.
struct UIKitExamplesView: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        UINavigationController(rootViewController: UIKitExamplesViewController())
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}
}

final class UIKitExamplesViewController: UIViewController, PVShowMessageDelegate {
    private var counter = 0
    private let tapLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit"
        navigationController?.navigationBar.prefersLargeTitles = true
        view.backgroundColor = .systemGroupedBackground

        let show = UIButton(configuration: .filled(), primaryAction: UIAction(title: "Show a message") { [weak self] _ in
            self?.showMessage()
        })
        let remove = UIButton(configuration: .bordered(), primaryAction: UIAction(title: "Remove waiting messages") { _ in
            PVShowMessage.instance.removeAllMessages()
        })
        tapLabel.text = "Tap a message"
        tapLabel.textColor = .secondaryLabel
        tapLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [show, remove, tapLabel])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        PVShowMessage.instance.delegate = self
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if ProcessInfo.processInfo.arguments.contains("-demo") {
            showMessage()
        }
    }

    private func showMessage() {
        counter += 1
        PVShowMessage.instance.showMessage(text: "All data has been updated \(counter)×", identifier: String(counter))
    }

    func didTapToMessage(_ identifier: String?) {
        tapLabel.text = "Tapped message \(identifier ?? "without identifier")"
    }
}
