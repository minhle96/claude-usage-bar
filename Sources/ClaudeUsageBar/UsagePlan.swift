import Cocoa

// Target usage by the end of the current slice (1 hour of the 7-day window,
// 1 minute of the 5-hour session), so that nothing is left unused at reset.
func planPercent(key: String, resetsAt: Date?, now: Date = Date()) -> Double? {
    guard let reset = resetsAt else { return nil }
    let window: Double = key == "five_hour" ? 5 * 3600 : 7 * 86400
    let step: Double = key == "five_hour" ? 60 : 3600
    let remaining = reset.timeIntervalSince(now)
    guard remaining > 0, remaining <= window + 60 else { return nil }
    let slices = floor(max(0, window - remaining) / step) + 1
    return min(100, slices * step / window * 100)
}
