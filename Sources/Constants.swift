import Foundation

enum WidgetLayout {
    static let widgetSize = CGSize(width: 340, height: 620)
    static let minSize = CGSize(width: 300, height: 420)
    static let maxSize = CGSize(width: 460, height: 1400)
    static let compactHeight: CGFloat = 64
    static let cornerRadius: CGFloat = 24
    static let screenMargin: CGFloat = 18
}

enum Swipe {
    static let revealWidth: CGFloat = 96
    static let fullSwipe: CGFloat = 170
    static let maxDrag: CGFloat = 240
    static let rowPitch: CGFloat = 44
    static let reorderMinDistance: CGFloat = 6
}

enum Timing {
    static let tick: TimeInterval = 0.5
    static let defaultMinutes = 25
    static let maxMinutes = 600
    static let extraMinutes = 5
    static let lowTime: TimeInterval = 60
    static let meetingLead: TimeInterval = 5 * 60
    static let calendarRefresh: TimeInterval = 15
}

enum Sounds {
    static let alarmRepeats = 5
    static let blockEndOptions = [
        SoundOption(id: "campanas", title: "Campanas", sound: AlarmSound(name: "Ritmo-Campanas", gap: 1.9)),
        SoundOption(id: "cristal", title: "Cristal", sound: AlarmSound(name: "Glass", gap: 0.9)),
        SoundOption(id: "alarma", title: "Alarma", sound: AlarmSound(name: "Ritmo-Alarma", gap: 1.7)),
    ]
    static let upcomingOptions = [
        SoundOption(id: "dingdong", title: "Ding-dong", sound: AlarmSound(name: "Ritmo-DingDong", gap: 2.1)),
        SoundOption(id: "sonar", title: "Sonar", sound: AlarmSound(name: "Submarine", gap: 1.6)),
        SoundOption(id: "suave", title: "Suave", sound: AlarmSound(name: "Purr", gap: 1.0)),
    ]
}

enum StorageKeys {
    static let pinned = "pinned"
    static let compact = "compact"
    static let expandedHeight = "expandedHeight"
    static let hiddenCalendars = "hiddenCalendars"
    static let hiddenAccounts = "hiddenAccounts"
    static let blockEndSound = "blockEndSound"
    static let upcomingSound = "upcomingSound"
    static let windowFrame = "RitmoWidget"
    static let appFolder = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "Ritmo"
    static let stateFile = "state.json"
}

enum SystemLinks {
    static let internetAccounts = URL(string: "x-apple.systempreferences:com.apple.Internet-Accounts-Settings.extension")!
    static let calendarPrivacy = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Calendars")!
}

enum Patterns {
    static let meetingLink = #"https://(?:meet\.google\.com|[\w.-]*zoom\.us|teams\.microsoft\.com|teams\.live\.com)/[^\s<>"]+"#
    static let hoursAndMinutes = #"(?:^|\s)(\d{1,2})\s*h(?:oras?|rs?)?\s*(?:(\d{1,2})\s*(?:m|min|mins|minutos?)?)?$"#
    static let clock = #"(?:^|\s)(\d{1,2}):(\d{2})$"#
    static let minutesOnly = #"(?:^|\s)(\d{1,3})\s*(?:m|min|mins|minutos?|')?$"#
}
