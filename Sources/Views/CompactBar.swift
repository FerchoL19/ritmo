import SwiftUI

struct CompactBar: View {
    @Binding var compact: Bool
    @Environment(TimerStore.self) private var store
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        if let current = store.current {
            bar
                .contextMenu { CurrentBlockMenu(store: store) }
                .swipeToDelete { store.remove(current.id) }
                .id(current.id)
        } else {
            bar
        }
    }

    private var bar: some View {
        let lowTime = store.isRunning && store.remaining <= Timing.lowTime
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.current?.title ?? "Sin bloques")
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                if let subtitle {
                    Text(subtitle.text)
                        .font(.system(size: 11, weight: subtitle.urgent ? .semibold : .regular))
                        .foregroundStyle(subtitle.urgent ? Color.orange : Color.secondary)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 6)
            if store.current != nil {
                Text(Format.countdown(store.remaining))
                    .font(.system(size: 22, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(lowTime ? Color.orange : Color.primary)
                    .contentTransition(.numericText(countsDown: true))
                    .animation(.snappy, value: Int(store.remaining.rounded(.up)))
                RoundButton(
                    symbol: store.isRunning ? "pause.fill" : "play.fill",
                    size: 32,
                    prominent: true,
                    help: store.isRunning ? "Pausar" : "Empezar"
                ) { store.toggle() }
            }
            IconButton(symbol: "arrow.up.left.and.arrow.down.right", help: "Expandir") {
                compact = false
            }
        }
        .padding(.vertical, 6)
        .frame(maxHeight: .infinity)
        .contentShape(Rectangle())
    }

    private var subtitle: (text: String, urgent: Bool)? {
        let now = store.now
        if let meeting = calendar.nextMeeting(after: now) {
            if meeting.start <= now { return ("En reu: \(meeting.title)", false) }
            let wait = meeting.start.timeIntervalSince(now)
            if wait <= Timing.meetingLead { return ("\(meeting.title) \(Format.until(wait))", true) }
        }
        if let next = store.queue.dropFirst().first {
            return ("Sigue: \(next.title)", false)
        }
        return nil
    }
}
