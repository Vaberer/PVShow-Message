import Foundation

/// A message waiting in the queue or on screen.
public struct PVMessage: Identifiable, Hashable, Sendable {
    public let id: UUID
    /// The text shown in the message. It can have more lines.
    public var text: String
    /// Returned to you when the message is tapped.
    public var identifier: String?

    public init(text: String, identifier: String? = nil) {
        self.id = UUID()
        self.text = text
        self.identifier = identifier
    }
}

/// The edge of the screen the message comes from.
public enum PVMessagePosition: Sendable, Hashable {
    case top
    case bottom
}

/// Messages are shown one at a time: a new message waits until the one on screen is gone.
struct MessageQueue: Sendable {
    private(set) var current: PVMessage?
    private(set) var pending: [PVMessage] = []

    /// Adds a message. Returns it when it can be shown right away, `nil` when it has to wait.
    mutating func enqueue(_ message: PVMessage) -> PVMessage? {
        guard current == nil else {
            pending.append(message)
            return nil
        }
        current = message
        return message
    }

    /// The message on screen is gone. Returns the next one to show, if any.
    mutating func finishCurrent() -> PVMessage? {
        current = pending.isEmpty ? nil : pending.removeFirst()
        return current
    }

    /// Removes the waiting messages. The message on screen finishes its animation.
    mutating func removePending() {
        pending.removeAll()
    }
}

/// Shows queued messages one after another with a presenter that returns when its message is gone.
@MainActor
final class MessageScheduler {
    private var queue = MessageQueue()
    private let present: @MainActor (PVMessage) async -> Void

    /// Runs while messages are being shown. Tests await it.
    private(set) var task: Task<Void, Never>?

    init(present: @escaping @MainActor (PVMessage) async -> Void) {
        self.present = present
    }

    var current: PVMessage? { queue.current }
    var pending: [PVMessage] { queue.pending }

    func show(_ message: PVMessage) {
        guard let first = queue.enqueue(message) else { return }
        task = Task { await run(from: first) }
    }

    func removePending() {
        queue.removePending()
    }

    private func run(from first: PVMessage) async {
        var next: PVMessage? = first
        while let message = next {
            await present(message)
            next = queue.finishCurrent()
        }
    }
}

extension TimeInterval {
    /// Sleeps for this many seconds. Negative values do not sleep.
    func sleep() async {
        guard self > 0 else { return }
        try? await Task.sleep(nanoseconds: UInt64(self * 1_000_000_000))
    }
}
