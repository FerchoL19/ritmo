import SwiftUI

struct ScheduleList: View {
    @Environment(TimerStore.self) private var store
    @Environment(CalendarService.self) private var calendar
    @State private var drag: RowDrag?

    private func reorderGesture(for id: UUID) -> some Gesture {
        DragGesture(minimumDistance: Swipe.reorderMinDistance)
            .onChanged { value in
                drag = RowDrag(id: id, offset: value.translation.height)
            }
            .onEnded { value in
                store.moveUpcoming(id, by: Int((value.translation.height / Swipe.rowPitch).rounded()))
                drag = nil
            }
    }

    var body: some View {
        let slots = store.slots(meetings: calendar.meetings)
        let upcoming = Array(slots.dropFirst())
        let laterMeetings = Array(calendar.meetings.filter { $0.end > store.now }.dropFirst())
        let isEmpty = upcoming.isEmpty && laterMeetings.isEmpty && store.finished.isEmpty

        ScrollView {
            LazyVStack(alignment: .leading, spacing: 6) {
                if let last = slots.last, !upcoming.isEmpty {
                    SectionLabel(title: "Siguiente", trailing: "todo termina \(Format.clock(last.interval.end))")
                        .padding(.top, 2)
                    ForEach(upcoming) { slot in
                        let isDragging = drag?.id == slot.block.id
                        UpcomingRow(slot: slot)
                            .swipeToDelete { store.remove(slot.block.id) }
                            .offset(y: isDragging ? drag?.offset ?? 0 : 0)
                            .scaleEffect(isDragging ? 1.02 : 1)
                            .shadow(color: .black.opacity(isDragging ? 0.3 : 0), radius: 8, y: 4)
                            .zIndex(isDragging ? 1 : 0)
                            .gesture(reorderGesture(for: slot.block.id))
                    }
                }
                if !laterMeetings.isEmpty {
                    SectionLabel(title: "Más tarde en el calendario")
                        .padding(.top, 8)
                    ForEach(laterMeetings) { meeting in
                        MeetingRow(meeting: meeting)
                    }
                }
                if !store.finished.isEmpty {
                    SectionLabel(title: "Hecho · \(store.finished.count)")
                        .padding(.top, 8)
                    ForEach(store.finished.reversed()) { block in
                        FinishedRow(block: block)
                            .swipeToDelete { store.remove(block.id) }
                    }
                }
            }
        }
        .scrollIndicators(.never)
        .overlay {
            if isEmpty {
                Text("Lo que agregues aparece acá, en orden.\nArrastra para reordenar.")
                    .font(.system(size: 12))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

private struct UpcomingRow: View {
    let slot: Slot
    @Environment(TimerStore.self) private var store
    @State private var hovering = false

    var body: some View {
        HStack(spacing: 10) {
            Text(Format.clock(slot.interval.start))
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 38, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(slot.block.title)
                    .font(.system(size: 13, weight: .medium))
                    .lineLimit(1)
                if let conflict = slot.conflict {
                    ConflictLabel(meeting: conflict)
                }
            }
            Spacer(minLength: 6)
            if hovering {
                IconButton(symbol: "play.fill", help: "Empezar ahora") { store.startNow(slot.block.id) }
                IconButton(symbol: "xmark", help: "Eliminar") { store.remove(slot.block.id) }
            } else {
                Text(Format.minutes(slot.block.minutes))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 38)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.primary.opacity(hovering ? 0.09 : 0.045)))
        .contentShape(Rectangle())
        .onHover { hovering = $0 }
        .contextMenu {
            Button("Empezar ahora") { store.startNow(slot.block.id) }
            Button("+\(Timing.extraMinutes) min") { store.changeMinutes(of: slot.block.id, by: Timing.extraMinutes) }
            Button("−\(Timing.extraMinutes) min") { store.changeMinutes(of: slot.block.id, by: -Timing.extraMinutes) }
            Divider()
            Button("Eliminar", role: .destructive) { store.remove(slot.block.id) }
        }
    }
}

private struct MeetingRow: View {
    let meeting: Meeting

    var body: some View {
        HStack(spacing: 10) {
            Capsule().fill(meeting.color).frame(width: 3, height: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(meeting.title)
                    .font(.system(size: 12.5, weight: .medium))
                    .lineLimit(1)
                Text("\(Format.range(meeting.start, meeting.end)) · \(meeting.account)")
                    .font(.system(size: 11))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 6)
            if let url = meeting.joinURL {
                JoinButton(url: url)
            }
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 38)
    }
}

private struct FinishedRow: View {
    let block: Block
    @Environment(TimerStore.self) private var store

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green.opacity(0.8))
            Text(block.title)
                .font(.system(size: 12.5))
                .strikethrough(color: .secondary)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Text(Format.minutes(block.minutes))
                .font(.system(size: 11))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 28)
        .contextMenu {
            Button("Repetir") { store.repeatBlock(block) }
            Button("Eliminar", role: .destructive) { store.remove(block.id) }
        }
    }
}
