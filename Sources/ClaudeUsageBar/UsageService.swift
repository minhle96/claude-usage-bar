import Cocoa

// Reads the Claude Code OAuth token from the macOS Keychain at runtime
// and fetches usage from the Anthropic API.

struct Window { let utilization: Double; let resetsAt: Date? }

func readToken() -> String? {
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/security")
    p.arguments = ["find-generic-password", "-s", "Claude Code-credentials", "-w"]
    let out = Pipe(); p.standardOutput = out; p.standardError = Pipe()
    do { try p.run() } catch { return nil }
    let data = out.fileHandleForReading.readDataToEndOfFile()
    p.waitUntilExit()
    guard p.terminationStatus == 0,
          let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
          let oauth = obj["claudeAiOauth"] as? [String: Any],
          let token = oauth["accessToken"] as? String else { return nil }
    return token
}

func parseDate(_ s: String?) -> Date? {
    guard let s = s else { return nil }
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let d = f.date(from: s) { return d }
    f.formatOptions = [.withInternetDateTime]
    return f.date(from: s)
}

struct UsageError: LocalizedError {
    let code: Int; let message: String; let retryAfter: TimeInterval?
    var errorDescription: String? { message }
}

func fetchUsage(completion: @escaping (Result<[String: Window], Error>) -> Void) {
    guard let token = readToken() else {
        completion(.failure(UsageError(code: 1, message: "Cannot read token. Run `claude` and sign in.", retryAfter: nil)))
        return
    }
    var req = URLRequest(url: URL(string: "https://api.anthropic.com/api/oauth/usage")!)
    req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    req.setValue("oauth-2025-04-20", forHTTPHeaderField: "anthropic-beta")
    req.timeoutInterval = 15
    URLSession.shared.dataTask(with: req) { data, resp, err in
        if let err = err { completion(.failure(err)); return }
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard code == 200, let data = data,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            let ra = ((resp as? HTTPURLResponse)?.value(forHTTPHeaderField: "Retry-After")).flatMap { Double($0) }
            let msg = code == 429 ? "Rate limited (HTTP 429)"
                    : code == 401 ? "Token expired (HTTP 401): open `claude` once to refresh it"
                    : "API returned HTTP \(code)"
            completion(.failure(UsageError(code: code, message: msg, retryAfter: ra)))
            return
        }
        var result: [String: Window] = [:]
        for (k, v) in obj {
            if let d = v as? [String: Any], let u = d["utilization"] as? Double {
                result[k] = Window(utilization: u, resetsAt: parseDate(d["resets_at"] as? String))
            }
        }
        completion(.success(result))
    }.resume()
}

func fmtReset(_ d: Date?) -> String {
    guard let d = d else { return "" }
    let s = Int(d.timeIntervalSinceNow)
    if s <= 0 { return "resetting soon" }
    let h = s / 3600, m = (s % 3600) / 60
    return h >= 24 ? "resets in \(h / 24)d \(h % 24)h" : "resets in \(h)h \(m)m"
}
