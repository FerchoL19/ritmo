import AppKit
import SwiftUI

final class WidgetWindow: NSPanel {
    private var isCompact = false

    init<Content: View>(rootView: Content) {
        super.init(
            contentRect: NSRect(origin: .zero, size: WidgetLayout.widgetSize),
            styleMask: [.borderless, .nonactivatingPanel, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isCompact = UserDefaults.standard.bool(forKey: StorageKeys.compact)
        applySizeLimits()

        let glass = NSVisualEffectView()
        glass.material = .hudWindow
        glass.blendingMode = .behindWindow
        glass.state = .active
        glass.maskImage = Self.roundedMask(radius: WidgetLayout.cornerRadius)

        let hosting = NSHostingView(rootView: rootView)
        hosting.sizingOptions = []
        hosting.translatesAutoresizingMaskIntoConstraints = false
        glass.addSubview(hosting)
        NSLayoutConstraint.activate([
            hosting.leadingAnchor.constraint(equalTo: glass.leadingAnchor),
            hosting.trailingAnchor.constraint(equalTo: glass.trailingAnchor),
            hosting.topAnchor.constraint(equalTo: glass.topAnchor),
            hosting.bottomAnchor.constraint(equalTo: glass.bottomAnchor),
        ])
        contentView = glass

        if !setFrameUsingName(StorageKeys.windowFrame) {
            placeTopRight()
        }
        setFrameAutosaveName(StorageKeys.windowFrame)
        let restoredHeight = frame.height > WidgetLayout.compactHeight ? max(frame.height, WidgetLayout.minSize.height) : expandedHeight
        resize(toHeight: isCompact ? WidgetLayout.compactHeight : restoredHeight, animate: false)
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func performClose(_ sender: Any?) {
        orderOut(sender)
    }

    override func becomeKey() {
        super.becomeKey()
        if !NSApp.isActive {
            NSApp.activate()
        }
    }

    func show() {
        NSApp.unhideWithoutActivation()
        orderFrontRegardless()
    }

    func bringForward() {
        show()
        NSApp.requestUserAttention(.informationalRequest)
    }

    func setCompact(_ compact: Bool) {
        guard compact != isCompact else { return }
        if compact {
            UserDefaults.standard.set(frame.height, forKey: StorageKeys.expandedHeight)
        }
        isCompact = compact
        applySizeLimits()
        resize(toHeight: compact ? WidgetLayout.compactHeight : expandedHeight, animate: isVisible)
    }

    private var expandedHeight: CGFloat {
        let saved = UserDefaults.standard.double(forKey: StorageKeys.expandedHeight)
        return saved > 0 ? max(saved, WidgetLayout.minSize.height) : WidgetLayout.widgetSize.height
    }

    private func applySizeLimits() {
        isMovableByWindowBackground = isCompact
        let compactHeight = isCompact ? WidgetLayout.compactHeight : nil
        minSize = CGSize(width: WidgetLayout.minSize.width, height: compactHeight ?? WidgetLayout.minSize.height)
        maxSize = CGSize(width: WidgetLayout.maxSize.width, height: compactHeight ?? WidgetLayout.maxSize.height)
    }

    private func resize(toHeight height: CGFloat, animate: Bool) {
        var target = NSRect(x: frame.minX, y: frame.maxY - height, width: frame.width, height: height)
        if let visible = screen?.visibleFrame, target.minY < visible.minY {
            target.origin.y = visible.minY
        }
        setFrame(target, display: true, animate: animate)
    }

    private func placeTopRight() {
        guard let visible = NSScreen.main?.visibleFrame else { return center() }
        setFrameOrigin(NSPoint(
            x: visible.maxX - frame.width - WidgetLayout.screenMargin,
            y: visible.maxY - frame.height - WidgetLayout.screenMargin
        ))
    }

    private static func roundedMask(radius: CGFloat) -> NSImage {
        let side = radius * 2 + 1
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}
