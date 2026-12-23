import Cocoa
func draw(size: CGFloat, background: Bool, template: Bool) {
    let s = size / 100
    func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x * s, y: (100 - y) * s) }
    let orange = NSColor(srgbRed: 0.851, green: 0.467, blue: 0.341, alpha: 1)
    let cream = NSColor(srgbRed: 1, green: 0.965, blue: 0.933, alpha: 1)
    if background {
        NSColor(srgbRed: 0.169, green: 0.165, blue: 0.153, alpha: 1).setFill()
        NSBezierPath(roundedRect: NSRect(x: 4*s, y: 4*s, width: 92*s, height: 92*s), xRadius: 21*s, yRadius: 21*s).fill()
    }
    let center = P(50, 66)
    func arc(_ from: CGFloat, _ to: CGFloat, _ color: NSColor, _ w: CGFloat) {
        let p = NSBezierPath()
        p.appendArc(withCenter: center, radius: 30*s, startAngle: from, endAngle: to, clockwise: true)
        p.lineWidth = w*s; p.lineCapStyle = .round; color.setStroke(); p.stroke()
    }
    let track = template ? NSColor.black.withAlphaComponent(0.38) : NSColor(srgbRed: 0.29, green: 0.282, blue: 0.263, alpha: 1)
    let prog = template ? NSColor.black : orange
    let needle = template ? NSColor.black : cream
    let w: CGFloat = template ? 12 : 9
    arc(180, 0, track, w)
    arc(180, 66.4, prog, w)
    let n = NSBezierPath(); n.move(to: center); n.line(to: P(64, 46))
    n.lineWidth = (template ? 8 : 5)*s; n.lineCapStyle = .round; needle.setStroke(); n.stroke()
    let d: CGFloat = (template ? 7 : 6)*s
    needle.setFill(); NSBezierPath(ovalIn: NSRect(x: center.x-d, y: center.y-d, width: 2*d, height: 2*d)).fill()
}
func png(_ px: Int, background: Bool, template: Bool, to path: String) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    draw(size: CGFloat(px), background: background, template: template)
    NSGraphicsContext.restoreGraphicsState()
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
png(1024, background: true, template: false, to: "icon_1024.png")
