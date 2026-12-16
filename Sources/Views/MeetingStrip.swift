import AppKit
import SwiftUI

struct MeetingStrip: View {
    @Environment(CalendarService.self) private var calendar
    @Environment(TimerStore.self) private var store

    var body: some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: 14)
    }

    @ViewBuilder
    private var content: some View {
        switch calendar.access {
        case .notDetermined:
            Button {
                Task { await calendar.connect() }
            } label: {
                Label("Conectar Google Calendar", systemImage: "calendar.badge.plus")
                    .font(.system(size: 12, weight: .semibold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        case .denied:
            HStack {
                Label("Sin acceso al calendario", systemImage: "calendar")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Dar acceso") { NSWorkspace.shared.open(SystemLinks.calendarPrivacy) }
                    .buttonStyle(.plain)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
        case .granted:
            if let meeting = calendar.nextMeeting(after: store.now) {
                NextMeetingRow(meeting: meeting, now: store.now)
            } else {
                Label("Sin reuniones el resto del día", systemImage: "calendar")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct NextMeetingRow: View {
    let meeting: Meeting
    let now: Date

    var body: some View {
        let ongoing = meeting.start <= now
        let soon = !ongoing && meeting.start.timeIntervalSince(now) <= Timing.meetingLead
        HStack(spacing: 10) {
            Capsule().fill(meeting.color).frame(width: 3, height: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(meeting.title)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
                Text(ongoing
                     ? "Ahora · hasta \(Format.clock(meeting.end))"
                     : "\(Format.range(meeting.start, meeting.end)) · \(Format.until(meeting.start.timeIntervalSince(now)))")
                    .font(.system(size: 11, weight: soon ? .semibold : .regular))
                    .monospacedDigit()
                    .foregroundStyle(soon ? Color.orange : ongoing ? Color.green : Color.secondary)
            }
            Spacer(minLength: 6)
            if let url = meeting.joinURL {
                JoinButton(url: url)
            }
        }
        .padding(soon ? 4 : 0)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.orange.opacity(soon ? 0.16 : 0)))
    }
}
