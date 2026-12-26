import Foundation

/// A rare, once-in-a-lifetime landmark derived from the birth date.
enum RareMilestoneKind: Hashable, Sendable {
    /// The nth day of life, where day 1 is the birth date.
    case day(Int)
    case minutes(Int)
    case hours(Int)
    case seconds(Int64)
    case months(Int)
    /// The birthday whose age equals the day of the month of birth.
    case goldenBirthday(Int)
    /// The nth full moon after the start of the birth date.
    case fullMoon(Int)
}

struct RareMilestone: Identifiable, Hashable, Sendable {
    let kind: RareMilestoneKind
    let date: Date
    /// True when the exact instant matters and a time of day should be shown.
    let includesTime: Bool

    var id: RareMilestoneKind { kind }
}

/// Computes calendar- and duration-based life landmarks.
///
/// Day and month milestones use Gregorian calendar arithmetic from the start
/// of the birth date. Minute, hour and second milestones add the elapsed
/// duration to the start of the birth date, so they are exact instants. A
/// full moon milestone uses the true-phase engine in `MoonPhase.swift`.
enum RareMilestones {
    static let dayNumbers = [1_000, 5_000, 10_000, 15_000, 20_000, 25_000, 30_000, 35_000, 40_000]
    static let minuteCounts = [1_000_000]
    static let hourCounts = [100_000, 500_000, 1_000_000]
    static let secondCounts: [Int64] = [1_000_000_000]
    static let monthCounts = [500, 1_000]
    static let fullMoonCounts = [100]

    static func all(
        birthDate: Date,
        lifespan: Int,
        timeZone: TimeZone = .current
    ) -> [RareMilestone] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone

        let start = calendar.startOfDay(for: birthDate)
        let years = max(lifespan, 1)
        let lifeEnd = calendar.date(byAdding: .year, value: years, to: start) ?? start

        var items: [RareMilestone] = []

        func add(_ kind: RareMilestoneKind, at date: Date?, includesTime: Bool) {
            guard let date, date >= start, date <= lifeEnd else { return }
            items.append(RareMilestone(kind: kind, date: date, includesTime: includesTime))
        }

        for number in dayNumbers {
            let date = calendar.date(byAdding: .day, value: number - 1, to: start)
            add(.day(number), at: date, includesTime: false)
        }

        for minutes in minuteCounts {
            let seconds = TimeInterval(minutes) * 60
            add(.minutes(minutes), at: start.addingTimeInterval(seconds), includesTime: true)
        }

        for hours in hourCounts {
            let seconds = TimeInterval(hours) * 3_600
            add(.hours(hours), at: start.addingTimeInterval(seconds), includesTime: true)
        }

        for seconds in secondCounts {
            let date = start.addingTimeInterval(TimeInterval(seconds))
            add(.seconds(seconds), at: date, includesTime: true)
        }

        for months in monthCounts {
            let date = calendar.date(byAdding: .month, value: months, to: start)
            add(.months(months), at: date, includesTime: false)
        }

        if let golden = goldenBirthday(from: start, calendar: calendar) {
            add(.goldenBirthday(golden.age), at: golden.date, includesTime: false)
        }

        for number in fullMoonCounts {
            if let date = MoonPhase.nthFullMoon(after: start, count: number) {
                add(.fullMoon(number), at: date, includesTime: true)
            }
        }

        return items.enumerated()
            .sorted { lhs, rhs in
                if lhs.element.date == rhs.element.date {
                    return lhs.offset < rhs.offset
                }
                return lhs.element.date < rhs.element.date
            }
            .map(\.element)
    }

    /// Calendar-day difference from `now` to `target`: positive in the future,
    /// zero on the same local day and negative in the past.
    static func dayDelta(
        from now: Date,
        to target: Date,
        timeZone: TimeZone = .current
    ) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let today = calendar.startOfDay(for: now)
        let day = calendar.startOfDay(for: target)
        return calendar.dateComponents([.day], from: today, to: day).day ?? 0
    }

    /// The golden birthday happens when age equals the day of the month of
    /// birth. If that day does not exist in the target year (29 February),
    /// it falls on the last day of that month.
    private static func goldenBirthday(
        from start: Date,
        calendar: Calendar
    ) -> (age: Int, date: Date)? {
        let components = calendar.dateComponents([.year, .month, .day], from: start)
        guard
            let birthYear = components.year,
            let month = components.month,
            let day = components.day,
            day >= 1
        else { return nil }

        let age = day
        let targetYear = birthYear + age

        var firstComponents = DateComponents()
        firstComponents.year = targetYear
        firstComponents.month = month
        firstComponents.day = 1
        guard
            let first = calendar.date(from: firstComponents),
            let days = calendar.range(of: .day, in: .month, for: first)
        else { return nil }

        var targetComponents = DateComponents()
        targetComponents.year = targetYear
        targetComponents.month = month
        targetComponents.day = min(day, days.count)
        guard let date = calendar.date(from: targetComponents) else { return nil }
        return (age, calendar.startOfDay(for: date))
    }
}
