import Foundation

/// The eight traditional phases of the lunar cycle.
enum MoonPhaseKind: Int, CaseIterable, Sendable {
    case newMoon = 0
    case waxingCrescent
    case firstQuarter
    case waxingGibbous
    case fullMoon
    case waningGibbous
    case lastQuarter
    case waningCrescent

    var glyph: String {
        switch self {
        case .newMoon: return "🌑"
        case .waxingCrescent: return "🌒"
        case .firstQuarter: return "🌓"
        case .waxingGibbous: return "🌔"
        case .fullMoon: return "🌕"
        case .waningGibbous: return "🌖"
        case .lastQuarter: return "🌗"
        case .waningCrescent: return "🌘"
        }
    }
}

struct MoonPhaseInfo: Sendable {
    let kind: MoonPhaseKind
    /// Position in the synodic cycle, 0 at new moon and approaching 1.
    let fraction: Double
    /// Fraction of the disc illuminated, 0...1.
    let illumination: Double
    /// Days since the most recent new moon.
    let ageDays: Double
    let previousNewMoon: Date
    let nextNewMoon: Date
    let nextFullMoon: Date
}

/// True phases of the Moon using the truncated periodic series from Jean
/// Meeus, *Astronomical Algorithms* (2nd ed., chapter 49), with the Espenak
/// & Meeus ΔT polynomials converting Terrestrial Time to UTC. New and full
/// moons are accurate to well under a minute for the years this app covers.
enum MoonPhase {
    private static let synodicMonth = 29.530588853
    private static let phaseEpoch = 2_451_550.09765
    private static let unixEpochJD = 2_440_587.5
    private static let secondsPerDay = 86_400.0
    private static let degreesToRadians = Double.pi / 180.0

    // MARK: - Public API

    static func info(at date: Date) -> MoonPhaseInfo {
        let nextNewK = firstLunation(after: date, offset: 0)
        let previousNewK = nextNewK - 1

        let previousNew = phaseDate(lunation: previousNewK, offset: 0)
        let nextNew = phaseDate(lunation: nextNewK, offset: 0)
        let nextFull = phaseDate(lunation: firstLunation(after: date, offset: 0.5), offset: 0.5)

        let cycle = nextNew.timeIntervalSince(previousNew)
        let fraction: Double
        if cycle > 0 {
            let raw = date.timeIntervalSince(previousNew) / cycle
            fraction = min(max(raw, 0), 1)
        } else {
            fraction = 0
        }

        let phaseIndex = Int((fraction * 8 + 0.5).rounded(.down)) % 8
        let kind = MoonPhaseKind(rawValue: phaseIndex) ?? .newMoon
        let illumination = (1 - cos(2 * Double.pi * fraction)) / 2
        let age = fraction * synodicMonth

        return MoonPhaseInfo(
            kind: kind,
            fraction: fraction,
            illumination: min(max(illumination, 0), 1),
            ageDays: age,
            previousNewMoon: previousNew,
            nextNewMoon: nextNew,
            nextFullMoon: nextFull
        )
    }

    static func nextFullMoon(after date: Date) -> Date {
        phaseDate(lunation: firstLunation(after: date, offset: 0.5), offset: 0.5)
    }

    static func nextNewMoon(after date: Date) -> Date {
        phaseDate(lunation: firstLunation(after: date, offset: 0), offset: 0)
    }

    /// The instant of the `count`-th full moon strictly after `date`.
    static func nthFullMoon(after date: Date, count: Int) -> Date? {
        guard count >= 1 else { return nil }
        let first = firstLunation(after: date, offset: 0.5)
        return phaseDate(lunation: first + count - 1, offset: 0.5)
    }

    /// Number of full moons strictly after `start` and at or before `end`.
    static func fullMoonCount(from start: Date, to end: Date) -> Int {
        guard end > start else { return 0 }
        let first = firstLunation(after: start, offset: 0.5)
        let afterEnd = firstLunation(after: end, offset: 0.5)
        return max(0, afterEnd - first)
    }

    // MARK: - Lunation search

    /// Integer lunation index `n` of the first phase (new when offset is 0,
    /// full when offset is 0.5) strictly after `date`.
    private static func firstLunation(after date: Date, offset: Double) -> Int {
        let jd = julianDay(from: date)
        let approximateK = (jd - phaseEpoch) / synodicMonth
        var n = Int((approximateK - offset).rounded(.down)) - 2
        for _ in 0..<16 {
            if phaseDate(lunation: n, offset: offset) > date {
                return n
            }
            n += 1
        }
        return n
    }

    // MARK: - Meeus chapter 49

