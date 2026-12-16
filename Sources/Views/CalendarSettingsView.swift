import AppKit
import SwiftUI

struct CalendarSettingsView: View {
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cuentas conectadas").font(.headline)
            switch calendar.access {
            case .granted:
                accountList
            case .notDetermined:
                Button("Conectar calendario") { Task { await calendar.connect() } }
            case .denied:
                Text("Ritmo no tiene acceso al calendario.")
                    .font(.system(size: 12))
                Button("Abrir Privacidad › Calendarios") { NSWorkspace.shared.open(SystemLinks.calendarPrivacy) }
            }
            Divider()
            Text("Apagar una cuenta solo la oculta en Ritmo. Para agregar o quitar una cuenta de Google del Mac: Ajustes del Sistema › Cuentas de internet.")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button("Abrir Cuentas de internet…") { NSWorkspace.shared.open(SystemLinks.internetAccounts) }
        }
        .padding(16)
        .frame(width: 300)
    }

    @ViewBuilder
    private var accountList: some View {
        if calendar.accounts.isEmpty {
            Text("No hay cuentas con calendario en este Mac todavía.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(calendar.accounts) { account in
                        AccountCard(account: account)
                    }
                }
            }
            .frame(maxHeight: 360)
        }
    }
}

private struct AccountCard: View {
    let account: CalendarAccount
    @Environment(CalendarService.self) private var calendar

    var body: some View {
        let enabled = calendar.isAccountEnabled(account.id)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(enabled ? Color.accentColor : Color.secondary)
                VStack(alignment: .leading, spacing: 1) {
                    Text(account.title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Text(enabled ? "\(account.calendars.count) calendarios" : "Desactivada")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Toggle("", isOn: Binding(
                    get: { enabled },
                    set: { calendar.setAccountEnabled(account.id, $0) }
                ))
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .help(enabled ? "Desactivar esta cuenta en Ritmo" : "Activar esta cuenta en Ritmo")
            }
            if enabled {
                ForEach(account.calendars) { option in
                    Toggle(isOn: Binding(
                        get: { calendar.isVisible(option.id) },
                        set: { calendar.setVisible(option.id, $0) }
                    )) {
                        HStack(spacing: 6) {
                            Circle().fill(option.color).frame(width: 8, height: 8)
                            Text(option.title).lineLimit(1)
                        }
                    }
                    .toggleStyle(.checkbox)
                    .padding(.leading, 26)
                }
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.primary.opacity(0.05)))
        .opacity(enabled ? 1 : 0.7)
    }
}
