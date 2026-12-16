import Foundation

var failures = 0

func expect(_ input: String, _ expected: ParsedBlock?) {
    let result = DurationParser.parse(input)
    if result != expected {
        failures += 1
        print("FALLA «\(input)»: esperaba \(String(describing: expected)), dio \(String(describing: result))")
    }
}

expect("Correos 25", ParsedBlock(title: "Correos", minutes: 25))
expect("Revisar ads 1h30", ParsedBlock(title: "Revisar ads", minutes: 90))
expect("Revisar ads 1h 30m", ParsedBlock(title: "Revisar ads", minutes: 90))
expect("Almuerzo 45min", ParsedBlock(title: "Almuerzo", minutes: 45))
expect("Almuerzo 45 minutos", ParsedBlock(title: "Almuerzo", minutes: 45))
expect("Deep work 2 horas", ParsedBlock(title: "Deep work", minutes: 120))
expect("Deep work 2H", ParsedBlock(title: "Deep work", minutes: 120))
expect("Llamada 1:15", ParsedBlock(title: "Llamada", minutes: 75))
expect("Leer 10'", ParsedBlock(title: "Leer", minutes: 10))
expect("Pensar", ParsedBlock(title: "Pensar", minutes: Timing.defaultMinutes))
expect("Ads1h", ParsedBlock(title: "Ads1h", minutes: Timing.defaultMinutes))
expect("25", ParsedBlock(title: "Bloque", minutes: 25))
expect("Nada 0", ParsedBlock(title: "Nada", minutes: 1))
expect("Maratón 900", ParsedBlock(title: "Maratón", minutes: Timing.maxMinutes))
expect("   ", nil)

let now = Date(timeIntervalSince1970: 0)
let meeting = Meeting(
    id: "m", title: "Daily",
    start: now.addingTimeInterval(40 * 60), end: now.addingTimeInterval(60 * 60),
    color: .blue, account: "a", joinURL: nil
)
let slots = Schedule.slots(
    queue: [Block(title: "A", minutes: 25), Block(title: "B", minutes: 10), Block(title: "C", minutes: 30)],
    currentRemaining: 20 * 60, now: now, meetings: [meeting]
)
if slots.map({ $0.interval.start.timeIntervalSince(now) / 60 }) != [0, 20, 30] { failures += 1; print("FALLA horarios proyectados") }
if slots.map({ $0.conflict?.id }) != [nil, nil, "m"] { failures += 1; print("FALLA choque con reunión") }

if MeetingLink.find(in: [nil, "Unirse: https://meet.google.com/abc-defg-hij\nMás info"])?.absoluteString != "https://meet.google.com/abc-defg-hij" {
    failures += 1; print("FALLA link de Meet")
}

for option in Sounds.blockEndOptions + Sounds.upcomingOptions {
    let custom = "Resources/Sounds/\(option.sound.name).wav"
    let system = "/System/Library/Sounds/\(option.sound.name).aiff"
    if !FileManager.default.fileExists(atPath: custom), !FileManager.default.fileExists(atPath: system) {
        failures += 1; print("FALLA sonido sin archivo: \(option.sound.name)")
    }
}

print(failures == 0 ? "OK: todas las pruebas pasan" : "\(failures) fallas")
exit(failures == 0 ? 0 : 1)
