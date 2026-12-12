import AppKit

// Original OpenGlyph artwork. Every coordinate is in a 1024-point canvas.
// Draw directly into bitmap contexts so generating assets needs no display server.
func drawIcon(pixels: Int) throws -> Data {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
        isPlanar: false, colorSpaceName: .deviceRGB,
        bytesPerRow: 0, bitsPerPixel: 0
    ), let graphics = NSGraphicsContext(bitmapImageRep: bitmap) else {
        throw NSError(domain: "OpenGlyph.Icon", code: 1)
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = graphics
    let context = graphics.cgContext
    let scale = CGFloat(pixels) / 1024
    context.scaleBy(x: scale, y: scale)
    context.setAllowsAntialiasing(true)
    context.setShouldAntialias(true)

    let tile = NSBezierPath(roundedRect: NSRect(x: 80, y: 80, width: 864, height: 864), xRadius: 194, yRadius: 194)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.24)
    shadow.shadowOffset = NSSize(width: 0, height: -14 * scale)
    shadow.shadowBlurRadius = 24 * scale
    shadow.set()
    NSColor.white.setFill()
    tile.fill()
    NSGraphicsContext.restoreGraphicsState()

    NSGradient(colors: [
        NSColor(srgbRed: 0.87, green: 0.90, blue: 0.98, alpha: 1),
        NSColor(srgbRed: 0.96, green: 0.97, blue: 1, alpha: 1),
        .white
    ])!.draw(in: tile, angle: 90)
    let rim = NSBezierPath(roundedRect: NSRect(x: 84, y: 84, width: 856, height: 856), xRadius: 190, yRadius: 190)
    rim.lineWidth = 6
    NSColor.white.withAlphaComponent(0.8).setStroke()
    rim.stroke()

    // Match the 44-unit, top-left-origin viewBox of site/public/viewfinder.svg.
    // Give the smallest Finder and Spotlight sizes a little extra stroke weight.
    let unit: CGFloat = pixels <= 32 ? 16 : 14
    context.translateBy(x: 512, y: 512)
    context.scaleBy(x: unit, y: -unit)
    context.translateBy(x: -22, y: -22)
    context.setStrokeColor(NSColor(srgbRed: 41/255, green: 79/255, blue: 224/255, alpha: 1).cgColor)
    context.setLineCap(.round)
    context.setLineWidth(pixels <= 32 ? 4.5 : 4)
    for x: CGFloat in [3, 41] {
        for y: CGFloat in [3, 41] {
            let dx: CGFloat = x < 22 ? 1 : -1
            let dy: CGFloat = y < 22 ? 1 : -1
            context.move(to: CGPoint(x: x, y: y + 10 * dy))
            context.addLine(to: CGPoint(x: x, y: y + 6 * dy))
            context.addQuadCurve(to: CGPoint(x: x + 6 * dx, y: y), control: CGPoint(x: x, y: y))
            context.addLine(to: CGPoint(x: x + 10 * dx, y: y))
        }
    }
    context.strokePath()
    context.setLineWidth(pixels <= 32 ? 4 : 3.3)
    for y: CGFloat in [14, 22, 30] {
        context.move(to: CGPoint(x: 12.5, y: y))
        context.addLine(to: CGPoint(x: y == 30 ? 25 : 31.5, y: y))
    }
    context.strokePath()
    NSGraphicsContext.restoreGraphicsState()
    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "OpenGlyph.Icon", code: 2)
    }
    return png
}

guard CommandLine.arguments.count == 2 else {
    fputs("Usage: swift scripts/draw-icon.swift OUTPUT_ICONSET_DIRECTORY\n", stderr)
    exit(2)
}
let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let suffix = scale == 1 ? "" : "@2x"
        let filename = "icon_\(points)x\(points)\(suffix).png"
        try drawIcon(pixels: points * scale).write(to: directory.appendingPathComponent(filename), options: .atomic)
    }
}
try drawIcon(pixels: 1024).write(to: directory.deletingLastPathComponent().appendingPathComponent("OpenGlyph-icon.png"), options: .atomic)
