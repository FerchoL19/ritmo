import Foundation

enum SoundSettings {
    static var blockEnd: AlarmSound { option(for: StorageKeys.blockEndSound, in: Sounds.blockEndOptions).sound }
    static var upcoming: AlarmSound { option(for: StorageKeys.upcomingSound, in: Sounds.upcomingOptions).sound }

    static func option(withID id: String, in options: [SoundOption]) -> SoundOption {
        options.first { $0.id == id } ?? options[0]
    }

    private static func option(for key: String, in options: [SoundOption]) -> SoundOption {
        option(withID: UserDefaults.standard.string(forKey: key) ?? "", in: options)
    }
}
