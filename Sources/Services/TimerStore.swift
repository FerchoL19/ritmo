import Foundation
import Observation

@MainActor @Observable
final class TimerStore {
    private(set) var queue: [Block]
    private(set) var finished: [Block]
    private(set) var now = Date()
    private var endsAt: Date?
    private var pausedRemaining: TimeInterval?
    @ObservationIgnored private var ticker: Timer?
    @ObservationIgnored private var activity: NSObjectProtocol?
    @ObservationIgnored private let persistence = StatePersistence()
    @ObservationIgnored var onAlarm: (() -> Void)?

    init() {
        let state = StatePersistence().load()
        queue = state.queue
        finished = Calendar.current.isDateInToday(state.savedAt) ? state.finished : []
        if let endsAt = state.endsAt, endsAt <= Date(), !queue.isEmpty {
            finished.append(queue.removeFirst())
        } else {
            endsAt = state.endsAt
            pausedRemaining = state.pausedRemaining
        }
        startTicker()
        syncActivity()
    }

    var current: Block? { queue.first }
    var isRunning: Bool { endsAt != nil }
    var hasStarted: Bool { endsAt != nil || pausedRemaining != nil }

    var remaining: TimeInterval {
        guard let current else { return 0 }
        if let endsAt { return max(0, endsAt.timeIntervalSince(now)) }
        return pausedRemaining ?? current.duration
    }

    var progress: Double {
        guard let current, current.duration > 0 else { return 0 }
        return min(1, max(0, 1 - remaining / current.duration))
    }

    func slots(meetings: [Meeting]) -> [Slot] {
        Schedule.slots(queue: queue, currentRemaining: remaining, now: now, meetings: meetings)
    }

    func add(_ parsed: ParsedBlock, startNow: Bool) {
        let block = Block(title: parsed.title, minutes: parsed.minutes)
        if startNow {
            queue.insert(block, at: 0)
            restart(running: true)
        } else {
            queue.append(block)
        }
        afterChange()
    }

    func toggle() {
        guard current != nil else { return }
        now = Date()
        if let endsAt {
            pausedRemaining = max(0, endsAt.timeIntervalSince(now))
            self.endsAt = nil
        } else {
            endsAt = now.addingTimeInterval(remaining)
            pausedRemaining = nil
        }
        afterChange()
    }

    func skip() {
        guard !queue.isEmpty else { return }
        finishCurrent(withAlarm: false)
    }

    func addExtraTime() {
        guard !queue.isEmpty else { return }
        let extra = TimeInterval(Timing.extraMinutes * 60)
        queue[0].minutes += Timing.extraMinutes
        if let endsAt {
            self.endsAt = endsAt.addingTimeInterval(extra)
        } else if let pausedRemaining {
            self.pausedRemaining = pausedRemaining + extra
        }
        afterChange()
    }

    func startNow(_ id: UUID) {
        guard let index = queue.firstIndex(where: { $0.id == id }), index > 0 else { return }
        queue.insert(queue.remove(at: index), at: 0)
        restart(running: true)
        afterChange()
    }

    func changeMinutes(of id: UUID, by delta: Int) {
        guard let index = queue.firstIndex(where: { $0.id == id }), index > 0 else { return }
        queue[index].minutes = min(max(queue[index].minutes + delta, 1), Timing.maxMinutes)
        afterChange()
    }

    func moveUpcoming(_ id: UUID, by steps: Int) {
        guard let from = queue.firstIndex(where: { $0.id == id }), from > 0 else { return }
        let to = min(max(from + steps, 1), queue.count - 1)
        guard to != from else { return }
        queue.insert(queue.remove(at: from), at: to)
        afterChange()
    }

    func remove(_ id: UUID) {
        if current?.id == id {
            let wasRunning = isRunning
            queue.removeFirst()
            restart(running: wasRunning)
        } else {
            queue.removeAll { $0.id == id }
            finished.removeAll { $0.id == id }
        }
        afterChange()
    }

    func repeatBlock(_ block: Block) {
        add(ParsedBlock(title: block.title, minutes: block.minutes), startNow: false)
    }

    func clearFinished() {
        finished.removeAll()
        afterChange()
    }

    func clearAll() {
        queue.removeAll()
        finished.removeAll()
        restart(running: false)
        afterChange()
    }

    func persist() {
        persistence.save(SavedState(queue: queue, finished: finished, endsAt: endsAt, pausedRemaining: pausedRemaining))
    }

    private func tick() {
        now = Date()
        if isRunning, remaining <= 0 {
            finishCurrent(withAlarm: true)
        }
    }

    private func finishCurrent(withAlarm: Bool) {
        let wasRunning = isRunning
        finished.append(queue.removeFirst())
        restart(running: wasRunning)
        if withAlarm {
            AlarmPlayer.play(SoundSettings.blockEnd)
            onAlarm?()
        }
        afterChange()
    }

    private func restart(running: Bool) {
        now = Date()
        pausedRemaining = nil
        endsAt = running ? queue.first.map { now.addingTimeInterval($0.duration) } : nil
    }

    private func afterChange() {
        syncActivity()
        persist()
    }

    private func startTicker() {
        let timer = Timer(timeInterval: Timing.tick, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        ticker = timer
    }

    private func syncActivity() {
        if isRunning, activity == nil {
            activity = ProcessInfo.processInfo.beginActivity(
                options: .userInitiatedAllowingIdleSystemSleep,
                reason: "Ritmo: temporizador en curso"
            )
        } else if !isRunning, let activity {
            ProcessInfo.processInfo.endActivity(activity)
            self.activity = nil
        }
    }
}
