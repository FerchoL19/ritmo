import AppKit
import SwiftUI

struct HeaderBar: View {
    @Binding var pinned: Bool
    @Binding var compact: Bool
    @Environment(TimerStore.self) private var store
    @Environment(CalendarService.self) private var calendar
    @State private var showCalendars = false
    @State private var refreshes = 0
    @AppStorage(StorageKeys.blockEndSound) private var blockEndSound = Sounds.blockEndOptions[0].id
    @AppStorage(StorageKeys.upcomingSound) private var upcomingSound = Sounds.upcomingOptions[0].id

    var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(store.isRunning ? Color.green : Color.secondary.opacity(0.4))
                    .frame(width: 7, height: 7)
                    .shadow(color: store.isRunning ? .green.opacity(0.8) : .clear, radius: 4)
                Text("Ritmo")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                Spacer()
                Text(Format.clock(store.now))
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .padding(.trailing, 4)
            }
            .frame(height: 28)
            .contentShape(Rectangle())
            .gesture(WindowDragGesture())
            IconButton(symbol: pinned ? "pin.fill" : "pin", help: pinned ? "Siempre encima: activado (clic para apagar)" : "Siempre encima: apagado (clic para activar)") {
                pinned.toggle()
            }
            IconButton(symbol: "arrow.clockwise", help: "Actualizar reuniones del calendario") {
                refreshes += 1
                calendar.refreshNow()
            }
            .symbolEffect(.rotate, value: refreshes)
            .disabled(calendar.access != .granted)
            IconButton(symbol: "calendar", help: "Cuentas y calendarios") {
                showCalendars.toggle()
            }
            .popover(isPresented: $showCalendars, arrowEdge: .bottom) {
                CalendarSettingsView()
            }
            Menu {
                Button("Limpiar hechos") { store.clearFinished() }
                    .disabled(store.finished.isEmpty)
                Button("Vaciar todo") { store.clearAll() }
                Divider()
                Menu("Sonidos") {
                    soundPicker("Al terminar un bloque", selection: $blockEndSound, options: Sounds.blockEndOptions)
                    soundPicker("Antes de una reunión", selection: $upcomingSound, options: Sounds.upcomingOptions)
                }
                Divider()
                Button("Ocultar Ritmo") { NSApp.hide(nil) }
                Button("Salir de Ritmo") { NSApp.terminate(nil) }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            IconButton(symbol: "minus", help: "Minimizar") {
                compact = true
            }
        }
        .padding(.horizontal, 4)
    }

    private func soundPicker(_ title: String, selection: Binding<String>, options: [SoundOption]) -> some View {
        Section(title) {
            Picker(title, selection: Binding(
                get: { selection.wrappedValue },
                set: { id in
                    selection.wrappedValue = id
                    AlarmPlayer.play(SoundSettings.option(withID: id, in: options).sound, repeats: 1)
                }
            )) {
                ForEach(options) { option in
                    Text(option.title).tag(option.id)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
    }
}
