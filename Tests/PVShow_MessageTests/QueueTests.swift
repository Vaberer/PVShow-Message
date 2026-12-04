import Testing
@testable import PVShow_Message

@Suite("Queue")
struct QueueTests {

    @Test func firstMessageIsShownRightAway() {
        var queue = MessageQueue()
        let a = PVMessage(text: "A")
        #expect(queue.enqueue(a) == a)
        #expect(queue.current == a)
        #expect(queue.pending.isEmpty)
    }

    @Test func messagesWaitInOrder() {
        var queue = MessageQueue()
        let a = PVMessage(text: "A"), b = PVMessage(text: "B"), c = PVMessage(text: "C")
        _ = queue.enqueue(a)
        #expect(queue.enqueue(b) == nil)
        #expect(queue.enqueue(c) == nil)
        #expect(queue.pending == [b, c])
        #expect(queue.finishCurrent() == b)
        #expect(queue.finishCurrent() == c)
        #expect(queue.finishCurrent() == nil)
        #expect(queue.current == nil)
    }

    @Test func removePendingKeepsTheCurrentMessage() {
        var queue = MessageQueue()
        let a = PVMessage(text: "A")
        _ = queue.enqueue(a)
        _ = queue.enqueue(PVMessage(text: "B"))
        queue.removePending()
        #expect(queue.current == a)
        #expect(queue.pending.isEmpty)
        #expect(queue.finishCurrent() == nil)
    }

    @Test func sameTextIsADifferentMessage() {
        #expect(PVMessage(text: "A") != PVMessage(text: "A"))
    }
}

@MainActor
@Suite("Scheduler")
struct SchedulerTests {

    /// Records the presented messages. Each presentation takes one task hop.
    final class Recorder {
        var shown: [String] = []
    }

    @Test func showsMessagesOneAfterAnother() async {
        let recorder = Recorder()
        let scheduler = MessageScheduler { message in
            recorder.shown.append(message.text)
            await Task.yield()
        }
        scheduler.show(PVMessage(text: "A"))
        scheduler.show(PVMessage(text: "B"))
        scheduler.show(PVMessage(text: "C"))
        #expect(scheduler.current?.text == "A")
        #expect(scheduler.pending.map(\.text) == ["B", "C"])

        await scheduler.task?.value
        #expect(recorder.shown == ["A", "B", "C"])
        #expect(scheduler.current == nil)
    }

    @Test func removePendingStopsAfterTheCurrentMessage() async {
        let recorder = Recorder()
        let scheduler = MessageScheduler { message in
            recorder.shown.append(message.text)
            await Task.yield()
        }
        scheduler.show(PVMessage(text: "A"))
        scheduler.show(PVMessage(text: "B"))
        scheduler.removePending()

        await scheduler.task?.value
        #expect(recorder.shown == ["A"])
    }

    @Test func startsAgainAfterTheQueueIsEmpty() async {
        let recorder = Recorder()
        let scheduler = MessageScheduler { message in
            recorder.shown.append(message.text)
        }
        scheduler.show(PVMessage(text: "A"))
        await scheduler.task?.value
        scheduler.show(PVMessage(text: "B"))
        await scheduler.task?.value
        #expect(recorder.shown == ["A", "B"])
    }
}
