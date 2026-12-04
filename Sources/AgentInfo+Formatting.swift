import Foundation

public extension AgentInfo {
    var durationText: String {
        formatMs(durationMs)
    }

    var apiDurationText: String {
        formatMs(apiDurationMs)
    }

    var contextWindowText: String {
        guard contextWindow > 0 else {
            return ""
        }
        let millions = Double(contextWindow) / 1_000_000.0
        if millions == Double(Int(millions)) {
            return "\(Int(millions))M"
        }
        return String(format: "%.1fM", millions)
    }

    var idleDuration: TimeInterval {
        Date().timeIntervalSince(updatedAtDate)
    }

    var idleText: String {
        let mins = Int(idleDuration) / 60
        if mins < 1 {
            return ""
        }
        if mins < 60 {
            return "\(mins)m idle"
        }
        return "\(mins / 60)h \(mins % 60)m idle"
    }

    private func formatMs(_ ms: Double) -> String {
        let totalSec = Int(ms) / 1_000
        let mins = totalSec / 60
        let secs = totalSec % 60
        if mins < 60 {
            return "\(mins)m \(secs)s"
        }
        return "\(mins / 60)h \(mins % 60)m"
    }
}
