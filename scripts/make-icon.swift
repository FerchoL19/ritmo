// Dibuja el ícono de Ritmo y lo deja en Resources/AppIcon.icns.
// Uso: swift scripts/make-icon.swift  (desde la carpeta del proyecto)
import AppKit

let canvas: CGFloat = 1024
let inset: CGFloat = 100
let tile = CGRect(x: inset, y: inset, width: canvas - inset * 2, height: canvas - inset * 2)

func render(size: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    ctx.scaleBy(x: CGFloat(size) / canvas, y: CGFloat(size) / canvas)

    let squircle = NSBezierPath(roundedRect: tile, xRadius: 185, yRadius: 185)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor.black.withAlphaComponent(0.35).cgColor)
    NSColor.black.setFill()
    squircle.fill()
    ctx.restoreGState()

    squircle.addClip()
    NSGradient(colors: [
        NSColor(calibratedRed: 0.20, green: 0.22, blue: 0.38, alpha: 1),
        NSColor(calibratedRed: 0.06, green: 0.07, blue: 0.14, alpha: 1),
    ])!.draw(in: tile, angle: -90)

    NSGradient(colors: [NSColor.white.withAlphaComponent(0.22), NSColor.white.withAlphaComponent(0)])!
        .draw(in: CGRect(x: tile.minX, y: tile.midY, width: tile.width, height: tile.height / 2), angle: -90)

    let center = CGPoint(x: canvas / 2, y: canvas / 2 - 6)
    let radius: CGFloat = 250
    let track = NSBezierPath()
    track.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
    track.lineWidth = 64
    NSColor.white.withAlphaComponent(0.12).setStroke()
    track.stroke()

    ctx.saveGState()
    let arc = CGMutablePath()
    arc.addArc(center: center, radius: radius, startAngle: .pi / 2, endAngle: .pi / 2 - .pi * 1.5, clockwise: true)
    ctx.addPath(arc)
    ctx.setLineWidth(64)
    ctx.setLineCap(.round)
    ctx.replacePathWithStrokedPath()
    ctx.clip()
    NSGradient(colors: [
        NSColor(calibratedRed: 0.35, green: 0.85, blue: 1.0, alpha: 1),
        NSColor(calibratedRed: 0.38, green: 0.45, blue: 1.0, alpha: 1),
    ])!.draw(in: CGRect(x: center.x - radius - 40, y: center.y - radius - 40, width: (radius + 40) * 2, height: (radius + 40) * 2), angle: -45)
    ctx.restoreGState()

    let knob = CGRect(x: center.x - radius - 30, y: center.y - 30, width: 60, height: 60)
    NSColor.white.setFill()
    NSBezierPath(ovalIn: knob).fill()

    let hand = NSBezierPath()
    hand.move(to: center)
    hand.line(to: CGPoint(x: center.x, y: center.y + 150))
    hand.lineWidth = 34
    hand.lineCapStyle = .round
    NSColor.white.withAlphaComponent(0.92).setStroke()
    hand.stroke()
    NSColor.white.setFill()
    NSBezierPath(ovalIn: CGRect(x: center.x - 30, y: center.y - 30, width: 60, height: 60)).fill()

    NSColor.white.withAlphaComponent(0.25).setStroke()
    let rim = NSBezierPath(roundedRect: tile.insetBy(dx: 2, dy: 2), xRadius: 183, yRadius: 183)
    rim.lineWidth = 4
    rim.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = URL(fileURLWithPath: "build/AppIcon.iconset")
try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try render(size: base).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try render(size: base * 2).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", "Resources/AppIcon.icns"]
try task.run()
task.waitUntilExit()
try render(size: 512).write(to: URL(fileURLWithPath: "build/icon-preview.png"))
print(task.terminationStatus == 0 ? "Ícono listo: Resources/AppIcon.icns" : "iconutil falló")
