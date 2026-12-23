import Cocoa

// Menu bar app showing Claude usage (5-hour session / 7-day window).

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
