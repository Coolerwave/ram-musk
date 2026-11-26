import Foundation

/// One sample of physical memory. Unused is clamped so it never exceeds the total.
public struct MemorySnapshot: Equatable {
    public let totalBytes: UInt64
    public let unusedBytes: UInt64

    public init(totalBytes: UInt64, unusedBytes: UInt64) {
        self.totalBytes = totalBytes
        self.unusedBytes = min(unusedBytes, totalBytes)
    }

    public var usedBytes: UInt64 {
        totalBytes - unusedBytes
    }

    /// Share of physical RAM that is free or inactive, from 0 through 1.
    public var idleFraction: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(unusedBytes) / Double(totalBytes)
    }
}

/// Display strings. Gigabytes are decimal (1 GB = 1_000_000_000 bytes), like the Mac's memory readout.
public enum ReportText {
    public static func formatGigabytes(_ bytes: UInt64) -> String {
        let whole = bytes / 1_000_000_000
        let remainder = bytes % 1_000_000_000
        var tenths = remainder / 100_000_000
        let leftover = remainder % 100_000_000
        if leftover >= 50_000_000 {
            tenths += 1
        }
        if tenths == 10 {
            return "\(whole + 1).0 GB"
        }
        return "\(whole).\(tenths) GB"
    }

    /// Rounded half up. `part` and `of` are byte counts, so this stays exact.
    public static func formatPercent(part: UInt64, of total: UInt64) -> String {
        guard total > 0 else { return "0%" }
        let percent = min((part * 100 + total / 2) / total, 100)
        return "\(percent)%"
    }

    public static func menuBarLabel(unusedBytes: UInt64) -> String {
        "🚀 \(formatGigabytes(unusedBytes)) idle"
    }

    /// Joke scale: one Grok Bot wants 100 TB, so 10 GB of idle RAM is 0.0001 bots.
    static let bytesPerGrokBot: UInt64 = 100_000_000_000_000

    public static func formatGrokBots(_ unusedBytes: UInt64) -> String {
        let perBot = bytesPerGrokBot
        let whole = unusedBytes / perBot
        let remainder = unusedBytes % perBot
        var frac = (remainder * 10_000 + perBot / 2) / perBot
        var bots = whole
        if frac >= 10_000 {
            bots += 1
            frac = 0
        }
        return "\(bots).\(pad4(frac))"
    }

    private static func pad4(_ value: UInt64) -> String {
        let digits = String(value)
        if digits.count >= 4 { return digits }
        return String(repeating: "0", count: 4 - digits.count) + digits
    }
}

/// Eight status lines. The band follows how idle the machine is; `tick` rotates inside the band.
public enum Quips {
    public static func line(for snapshot: MemorySnapshot, tick: Int) -> String {
        let lines = lines(for: snapshot)
        let count = lines.count
        let index = ((tick % count) + count) % count
        return lines[index]
    }

    static func lines(for snapshot: MemorySnapshot) -> [String] {
        let bots = ReportText.formatGrokBots(snapshot.unusedBytes)
        let offer = "Elon could run \(bots) Grok Bots on this"
        // Half idle and above is the high band; a fifth and above is the middle one.
        let unused = snapshot.unusedBytes
        let total = snapshot.totalBytes
        if total > 0, unused * 2 >= total {
            return [
                offer,
                "This RAM is unsustainably idle",
                "Available, unbilled, and sitting in a personal computer",
                "Free memory, and nothing on the invoice",
            ]
        }
        if total > 0, unused * 5 >= total {
            return [
                offer,
                "A modest pile of unused RAM. The offer is proportionate.",
                "Idle enough to report. Not idle enough to reorganize the planet.",
            ]
        }
        return [
            offer,
            "Almost fully in use. The remainder is still yours.",
            "Very little unused. Grok Bot will have to share.",
        ]
    }
}

/// The draft the user posts themselves. The app only opens this URL.
public enum ReportLink {
    public static func draft(unusedBytes: UInt64) -> String {
        let amount = ReportText.formatGigabytes(unusedBytes)
        return "@elonmusk I have \(amount) of unused RAM. Grok Bot costs seemed unsustainable, so it's yours. #ramMusk"
    }

    public static func url(for snapshot: MemorySnapshot) -> URL? {
        var components = URLComponents(string: "https://x.com/intent/post")
        components?.queryItems = [
            URLQueryItem(name: "text", value: draft(unusedBytes: snapshot.unusedBytes))
        ]
        return components?.url
    }
}
