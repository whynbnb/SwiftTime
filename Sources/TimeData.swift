import Foundation

struct TimeData {
    let birthDate: Date
    let expectedLifespan: Int
    var weekStart: WeekStart = .sunday
    var now: Date = Date()

    /// Gregorian calendar in the current timezone, configured with the
    /// selected first day of the week for week-based progress.
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.firstWeekday = weekStart.firstWeekday
        return calendar
    }

    /// Completed calendar days since birth, never negative.
    private var elapsedDays: Int {
        let days = calendar.dateComponents([.day], from: birthDate, to: now).day ?? 0
        return max(0, days)
    }

    /// Calendar days from birth until the end of the expected lifespan.
    private var totalDaysInLife: Int {
        let end = calendar.date(byAdding: .year, value: expectedLifespan, to: birthDate) ?? birthDate
        let days = calendar.dateComponents([.day], from: birthDate, to: end).day ?? 0
        return max(0, days)
    }

    var age: Double {
        let components = calendar.dateComponents([.year, .month, .day], from: birthDate, to: now)
        let years = Double(components.year ?? 0)
        let months = Double(components.month ?? 0)
        let days = Double(components.day ?? 0)
        return max(0, years + months / 12.0 + days / 365.25)
    }

    var lifeProgress: Double {
        return clamped(age / Double(max(expectedLifespan, 1)))
    }

    var yearProgress: Double {
        return progress(of: .year)
    }

    var monthProgress: Double {
        return progress(of: .month)
    }

    var weekProgress: Double {
        return progress(of: .weekOfYear)
    }

    var dayProgress: Double {
        return progress(of: .day)
    }

    private func progress(of component: Calendar.Component) -> Double {
        guard let interval = calendar.dateInterval(of: component, for: now) else { return 0 }
        let totalSeconds = interval.duration
        guard totalSeconds > 0 else { return 0 }
        let elapsedSeconds = now.timeIntervalSince(interval.start)
        return clamped(elapsedSeconds / totalSeconds)
    }

    private func clamped(_ value: Double) -> Double {
        guard value.isFinite else { return 0 }
        return min(max(value, 0), 1)
    }

    /// Real weeks in the expected lifespan, including leap days.
    var totalWeeksInLife: Int {
        return totalDaysInLife / 7
    }

    var weeksLived: Int {
        return elapsedDays / 7
    }

    var remainingWeeks: Int {
        return max(0, totalWeeksInLife - weeksLived)
    }

    var yearsLived: Int {
        let components = calendar.dateComponents([.year], from: birthDate, to: now)
        return max(0, components.year ?? 0)
    }

    var remainingYears: Int {
        return max(0, expectedLifespan - yearsLived)
    }

    /// Exact completed days since birth.
    var daysLived: Int {
        return elapsedDays
    }

    /// Exact days left until the end of the expected lifespan.
    var daysRemaining: Int {
        return max(0, totalDaysInLife - elapsedDays)
    }
}
