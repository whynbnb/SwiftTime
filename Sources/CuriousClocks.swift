import Foundation

struct DecimalClock: Sendable {
    let hours: Int
    let minutes: Int
    let seconds: Int

    /// `h:mm:ss` in decimal time: 10 hours per day, 100 minutes per hour,
    /// 100 seconds per minute.
    var formatted: String {
        String(format: "%d:%02d:%02d", hours, minutes, seconds)
    }
}

struct MayanLongCount: Sendable {
    let baktun: Int
    let katun: Int
    let tun: Int
    let winal: Int
    let kin: Int

    var formatted: String {
        "\(baktun).\(katun).\(tun).\(winal).\(kin)"
    }
}

/// Sideways ways of writing the current moment. Everything is pure arithmetic
/// on the system clock with fixed, documented conventions:
/// - Unix time counts seconds since 1970-01-01 00:00 UTC.
/// - Julian Day is the astronomical day number (noon-based) in UTC.
/// - Swatch Internet Time counts 1000 beats per day at UTC+1 (BMT).
/// - French decimal time converts the local civil clock to 10 × 100 × 100.
/// - The Mayan Long Count uses the GMT correlation 584283 for the local date.
enum CuriousClocks {
    static let unixEpochJD = 2_440_587.5
    static let gmtCorrelation = 584_283

    static func unixSeconds(at date: Date) -> Int64 {
        Int64(floor(date.timeIntervalSince1970))
    }

    static func unixHex(at date: Date) -> String {
        let seconds = unixSeconds(at: date)
        let prefix = seconds < 0 ? "-0x" : "0x"
        return prefix + String(seconds.magnitude, radix: 16, uppercase: true)
    }

    static func julianDay(at date: Date) -> Double {
        date.timeIntervalSince1970 / 86_400 + unixEpochJD
    }

    static func julianDayString(at date: Date) -> String {
        String(format: "%.5f", locale: Locale(identifier: "en_US_POSIX"), julianDay(at: date))
    }

    /// Beats since BMT midnight, in 0..<1000.
    static func swatchBeats(at date: Date) -> Double {
        let interval = date.timeIntervalSince1970
        let dayStart = floor(interval / 86_400) * 86_400
        let utcSeconds = interval - dayStart
        let bmtSeconds = (utcSeconds + 3_600).truncatingRemainder(dividingBy: 86_400)
        return bmtSeconds * 1_000 / 86_400
    }

    static func swatchString(at date: Date) -> String {
        let centibeats = Int((swatchBeats(at: date) * 100).rounded()) % 100_000
        return String(format: "@%03d.%02d", centibeats / 100, centibeats % 100)
    }

    static func decimalTime(at date: Date, timeZone: TimeZone = .current) -> DecimalClock {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let hours = parts.hour ?? 0
        let minutes = parts.minute ?? 0
        let seconds = parts.second ?? 0
        let nanoseconds = parts.nanosecond ?? 0
        let localSeconds = Double(hours * 3_600 + minutes * 60 + seconds)
            + Double(nanoseconds) / 1_000_000_000
        let total = min(99_999, max(0, Int(floor(localSeconds * 100_000 / 86_400))))

        return DecimalClock(
            hours: total / 10_000,
            minutes: (total / 100) % 100,
            seconds: total % 100
        )
    }

    static func mayanLongCount(at date: Date, timeZone: TimeZone = .current) -> MayanLongCount {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        let jdn = julianDayNumber(
            year: parts.year ?? 1970,
            month: parts.month ?? 1,
            day: parts.day ?? 1
        )
        let days = jdn - gmtCorrelation
        return MayanLongCount(
            baktun: days / 144_000,
            katun: (days % 144_000) / 7_200,
            tun: (days % 7_200) / 360,
            winal: (days % 360) / 20,
            kin: days % 20
        )
    }

    /// Integer Julian Day Number for a proleptic Gregorian calendar date.
    static func julianDayNumber(year: Int, month: Int, day: Int) -> Int {
        let a = (14 - month) / 12
        let y = year + 4_800 - a
        let m = month + 12 * a - 3
        return day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32_045
    }
}
