import Foundation

struct DoomsdayResult: Sendable, Equatable {
    let year: Int
    let month: Int
    let day: Int
    /// 0 = Sunday ... 6 = Saturday, matching Foundation's weekday - 1.
    let weekday: Int
    let centuryAnchor: Int
    let doomsdayIndex: Int
    let yearOfCentury: Int
    let leapYears: Int
    let anchorDay: Int
    let offset: Int
    let isLeapYear: Bool
}

/// John Conway's Doomsday algorithm for the proleptic Gregorian calendar.
/// Weekdays use 0 = Sunday ... 6 = Saturday.
enum DoomsdayCalculator {
    static func isLeapYear(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }

    /// Anchor weekday for the 100-year block (`year / 100`).
    /// 1900s → Wednesday, 2000s → Tuesday, 2100s → Sunday.
    static func anchorIndex(forCentury century: Int) -> Int {
        let value = (5 * (century % 4) + 2) % 7
        return value < 0 ? value + 7 : value
    }

    static func doomsdayIndex(forYear year: Int) -> Int {
        let century = year / 100
        let yy = year % 100
        let anchor = anchorIndex(forCentury: century)
        let leaps = yy / 4
        return (anchor + yy + leaps) % 7
    }

    /// A memorable date in the month that always falls on the Doomsday
    /// weekday: 1/3 or 1/4 (leap), 2/28 or 2/29 (leap), 3/14, 4/4, 5/9, 6/6,
    /// 7/11, 8/8, 9/5, 10/10, 11/7, 12/12.
    static func anchorDay(forMonth month: Int, year: Int) -> Int {
        switch month {
        case 1: return isLeapYear(year) ? 4 : 3
        case 2: return isLeapYear(year) ? 29 : 28
        case 3: return 14
        case 4: return 4
        case 5: return 9
        case 6: return 6
        case 7: return 11
        case 8: return 8
        case 9: return 5
        case 10: return 10
        case 11: return 7
        case 12: return 12
        default: return 0
        }
    }

    static func weekday(for date: Date, timeZone: TimeZone = .current) -> DoomsdayResult? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard
            let year = parts.year,
            let month = parts.month,
            let day = parts.day,
            year >= 1,
            (1...12).contains(month),
            day >= 1
        else { return nil }
        return weekday(year: year, month: month, day: day)
    }

    static func weekday(year: Int, month: Int, day: Int) -> DoomsdayResult? {
        guard year >= 1, (1...12).contains(month), day >= 1 else { return nil }
        let leap = isLeapYear(year)
        let anchorDay = anchorDay(forMonth: month, year: year)
        let century = year / 100
        let yy = year % 100
        let leaps = yy / 4
        let centuryAnchor = anchorIndex(forCentury: century)
        let doomsday = (centuryAnchor + yy + leaps) % 7
        let offset = day - anchorDay
        let weekday = ((doomsday + offset) % 7 + 7) % 7

        return DoomsdayResult(
            year: year,
            month: month,
            day: day,
            weekday: weekday,
            centuryAnchor: centuryAnchor,
            doomsdayIndex: doomsday,
            yearOfCentury: yy,
            leapYears: leaps,
            anchorDay: anchorDay,
            offset: offset,
            isLeapYear: leap
        )
    }
}
