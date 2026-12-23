import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    var timer: Timer?

    func applicationDidFinishLaunching(_ n: Notification) {
        item.button?.image = makeIcon(percent: 0)
        item.button?.imagePosition = .imageLeft
        item.button?.title = " …"
        loadCache()
        if let w = lastGood { display(w, notes: ["Data from " + hhmm(lastGoodAt) + ", reloading…"], stale: true) }
        else { render(menuItems: [info("Loading…")]) }
        refresh()
    }

    func info(_ t: String) -> NSMenuItem { let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.isEnabled = false; return i }

    func render(menuItems: [NSMenuItem]) {
        let m = NSMenu()
        menuItems.forEach { m.addItem($0) }
        m.addItem(.separator())
        let r = NSMenuItem(title: "Refresh", action: #selector(refresh), keyEquivalent: "r"); r.target = self; m.addItem(r)
        let q = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"); m.addItem(q)
        item.menu = m
    }

    var lastGood: [String: Window]?
    var lastGoodAt: Date?
    var failures = 0
    var lastAttempt = Date.distantPast

    func schedule(_ seconds: TimeInterval) {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: false) { [weak self] _ in self?.refresh() }
    }

    func save(_ w: [String: Window]) {
        var d: [String: [Double]] = [:]
        for (k, v) in w { d[k] = [v.utilization, v.resetsAt?.timeIntervalSince1970 ?? 0] }
        UserDefaults.standard.set(d, forKey: "lastGood")
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lastGoodAt")
    }

    func loadCache() {
        guard let d = UserDefaults.standard.dictionary(forKey: "lastGood") as? [String: [Double]] else { return }
        var w: [String: Window] = [:]
        for (k, v) in d where v.count == 2 { w[k] = Window(utilization: v[0], resetsAt: v[1] > 0 ? Date(timeIntervalSince1970: v[1]) : nil) }
        lastGood = w
        let t = UserDefaults.standard.double(forKey: "lastGoodAt")
        lastGoodAt = t > 0 ? Date(timeIntervalSince1970: t) : nil
    }

    func hhmm(_ d: Date?) -> String {
        guard let d = d else { return "?" }
        let df = DateFormatter(); df.dateFormat = "HH:mm"; return df.string(from: d)
    }

    func display(_ w: [String: Window], notes: [String], stale: Bool) {
        let names = [("five_hour", "5-hour session"), ("seven_day", "7 days"),
                     ("seven_day_opus", "7 days · Opus"), ("seven_day_sonnet", "7 days · Sonnet")]
        var rows: [NSMenuItem] = []
        var pcts: [String: Double] = [:]
        for (k, label) in names {
            if let x = w[k] {
                let wasReset = stale && (x.resetsAt.map { $0 < Date() } ?? false)
                let pct = wasReset ? 0 : x.utilization
                pcts[k] = pct
                let it = NSMenuItem(); it.view = UsageRow(label: label, pct: pct, reset: wasReset ? "already reset" : fmtReset(x.resetsAt), plan: planPercent(key: k, resetsAt: x.resetsAt)); rows.append(it)
            }
        }
        let five = pcts["five_hour"].map { Int($0.rounded()) }
        let seven = pcts["seven_day"].map { Int($0.rounded()) }
        var title = ""
        if let f = five, let s = seven { title = "\(f)% · \(s)%" }
        else if let f = five { title = "\(f)%" }
        else if let s = seven { title = "\(s)%" }
        item.button?.image = makeIcon(percent: Double(five ?? seven ?? 0))
        item.button?.title = " " + title + (stale ? " ⚠︎" : "")
        if rows.isEmpty { rows = [info("No usage data")] }
        rows.append(.separator())
        notes.forEach { rows.append(info($0)) }
        render(menuItems: rows)
    }

    @objc func refresh() {
        if Date().timeIntervalSince(lastAttempt) < 15 { return }
        lastAttempt = Date()
        timer?.invalidate()
        fetchUsage { [weak self] res in
            DispatchQueue.main.async {
                guard let self = self else { return }
                switch res {
                case .success(let w):
                    self.failures = 0
                    self.lastGood = w; self.lastGoodAt = Date(); self.save(w)
                    self.display(w, notes: ["Updated at " + self.hhmm(Date())], stale: false)
                    self.schedule(300)
                case .failure(let e):
                    self.failures += 1
                    let ue = e as? UsageError
                    var delay: TimeInterval = 60
                    if ue?.code == 429 {
                        delay = min(1800, 300 * pow(2, Double(self.failures - 1)))
                        if let ra = ue?.retryAfter { delay = max(delay, ra) }
                    } else if self.failures > 2 {
                        delay = 300
                    }
                    let retry = "Retrying in " + (delay >= 120 ? "\(Int(delay / 60)) min" : "\(Int(delay)) sec")
                    if let w = self.lastGood {
                        self.display(w, notes: [e.localizedDescription, retry, "Showing data from " + self.hhmm(self.lastGoodAt)], stale: true)
                    } else {
                        self.item.button?.title = " ⚠︎"
                        self.render(menuItems: [self.info(e.localizedDescription), self.info(retry)])
                    }
                    self.schedule(delay)
                }
            }
        }
    }
}
