import Foundation

enum Schedule {
    static func slots(queue: [Block], currentRemaining: TimeInterval, now: Date, meetings: [Meeting]) -> [Slot] {
        var cursor = now
        return queue.enumerated().map { index, block in
            let interval = DateInterval(start: cursor, duration: index == 0 ? currentRemaining : block.duration)
            cursor = interval.end
            let conflict = meetings.first { $0.start < interval.end && $0.end > interval.start }
            return Slot(block: block, interval: interval, conflict: conflict)
        }
    }
}
