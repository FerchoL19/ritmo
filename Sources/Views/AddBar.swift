import SwiftUI

struct AddBar: View {
    @Environment(TimerStore.self) private var store
    @State private var text = ""

    var body: some View {
        let parsed = DurationParser.parse(text)
        HStack(spacing: 8) {
            Image(systemName: "plus")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.secondary)
            TextField("Agregar… ej: Correos 25", text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .onSubmit { submit(startNow: false) }
            if let parsed {
                Text(Format.minutes(parsed.minutes))
                    .font(.system(size: 11, weight: .semibold))
                    .monospacedDigit()
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.accentColor.opacity(0.25)))
            }
            Button {
                submit(startNow: true)
            } label: {
                Image(systemName: "play.fill")
                    .font(.system(size: 11, weight: .bold))
                    .frame(width: 22, height: 22)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut(.return, modifiers: .command)
            .help("Agregar y empezar ahora (⌘↩)")
            .disabled(parsed == nil)
            .opacity(parsed == nil ? 0.3 : 1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .glassCard(radius: 14)
    }

    private func submit(startNow: Bool) {
        guard let parsed = DurationParser.parse(text) else { return }
        store.add(parsed, startNow: startNow)
        text = ""
    }
}
