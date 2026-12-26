import Foundation

/// Recurring calendar curiosities found by deterministic Gregorian rules.
enum DatePatternKind: String, CaseIterable, Identifiable, Sendable {
    case friday13
    case palindrome
    case sameTail
    case twin
    case squareDay
    case leapDay

    var id: String { rawValue }
}

struct SquareDayDetail: Sendable, Hashable {
    let dayOfYear: Int
    let daysInYear: Int
    let root: Int
}

struct DatePatternEvent: Identifiable, Sendable {
    let kind: DatePatternKind
    let date: Date
    let squareDay: SquareDayDetail?

    var id: DatePatternKind { kind }
}

/// Finds the next occurrence on or after a given local date for each pattern.
enum DatePatterns {
    static func events(
        startingFrom date: Date,
        timeZone: TimeZone = .current
    ) -> [DatePatternEvent] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let start = calendar.startOfDay(for: date)

        var result: [DatePatternEvent] = []

        if let date = nextFridayThe13th(from: start, calendar: calendar) {
            result.append(DatePatternEvent(kind: .friday13, date: date, squareDay: nil))
        }
        if let date = nextPalindromeDate(from: start, calendar: calendar) {
            result.append(DatePatternEvent(kind: .palindrome, date: date, squareDay: nil))
        }
        if let date = nextSameTailDate(from: start, calendar: calendar) {
            result.append(DatePatternEvent(kind: .sameTail, date: date, squareDay: nil))
        }
        if let date = nextTwinDate(from: start, calendar: calendar) {
            result.append(DatePatternEvent(kind: .twin, date: date, squareDay: nil))
        }
        if let match = nextSquareDay(from: start, calendar: calendar) {
            result.append(DatePatternEvent(
                kind: .squareDay,
                date: match.date,
                squareDay: match.detail
            ))
        }
        if let date = nextLeapDay(from: start, calendar: calendar) {
            result.append(DatePatternEvent(kind: .leapDay, date: date, squareDay: nil))
        }

        return result.sorted { lhs, rhs in
            if lhs.date == rhs.date {
                let left = DatePatternKind.allCases.firstIndex(of: lhs.kind) ?? 0
                let right = DatePatternKind.allCases.firstIndex(of: rhs.kind) ?? 0
                return left < right
            }
            return lhs.date < rhs.date
        }
    }

    // MARK: - Patterns

    /// 13th of a month falling on a Friday (Gregorian weekday 6).
    static func nextFridayThe13th(from start: Date, calendar: Calendar) -> Date? {
        let parts = calendar.dateComponents([.year, .month], from: start)
        var year = parts.year ?? 1970
        var month = parts.month ?? 1
        guard (1...9_999).contains(year) else { return nil }

        for _ in 0..<240 {
            if let candidate = makeDate(year: year, month: month, day: 13, calendar: calendar),
               candidate >= start,
               calendar.component(.weekday, from: candidate) == 6 {
                return candidate
            }
            month += 1
            if month > 12 {
                month = 1
                year += 1
            }
            if year > 9_999 { break }
        }
        return nil
    }

    /// YYYYMMDD reads the same in both directions. For a year `abcd`, the
    /// month must be `dc` and the day `ba`.
    static func nextPalindromeDate(from start: Date, calendar: Calendar) -> Date? {
        let parts = calendar.dateComponents([.year], from: start)
        let startYear = parts.year ?? 1970
        guard (1...9_999).contains(startYear) else { return nil }
        let endYear = min(9_999, startYear + 1_000)

        for year in startYear...endYear {
            let a = year / 1_000
            let b = (year / 100) % 10
            let c = (year / 10) % 10
            let d = year % 10
            let month = d * 10 + c
            let day = b * 10 + a

            guard (1...12).contains(month),
                  day >= 1,
                  day <= daysInMonth(year: year, month: month, calendar: calendar),
                  let candidate = makeDate(year: year, month: month, day: day, calendar: calendar),
                  candidate >= start
            else { continue }
            return candidate
        }
        return nil
    }

    /// YY = MM = DD (for example 2012-12-12, then 2101-01-01).
    static func nextSameTailDate(from start: Date, calendar: Calendar) -> Date? {
        let parts = calendar.dateComponents([.year], from: start)
        let startYear = parts.year ?? 1970
        guard (1...9_999).contains(startYear) else { return nil }
        let endYear = min(9_999, startYear + 200)

        for year in startYear...endYear {
            let value = year % 100
            guard (1...12).contains(value),
                  let candidate = makeDate(year: year, month: value, day: value, calendar: calendar),
                  candidate >= start
            else { continue }
            return candidate
        }
        return nil
    }

    /// Month number equals day number (1 January, 2 February, ...).
    static func nextTwinDate(from start: Date, calendar: Calendar) -> Date? {
        for offset in 0...400 {
            guard let candidate = calendar.date(byAdding: .day, value: offset, to: start)
            else { continue }
            let parts = calendar.dateComponents([.month, .day], from: candidate)
            if parts.month == parts.day {
                return calendar.startOfDay(for: candidate)
            }
        }
        return nil
    }

    /// Day of the year is a perfect square (day 361 = 19², for instance).
    static func nextSquareDay(
        from start: Date,
        calendar: Calendar
    ) -> (date: Date, detail: SquareDayDetail)? {
        for offset in 0...400 {
            guard let candidate = calendar.date(byAdding: .day, value: offset, to: start)
            else { continue }
            let day = calendar.ordinality(of: .day, in: .year, for: candidate) ?? 0
            guard day > 0 else { continue }
            let root = Int(Double(day).squareRoot())
            guard root * root == day else { continue }
            let daysInYear = calendar.range(of: .day, in: .year, for: candidate)?.count ?? 365
            return (
                calendar.startOfDay(for: candidate),
                SquareDayDetail(dayOfYear: day, daysInYear: daysInYear, root: root)
            )
        }
        return nil
    }

    /// Next 29 February in a Gregorian leap year.
    static func nextLeapDay(from start: Date, calendar: Calendar) -> Date? {
        let parts = calendar.dateComponents([.year], from: start)
        let startYear = parts.year ?? 1970
        guard (1...9_999).contains(startYear) else { return nil }
        let endYear = min(9_999, startYear + 12)

        for year in startYear...endYear where isLeapYear(year) {
            if let candidate = makeDate(year: year, month: 2, day: 29, calendar: calendar),
               candidate >= start {
                return candidate
            }
        }
        return nil
    }

    // MARK: - Helpers

    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    static func daysInMonth(year: Int, month: Int, calendar: Calendar) -> Int {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        guard let first = calendar.date(from: components),
              let range = calendar.range(of: .day, in: .month, for: first)
        else { return 0 }
        return range.count
    }

    private static func makeDate(
        year: Int,
        month: Int,
        day: Int,
        calendar: Calendar
    ) -> Date? {
        guard (1...12).contains(month),
              day >= 1,
              day <= daysInMonth(year: year, month: month, calendar: calendar)
        else { return nil }
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        guard let date = calendar.date(from: components) else { return nil }
        return calendar.startOfDay(for: date)
    }
}
