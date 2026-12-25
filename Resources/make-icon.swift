// Renders Diskey's app icon: an original drawing of an aluminium drive with a capital D engraved on its face.
// Usage: swift Resources/make-icon.swift Resources/AppIcon.icns
import AppKit

func gray(_ white: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    NSColor(srgbRed: white, green: white, blue: white + 0.012, alpha: alpha).cgColor
}

func gradient(_ colors: [CGColor]) -> CGGradient {
    CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: nil)!
}

func render(_ size: CGFloat) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let ctx = NSGraphicsContext.current!.cgContext
    let s = size / 1024

    // An upright aluminium block: a brushed face above a thin, darker front edge.
    let body = CGRect(x: 182 * s, y: 112 * s, width: 660 * s, height: 800 * s)
    let lipHeight = 92 * s
    let shape = CGPath(roundedRect: body, cornerWidth: 62 * s, cornerHeight: 62 * s, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -16 * s), blur: 34 * s, color: NSColor.black.withAlphaComponent(0.42).cgColor)
    ctx.addPath(shape); ctx.setFillColor(NSColor.black.cgColor); ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(shape); ctx.clip()

    let face = CGRect(x: body.minX, y: body.minY + lipHeight, width: body.width, height: body.height - lipHeight)
    ctx.drawLinearGradient(gradient([gray(0.95), gray(0.84), gray(0.72)]),
                           start: CGPoint(x: face.minX, y: face.maxY), end: CGPoint(x: face.maxX, y: face.minY), options: [])

    // Soft sheen across the upper half of the face.
    ctx.saveGState()
    ctx.clip(to: face)
    ctx.drawLinearGradient(gradient([gray(1, 0.55), gray(1, 0)]),
                           start: CGPoint(x: 0, y: face.maxY), end: CGPoint(x: 0, y: face.midY), options: [])
    ctx.restoreGState()

    // Bevel: a bright rim just inside the edge of the face.
    let rim = CGPath(roundedRect: face.insetBy(dx: 9 * s, dy: 9 * s), cornerWidth: 52 * s, cornerHeight: 52 * s, transform: nil)
    ctx.addPath(rim)
    ctx.setStrokeColor(gray(1, 0.7))
    ctx.setLineWidth(6 * s)
    ctx.strokePath()

    let lip = CGRect(x: body.minX, y: body.minY, width: body.width, height: lipHeight)
    ctx.saveGState()
    ctx.clip(to: lip)
    ctx.drawLinearGradient(gradient([gray(0.60), gray(0.44)]),
                           start: CGPoint(x: 0, y: lip.maxY), end: CGPoint(x: 0, y: lip.minY), options: [])
    ctx.restoreGState()
    ctx.setFillColor(gray(0.30, 0.6))
    ctx.fill(CGRect(x: body.minX, y: lip.maxY - 4 * s, width: body.width, height: 4 * s))
    ctx.setFillColor(gray(1, 0.85))
    ctx.fill(CGRect(x: body.minX, y: lip.maxY, width: body.width, height: 5 * s))

    // Capital D, engraved into the face.
    let font = NSFont.systemFont(ofSize: 470 * s, weight: .bold)
    var character: UniChar = 68
    var glyph = CGGlyph()
    CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
    if let outline = CTFontCreatePathForGlyph(font, glyph, nil) {
        let bounds = outline.boundingBoxOfPath
        var place = CGAffineTransform(translationX: face.midX - bounds.midX, y: face.midY - bounds.midY)
        var below = place.translatedBy(x: 0, y: -6 * s)
        var above = place.translatedBy(x: 0, y: 5 * s)
        if let letter = outline.copy(using: &place), let light = outline.copy(using: &below), let dark = outline.copy(using: &above) {
            ctx.addPath(light)
            ctx.setFillColor(gray(1, 0.75))
            ctx.fillPath()
            ctx.addPath(dark)
            ctx.setFillColor(gray(0.28, 0.9))
            ctx.fillPath()
            ctx.saveGState()
            ctx.addPath(letter); ctx.clip()
            let box = letter.boundingBoxOfPath
            ctx.drawLinearGradient(gradient([gray(0.47), gray(0.60)]),
                                   start: CGPoint(x: 0, y: box.maxY), end: CGPoint(x: 0, y: box.minY), options: [])
            ctx.restoreGState()
        }
    }
    ctx.restoreGState()

    ctx.addPath(shape)
    ctx.setStrokeColor(gray(0.25, 0.4))
    ctx.setLineWidth(max(1, 3 * s))
    ctx.strokePath()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let output = URL(fileURLWithPath: CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.icns")
let iconset = FileManager.default.temporaryDirectory.appendingPathComponent("Diskey-\(UUID().uuidString).iconset")
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try render(CGFloat(base)).write(to: iconset.appendingPathComponent("icon_\(base)x\(base).png"))
    try render(CGFloat(base * 2)).write(to: iconset.appendingPathComponent("icon_\(base)x\(base)@2x.png"))
}
let task = Process()
task.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
task.arguments = ["-c", "icns", iconset.path, "-o", output.path]
try task.run(); task.waitUntilExit()
try? FileManager.default.removeItem(at: iconset)
exit(task.terminationStatus)
