import AppKit
import SwiftUI

struct SwipeToDelete: ViewModifier {
    let action: () -> Void
    @State private var offset: CGFloat = 0
    @State private var dragging = false

    func body(content: Content) -> some View {
        content
            .overlay {
                if offset < 0, !dragging {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { settle(to: 0) }
                }
            }
            .offset(x: offset)
            .overlay(alignment: .trailing) {
                if offset < 0 {
                    deleteButton(width: -offset)
                }
            }
            .background(SwipeMonitor(onChange: drag, onEnd: release))
    }

    private func deleteButton(width: CGFloat) -> some View {
        Button {
            settle(to: 0)
            action()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: "trash.fill")
                if width >= Swipe.revealWidth * 0.7 {
                    Text("Eliminar")
                }
            }
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: max(width - 8, 0))
            .frame(maxHeight: .infinity)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.red.gradient))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, 2)
    }

    private func drag(_ delta: CGFloat) {
        dragging = true
        offset = min(0, max(-Swipe.maxDrag, offset + delta))
    }

    private func release() {
        dragging = false
        if offset <= -Swipe.fullSwipe {
            settle(to: 0)
            action()
        } else {
            settle(to: offset < -Swipe.revealWidth / 2 ? -Swipe.revealWidth : 0)
        }
    }

    private func settle(to value: CGFloat) {
        withAnimation(.snappy(duration: 0.25)) { offset = value }
    }
}

extension View {
    func swipeToDelete(_ action: @escaping () -> Void) -> some View {
        modifier(SwipeToDelete(action: action))
    }
}

private struct SwipeMonitor: NSViewRepresentable {
    let onChange: (CGFloat) -> Void
    let onEnd: () -> Void

    func makeNSView(context: Context) -> MonitorView { MonitorView() }

    func updateNSView(_ view: MonitorView, context: Context) {
        view.onChange = onChange
        view.onEnd = onEnd
    }

    final class MonitorView: NSView {
        private enum Gesture { case idle, pending, horizontal, vertical }

        var onChange: (CGFloat) -> Void = { _ in }
        var onEnd: () -> Void = {}
        private var monitor: Any?
        private var gesture = Gesture.idle

        override func hitTest(_ point: NSPoint) -> NSView? { nil }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let monitor {
                NSEvent.removeMonitor(monitor)
                self.monitor = nil
            }
            guard window != nil else { return }
            monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
                guard let self else { return event }
                return self.handle(event)
            }
        }

        private func handle(_ event: NSEvent) -> NSEvent? {
            if event.phase.contains(.began) || event.phase.contains(.mayBegin) {
                let inside = event.window === window && bounds.contains(convert(event.locationInWindow, from: nil))
                gesture = inside ? .pending : .idle
            }
            if gesture == .pending, event.scrollingDeltaX != 0 || event.scrollingDeltaY != 0 {
                gesture = abs(event.scrollingDeltaX) > abs(event.scrollingDeltaY) ? .horizontal : .vertical
            }
            guard gesture == .horizontal else {
                if event.phase.contains(.ended) || event.phase.contains(.cancelled) { gesture = .idle }
                return event
            }
            if event.phase.contains(.ended) || event.phase.contains(.cancelled) {
                gesture = .idle
                onEnd()
            } else {
                onChange(event.isDirectionInvertedFromDevice ? event.scrollingDeltaX : -event.scrollingDeltaX)
            }
            return nil
        }
    }
}
