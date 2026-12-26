import Foundation

/// A playful breakdown of the time lived so far. Exact astronomy is used for
/// full moons; planetary ages use sidereal orbital periods; heartbeat, breath
/// and sleep figures are clearly marked estimates with fixed assumptions.
struct LifeUnits: Sendable {
    let fullMoonsSeen: Int
    let marsYears: Double
    let mercuryYears: Double
    let heartbeats: Int64
    let breaths: Int64
    let sleepYears: Double
}

enum LifeUnitsCalculator {
    static let secondsPerDay = 86_400.0
    static let daysPerGregorianYear = 365.2425
    /// Mars sidereal orbital period in Earth days.
    static let marsOrbitalDays = 686.98
    /// Mercury sidereal orbital period in Earth days.
    static let mercuryOrbitalDays = 87.9691
    static let heartbeatsPerMinute = 72.0
    static let breathsPerMinute = 16.0
    static let sleepFractionPerDay = 1.0 / 3.0

    static func calculate(
        birthDate: Date,
        now: Date = Date()
    ) -> LifeUnits {
        let elapsedSeconds = max(0, now.timeIntervalSince(birthDate))
        let elapsedDays = elapsedSeconds / secondsPerDay
        let elapsedYears = elapsedDays / daysPerGregorianYear
        let elapsedMinutes = elapsedSeconds / 60

        return LifeUnits(
            fullMoonsSeen: MoonPhase.fullMoonCount(from: birthDate, to: now),
            marsYears: elapsedDays / marsOrbitalDays,
            mercuryYears: elapsedDays / mercuryOrbitalDays,
            heartbeats: Int64((elapsedMinutes * heartbeatsPerMinute).rounded()),
            breaths: Int64((elapsedMinutes * breathsPerMinute).rounded()),
            sleepYears: elapsedYears * sleepFractionPerDay
        )
    }
}
