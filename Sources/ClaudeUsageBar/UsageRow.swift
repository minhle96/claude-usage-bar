import Cocoa

final class UsageRow: NSView {
    let label: String, pct: Double, reset: String, plan: Double?
    init(label: String, pct: Double, reset: String, plan: Double?) {
        self.plan = plan
        self.label = label; self.pct = pct; self.reset = reset
        super.init(frame: NSRect(x: 0, y: 0, width: 300, height: 62))
    }
    required init?(coder: NSCoder) { fatalError() }
    override var isFlipped: Bool { true }

    var tint: NSColor { pct >= 85 ? .systemRed : (pct >= 60 ? .systemOrange : .systemGreen) }

    override func draw(_ dirtyRect: NSRect) {
        let w = bounds.width, pad: CGFloat = 16
        let labelAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13, weight: .medium), .foregroundColor: NSColor.labelColor]
        (label as NSString).draw(at: NSPoint(x: pad, y: 8), withAttributes: labelAttrs)

        let pctText = "\(Int(pct.rounded()))%" as NSString
        let pctAttrs: [NSAttributedString.Key: Any] = [.font: NSFont.monospacedDigitSystemFont(ofSize: 14, weight: .semibold), .foregroundColor: tint]
        let sz = pctText.size(withAttributes: pctAttrs)
        pctText.draw(at: NSPoint(x: w - pad - sz.width, y: 7), withAttributes: pctAttrs)

        let barRect = NSRect(x: pad, y: 30, width: w - pad * 2, height: 9)
        NSColor.quaternaryLabelColor.setFill()
        NSBezierPath(roundedRect: barRect, xRadius: 4.5, yRadius: 4.5).fill()
        if let plan = plan {
            var g = barRect; g.size.width = max(9, barRect.width * CGFloat(plan / 100))
            NSColor.systemBlue.withAlphaComponent(0.3).setFill()
            NSBezierPath(roundedRect: g, xRadius: 4.5, yRadius: 4.5).fill()
        }
        let frac = CGFloat(max(0, min(1, pct / 100)))
        if frac > 0 {
            var f = barRect; f.size.width = max(9, barRect.width * frac)
            tint.setFill()
            NSBezierPath(roundedRect: f, xRadius: 4.5, yRadius: 4.5).fill()
        }

        if let plan = plan {
            let x = min(barRect.maxX - 1, barRect.minX + barRect.width * CGFloat(plan / 100))
            NSColor.systemBlue.setFill()
            NSBezierPath(roundedRect: NSRect(x: x - 1, y: barRect.minY - 3, width: 2.5, height: barRect.height + 6), xRadius: 1, yRadius: 1).fill()

            let diff = Int(plan.rounded()) - Int(pct.rounded())
            let note = diff > 0 ? "\(diff)% left" : (diff < 0 ? "\(-diff)% over" : "on plan")
            let text = "Plan \(Int(plan.rounded()))% · \(note)" as NSString
            let a: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11, weight: .medium), .foregroundColor: NSColor.systemBlue]
            text.draw(at: NSPoint(x: w - pad - text.size(withAttributes: a).width, y: 43), withAttributes: a)
        }

        if !reset.isEmpty {
            let a: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor]
            (reset as NSString).draw(at: NSPoint(x: pad, y: 43), withAttributes: a)
        }
    }
}
