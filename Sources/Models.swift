import SwiftUI

struct Block: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var minutes: Int

    var duration: TimeInterval { TimeInterval(minutes * 60) }
}

struct SavedState: Codable {
    var queue: [Block] = []
    var finished: [Block] = []
    var endsAt: Date?
    var pausedRemaining: TimeInterval?
    var savedAt = Date()
}

struct ParsedBlock: Equatable {
    let title: String
    let minutes: Int
}

struct Meeting: Identifiable, Equatable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let color: Color
    let account: String
    let joinURL: URL?
}

struct Slot: Identifiable {
    let block: Block
    let interval: DateInterval
    let conflict: Meeting?

    var id: UUID { block.id }
}

struct RowDrag {
    let id: UUID
    var offset: CGFloat
}

struct CalendarOption: Identifiable, Equatable {
    let id: String
    let title: String
    let color: Color
}

struct CalendarAccount: Identifiable, Equatable {
    let id: String
    let title: String
    let calendars: [CalendarOption]
}

enum CalendarAccess {
    case notDetermined, granted, denied
}

struct AlarmSound {
    let name: String
    let gap: TimeInterval
}

struct SoundOption: Identifiable {
    let id: String
    let title: String
    let sound: AlarmSound
}
