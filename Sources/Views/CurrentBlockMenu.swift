import SwiftUI

struct CurrentBlockMenu: View {
    let store: TimerStore

    var body: some View {
        if let current = store.current {
            Button(store.isRunning ? "Pausar" : "Empezar") { store.toggle() }
            Button("+\(Timing.extraMinutes) min") { store.addExtraTime() }
            Button("Pasar al siguiente") { store.skip() }
            Divider()
            Button("Eliminar «\(current.title)»", role: .destructive) { store.remove(current.id) }
        }
    }
}
