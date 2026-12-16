import AppKit
import SwiftUI

struct GlassCard: ViewModifier {
    var radius: CGFloat = 16

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .background(shape.fill(Color.primary.opacity(0.06)))
            .overlay(
                shape.strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.22), .white.opacity(0.04)], startPoint: .top, endPoint: .bottom),
                    lineWidth: 1
                )
            )
    }
}

extension View {
    func glassCard(radius: CGFloat = 16) -> some View { modifier(GlassCard(radius: radius)) }
}

struct SectionLabel: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(.system(size: 10.5, weight: .semibold))
                .tracking(0.6)
            Spacer()
            if let trailing {
                Text(trailing).font(.system(size: 11)).monospacedDigit()
            }
        }
        .foregroundStyle(.secondary)
    }
}

struct RoundButton: View {
    let symbol: String
    var size: CGFloat = 34
    var prominent = false
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.38, weight: .semibold))
                .foregroundStyle(prominent ? Color.white : Color.primary)
                .frame(width: size, height: size)
                .background(Circle().fill(prominent ? AnyShapeStyle(Color.accentColor.gradient) : AnyShapeStyle(Color.primary.opacity(hovering ? 0.14 : 0.08))))
                .overlay(Circle().strokeBorder(.white.opacity(prominent ? 0.3 : 0.12)))
                .scaleEffect(hovering ? 1.05 : 1)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
        .onHover { hovering = $0 }
        .animation(.snappy(duration: 0.15), value: hovering)
    }
}

struct PillButton: View {
    let title: String
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .padding(.horizontal, 12)
                .frame(height: 34)
                .background(Capsule().fill(Color.primary.opacity(hovering ? 0.14 : 0.08)))
                .overlay(Capsule().strokeBorder(.white.opacity(0.12)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(help)
        .onHover { hovering = $0 }
    }
}

struct IconButton: View {
    let symbol: String
    let help: String
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 12, weight: .semibold))
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color.primary.opacity(hovering ? 0.12 : 0)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.secondary)
        .help(help)
        .onHover { hovering = $0 }
    }
}

struct ProgressBar: View {
    let value: Double
    let tint: Color

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.1))
                Capsule()
                    .fill(tint.gradient)
                    .frame(width: max(6, geometry.size.width * value))
                    .shadow(color: tint.opacity(0.6), radius: 6)
            }
        }
        .frame(height: 6)
        .animation(.linear(duration: Timing.tick), value: value)
    }
}

struct ConflictLabel: View {
    let meeting: Meeting

    var body: some View {
        Label("Choca con «\(meeting.title)» \(Format.clock(meeting.start))", systemImage: "exclamationmark.triangle.fill")
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.orange)
            .lineLimit(1)
    }
}

struct JoinButton: View {
    let url: URL

    var body: some View {
        Button("Unirse") { NSWorkspace.shared.open(url) }
            .buttonStyle(.plain)
            .font(.system(size: 11, weight: .semibold))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(Capsule().fill(Color.accentColor.opacity(0.85)))
            .foregroundStyle(.white)
    }
}

struct WindowBridge: NSViewRepresentable {
    let pinned: Bool
    let compact: Bool

    func makeNSView(context: Context) -> BridgeView { BridgeView() }

    func updateNSView(_ view: BridgeView, context: Context) {
        view.update(pinned: pinned, compact: compact)
    }

    final class BridgeView: NSView {
        private var pinned = true
        private var compact = false

        func update(pinned: Bool, compact: Bool) {
            self.pinned = pinned
            self.compact = compact
            apply()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
        }

        private func apply() {
            window?.level = pinned ? .floating : .normal
            (window as? WidgetWindow)?.setCompact(compact)
        }
    }
}
