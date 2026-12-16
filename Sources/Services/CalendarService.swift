import EventKit
import SwiftUI

@MainActor @Observable
final class CalendarService {
    private(set) var access: CalendarAccess
    private(set) var meetings: [Meeting] = []
    private(set) var accounts: [CalendarAccount] = []
    private var hiddenIDs: Set<String>
    private var hiddenAccountIDs: Set<String>
    @ObservationIgnored private var alertedIDs: Set<String> = []
    @ObservationIgnored private let store = EKEventStore()
    @ObservationIgnored private var refresher: Timer?
    @ObservationIgnored private var observer: NSObjectProtocol?
    @ObservationIgnored var onAlert: (() -> Void)?

    init() {
        access = Self.currentAccess()
        hiddenIDs = Set(UserDefaults.standard.stringArray(forKey: StorageKeys.hiddenCalendars) ?? [])
        hiddenAccountIDs = Set(UserDefaults.standard.stringArray(forKey: StorageKeys.hiddenAccounts) ?? [])
        if access == .granted { activate() }
    }

    func connect() async {
        let granted = (try? await store.requestFullAccessToEvents()) ?? false
        access = granted ? .granted : .denied
        if granted { activate() }
    }

    func refreshNow() {
        guard access == .granted else { return }
        store.refreshSourcesIfNecessary()
        refresh()
    }

    func nextMeeting(after now: Date) -> Meeting? {
        meetings.first { $0.end > now }
    }

    func isVisible(_ calendarID: String) -> Bool {
        !hiddenIDs.contains(calendarID)
    }

    func setVisible(_ calendarID: String, _ visible: Bool) {
        Self.update(&hiddenIDs, calendarID, hidden: !visible, key: StorageKeys.hiddenCalendars)
        reload()
    }

    func isAccountEnabled(_ accountID: String) -> Bool {
        !hiddenAccountIDs.contains(accountID)
    }

    func setAccountEnabled(_ accountID: String, _ enabled: Bool) {
        Self.update(&hiddenAccountIDs, accountID, hidden: !enabled, key: StorageKeys.hiddenAccounts)
        reload()
    }

    private static func update(_ ids: inout Set<String>, _ id: String, hidden: Bool, key: String) {
        if hidden {
            ids.insert(id)
        } else {
            ids.remove(id)
        }
        UserDefaults.standard.set(Array(ids), forKey: key)
    }

    private func activate() {
        guard refresher == nil else { return }
        refresh()
        observer = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: store, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        let timer = Timer(timeInterval: Timing.calendarRefresh, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        RunLoop.main.add(timer, forMode: .common)
        refresher = timer
    }

    private func refresh() {
        reload()
        alertIfMeetingIsNear()
    }

    private func reload() {
        let calendars = store.calendars(for: .event).filter { $0.type != .birthday }
        let newAccounts = Dictionary(grouping: calendars) { $0.source.sourceIdentifier }
            .map { sourceID, calendars in
                CalendarAccount(
                    id: sourceID,
                    title: calendars[0].source.title,
                    calendars: calendars
                        .map { CalendarOption(id: $0.calendarIdentifier, title: $0.title, color: Color(nsColor: $0.color)) }
                        .sorted { $0.title.localizedCompare($1.title) == .orderedAscending }
                )
            }
            .sorted { $0.title.localizedCompare($1.title) == .orderedAscending }
        if newAccounts != accounts { accounts = newAccounts }

        let newMeetings = todaysMeetings(in: calendars.filter {
            isVisible($0.calendarIdentifier) && isAccountEnabled($0.source.sourceIdentifier)
        })
        if newMeetings != meetings { meetings = newMeetings }
    }

    private func todaysMeetings(in calendars: [EKCalendar]) -> [Meeting] {
        let now = Date()
        let dayStart = Calendar.current.startOfDay(for: now)
        guard !calendars.isEmpty,
              let dayEnd = Calendar.current.date(byAdding: .day, value: 1, to: dayStart) else { return [] }
        let predicate = store.predicateForEvents(withStart: dayStart, end: dayEnd, calendars: calendars)
        var seen = Set<String>()
        return store.events(matching: predicate)
            .filter { !$0.isAllDay && $0.endDate > now && !Self.declined($0) }
            .sorted { $0.startDate < $1.startDate }
            .filter { seen.insert("\($0.title ?? "")|\($0.startDate.timeIntervalSince1970)").inserted }
            .map(Self.meeting)
    }

    private func alertIfMeetingIsNear() {
        let now = Date()
        guard let meeting = meetings.first(where: {
            $0.start > now && $0.start.timeIntervalSince(now) <= Timing.meetingLead && !alertedIDs.contains($0.id)
        }) else { return }
        alertedIDs.insert(meeting.id)
        AlarmPlayer.play(SoundSettings.upcoming)
        onAlert?()
    }

    private static func declined(_ event: EKEvent) -> Bool {
        event.attendees?.first(where: \.isCurrentUser)?.participantStatus == .declined
    }

    private static func meeting(from event: EKEvent) -> Meeting {
        let title = event.title ?? ""
        return Meeting(
            id: "\(event.calendarItemIdentifier)-\(event.startDate.timeIntervalSince1970)",
            title: title.isEmpty ? "Sin título" : title,
            start: event.startDate,
            end: event.endDate,
            color: Color(nsColor: event.calendar.color),
            account: event.calendar.source.title,
            joinURL: MeetingLink.find(in: [event.url?.absoluteString, event.location, event.notes])
        )
    }

    private static func currentAccess() -> CalendarAccess {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: .granted
        case .notDetermined: .notDetermined
        default: .denied
        }
    }
}
