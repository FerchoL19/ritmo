import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var store: TimerStore?
    private var window: WidgetWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let store = TimerStore()
        let calendar = CalendarService()
        let window = WidgetWindow(rootView: WidgetView().environment(store).environment(calendar))
        store.onAlarm = { [weak window] in window?.bringForward() }
        calendar.onAlert = { [weak window] in window?.bringForward() }
        window.show()
        self.store = store
        self.window = window
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window?.show()
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        store?.persist()
    }
}