    private static func phaseDate(lunation n: Int, offset: Double) -> Date {
        let k = Double(n) + offset
        let t = k / 1236.85
        let t2 = t * t
        let t3 = t2 * t
        let t4 = t3 * t

        var jde = phaseEpoch
            + synodicMonth * k
            + 0.0001337 * t2
            - 0.000000150 * t3
            + 0.00000000073 * t4

        let e = 1 - 0.002516 * t - 0.0000074 * t2
        let m = rad(2.5534 + 29.10535670 * k - 0.0000014 * t2 - 0.00000011 * t3)
        let mp = rad(
            201.5643 + 385.81693528 * k + 0.0107582 * t2
                + 0.00001238 * t3 - 0.000000058 * t4
        )
        let f = rad(
            160.7108 + 390.67050284 * k - 0.0016118 * t2
                - 0.00000227 * t3 + 0.000000011 * t4
        )
        let omega = rad(
            124.7746 - 1.56375588 * k + 0.0020672 * t2 + 0.00000215 * t3
        )

        let isFull = abs(offset - 0.5) < 0.001
        let c1 = isFull ? -0.40614 : -0.40720
        let c2 = isFull ? 0.17302 : 0.17241
        let c3 = isFull ? 0.01614 : 0.01608
        let c4 = isFull ? 0.01043 : 0.01039
        let c5 = isFull ? 0.00734 : 0.00739
        let c6 = isFull ? -0.00515 : -0.00514
        let c7 = isFull ? 0.00209 : 0.00208

        var correction = c1 * sin(mp)
            + c2 * e * sin(m)
            + c3 * sin(2 * mp)
            + c4 * sin(2 * f)
            + c5 * e * sin(mp - m)
            + c6 * e * sin(mp + m)
            + c7 * e * e * sin(2 * m)
            - 0.00111 * sin(mp - 2 * f)
            - 0.00057 * sin(mp + 2 * f)
            + 0.00056 * e * sin(2 * mp + m)
            - 0.00042 * sin(3 * mp)
            + 0.00042 * e * sin(m + 2 * f)
            + 0.00038 * e * sin(m - 2 * f)
            - 0.00024 * e * sin(2 * mp - m)
            - 0.00017 * sin(omega)
            - 0.00007 * sin(mp + 2 * m)
            + 0.00004 * sin(2 * mp - 2 * f)
            + 0.00004 * sin(3 * m)
            + 0.00003 * sin(mp + m - 2 * f)
            + 0.00003 * sin(2 * mp + 2 * f)
            - 0.00003 * sin(mp + m + 2 * f)
            + 0.00003 * sin(mp - m + 2 * f)
            - 0.00002 * sin(mp - m - 2 * f)
            - 0.00002 * sin(3 * mp + m)
            + 0.00002 * sin(4 * mp)

        // Additional planetary arguments (A1...A14).
        correction += 0.000325 * sin(rad(299.77 + 0.107408 * k - 0.009173 * t2))
        correction += 0.000165 * sin(rad(251.88 + 0.016321 * k))
        correction += 0.000164 * sin(rad(251.83 + 26.651886 * k))
        correction += 0.000126 * sin(rad(349.42 + 36.412478 * k))
        correction += 0.000110 * sin(rad(84.66 + 18.206239 * k))
        correction += 0.000062 * sin(rad(141.74 + 53.303771 * k))
        correction += 0.000060 * sin(rad(207.14 + 2.453732 * k))
        correction += 0.000056 * sin(rad(154.84 + 7.306860 * k))
        correction += 0.000047 * sin(rad(34.52 + 27.261239 * k))
        correction += 0.000042 * sin(rad(207.19 + 0.121824 * k))
        correction += 0.000040 * sin(rad(291.34 + 1.844379 * k))
        correction += 0.000037 * sin(rad(161.72 + 24.198154 * k))
        correction += 0.000035 * sin(rad(239.56 + 25.513099 * k))
        correction += 0.000023 * sin(rad(331.55 + 3.592518 * k))

        jde += correction

        let deltaT = deltaTSeconds(julianDay: jde)
        let unixSeconds = (jde - unixEpochJD) * secondsPerDay - deltaT
        return Date(timeIntervalSince1970: unixSeconds)
    }

    private static func rad(_ degrees: Double) -> Double {
        degrees * degreesToRadians
    }

    /// Julian Day (UTC) for a `Date`.
    private static func julianDay(from date: Date) -> Double {
        date.timeIntervalSince1970 / secondsPerDay + unixEpochJD
    }

    // MARK: - ΔT (TT - UT), Espenak & Meeus polynomial expressions

    private static func deltaTSeconds(julianDay jd: Double) -> Double {
        let year = 2000 + (jd - 2_451_545.0) / 365.25

        if year >= 2005, year < 2050 {
            let t = year - 2000
            return 62.92 + 0.32217 * t + 0.005589 * t * t
        } else if year >= 2050, year <= 2150 {
            let u = (year - 1820) / 100
            return -20 + 32 * u * u - 0.5628 * (2150 - year)
        } else if year >= 1986, year < 2005 {
            let t = year - 2000
            return 63.86 + 0.3345 * t - 0.060374 * t * t
                + 0.0017275 * t * t * t
                + 0.000651814 * pow(t, 4)
                + 0.00002373599 * pow(t, 5)
        } else if year >= 1961, year < 1986 {
            let t = year - 1975
            return 45.45 + 1.067 * t - t * t / 260 - t * t * t / 718
        } else if year >= 1941, year < 1961 {
            let t = year - 1950
            return 29.07 + 0.407 * t - t * t / 233 + t * t * t / 2547
        } else if year >= 1920, year < 1941 {
            let t = year - 1920
            return 21.20 + 0.84493 * t - 0.076100 * t * t + 0.0020936 * t * t * t
        } else if year >= 1900, year < 1920 {
            let t = year - 1900
            return -2.79 + 1.494119 * t - 0.0598939 * t * t
                + 0.0061966 * t * t * t - 0.000197 * pow(t, 4)
        } else if year >= 1860, year < 1900 {
            let t = year - 1860
            return 7.62 + 0.5737 * t - 0.251754 * t * t
                + 0.01680668 * t * t * t
                - 0.0004473624 * pow(t, 4)
                + pow(t, 5) / 233174
        } else if year >= 1800, year < 1860 {
            let t = year - 1800
            return 13.72 - 0.332447 * t + 0.0068612 * t * t
                + 0.0041116 * t * t * t
                - 0.00037436 * pow(t, 4)
                + 0.0000121272 * pow(t, 5)
                - 0.0000001699 * pow(t, 6)
                + 0.000000000875 * pow(t, 7)
        } else {
            // Long-term parabola outside the tabulated range. Good enough to
            // keep the date correct; the app's birth dates are contemporary.
            let u = (year - 1820) / 100
            return -20 + 32 * u * u
        }
    }
}
