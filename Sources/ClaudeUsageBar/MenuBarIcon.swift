import Cocoa

func makeIcon(percent: Double) -> NSImage {
    let pct = max(0, min(100, percent))
    let angle = 180 - 180 * CGFloat(pct) / 100
    let size = NSSize(width: 18, height: 18)
    let img = NSImage(size: size, flipped: false) { rect in
        let u = rect.width / 100
        let center = NSPoint(x: 50 * u, y: 36 * u)
        func arc(_ to: CGFloat, _ alpha: CGFloat) {
            let p = NSBezierPath()
            p.appendArc(withCenter: center, radius: 34 * u, startAngle: 180, endAngle: to, clockwise: true)
            p.lineWidth = 13 * u; p.lineCapStyle = .round
            NSColor.black.withAlphaComponent(alpha).setStroke(); p.stroke()
        }
        arc(0, 0.4)
        if pct > 0.5 { arc(angle, 1) }
        let n = NSBezierPath(); n.move(to: center); n.line(to: NSPoint(x: center.x + cos(angle * .pi / 180) * 30 * u, y: center.y + sin(angle * .pi / 180) * 30 * u))
        n.lineWidth = 9 * u; n.lineCapStyle = .round; NSColor.black.setStroke(); n.stroke()
        NSColor.black.setFill()
        NSBezierPath(ovalIn: NSRect(x: center.x - 8 * u, y: center.y - 8 * u, width: 16 * u, height: 16 * u)).fill()
        return true
    }
    img.isTemplate = true
    return img
}
