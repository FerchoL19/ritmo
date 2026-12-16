import SwiftUI

struct WidgetView: View {
    @AppStorage(StorageKeys.pinned) private var pinned = true
    @AppStorage(StorageKeys.compact) private var compact = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: WidgetLayout.cornerRadius, style: .circular)
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(shape.fill(LinearGradient(colors: [.white.opacity(0.09), .clear], startPoint: .top, endPoint: .center)))
            .background(shape.fill(Color.black.opacity(colorScheme == .dark ? 0.22 : 0)))
            .overlay(
                shape
                    .strokeBorder(LinearGradient(colors: [.white.opacity(0.32), .white.opacity(0.06)], startPoint: .top, endPoint: .bottom), lineWidth: 1)
                    .allowsHitTesting(false)
            )
            .background(WindowBridge(pinned: pinned, compact: compact))
            .allowsWindowActivationEvents(true)
    }

    @ViewBuilder
    private var content: some View {
        if compact {
            CompactBar(compact: $compact)
                .padding(.leading, 18)
                .padding(.trailing, 14)
                .frame(height: WidgetLayout.compactHeight)
        } else {
            VStack(spacing: 10) {
                HeaderBar(pinned: $pinned, compact: $compact)
                CurrentCard()
                MeetingStrip()
                ScheduleList()
                AddBar()
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 14)
        }
    }
}
