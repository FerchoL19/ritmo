import SwiftUI

struct CurrentCard: View {
    @Environment(TimerStore.self) private var store
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        if let current = store.current {
            card { active(current) }
                .contextMenu { CurrentBlockMenu(store: store) }
                .swipeToDelete { store.remove(current.id) }
                .id(current.id)
        } else {
            card { empty }
        }
    }

    private func card<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(radius: 18)
    }

    private func active(_ block: Block) -> some View {
        let lowTime = store.isRunning && store.remaining <= Timing.lowTime
        let conflict = store.slots(meetings: calendar.meetings).first?.conflict
        return VStack(alignment: .leading, spacing: 8) {
            SectionLabel(title: "Ahora", trailing: status)
            Text(block.title)
                .font(.system(size: 16, weight: .semibold))
                .lineLimit(2)
            Text(Format.countdown(store.remaining))
                .font(.system(size: 54, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(lowTime ? Color.orange : Color.primary)
                .contentTransition(.numericText(countsDown: true))
                .animation(.snappy, value: Int(store.remaining.rounded(.up)))
            ProgressBar(value: store.progress, tint: lowTime ? .orange : .accentColor)
            if let conflict {
                ConflictLabel(meeting: conflict)
            }
            HStack(spacing: 8) {
                RoundButton(
                    symbol: store.isRunning ? "pause.fill" : "play.fill",
                    size: 42,
                    prominent: true,
                    help: store.isRunning ? "Pausar" : "Empezar"
                ) { store.toggle() }
                PillButton(title: "+\(Timing.extraMinutes) min", help: "Sumar \(Timing.extraMinutes) minutos a este bloque") {
                    store.addExtraTime()
                }
                RoundButton(symbol: "forward.end.fill", help: "Terminar y pasar al siguiente") {
                    store.skip()
                }
                Spacer()
                RoundButton(symbol: "trash", help: "Eliminar este bloque") {
                    store.remove(block.id)
                }
            }
            .padding(.top, 4)
        }
    }

    private var status: String {
        guard let current = store.current else { return "" }
        let state = store.isRunning
            ? "termina \(Format.clock(store.now.addingTimeInterval(store.remaining)))"
            : store.hasStarted ? "en pausa" : "sin empezar"
        return "\(Format.minutes(current.minutes)) · \(state)"
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 6) {
            SectionLabel(title: store.finished.isEmpty ? "Arma tu día" : "Todo listo")
            Text(store.finished.isEmpty ? "Escribe abajo un bloque con su tiempo y Enter." : "Terminaste \(store.finished.count) bloques.")
                .font(.system(size: 14, weight: .medium))
            Text("Ej: «Correos 25», «Ads 1h30», «Almuerzo 45»")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
    }
}
