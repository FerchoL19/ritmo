import AppKit

@MainActor
enum AlarmPlayer {
    private static var playing: [NSSound] = []

    static func play(_ alarm: AlarmSound, repeats: Int = Sounds.alarmRepeats) {
        for index in 0..<repeats {
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(alarm.gap * Double(index)))
                guard let sound = NSSound(named: alarm.name)?.copy() as? NSSound else { return }
                playing.removeAll { !$0.isPlaying }
                playing.append(sound)
                sound.play()
            }
        }
    }
}
