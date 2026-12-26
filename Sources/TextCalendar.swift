import Foundation

/// The plain-text calendar styles: the original Unicode Calendar Generator
/// families plus extra rounded, heavy, minimal and pure-ASCII designs.
enum CalendarTextStyle: String, CaseIterable, Identifiable, Sendable {
    case doubleBox
    case singleBox
    case rounded
    case heavy
    case minimal
    case ascii
    case typewriter
    case circled
    case sansSerif

    var id: String { rawValue }

    var titleKey: LocalizedKey {
        switch self {
        case .doubleBox: return .calendarStyleDoubleBox
        case .singleBox: return .calendarStyleSingleBox
        case .rounded: return .calendarStyleRounded
        case .heavy: return .calendarStyleHeavy
        case .minimal: return .calendarStyleMinimal
        case .ascii: return .calendarStyleASCII
        case .typewriter: return .calendarStyleTypewriter
        case .circled: return .calendarStyleCircled
        case .sansSerif: return .calendarStyleSansSerif
        }
    }
}

/// Builds plain-text, Unicode-only monthly calendars. Every style is laid
/// out for a monospaced font and keeps all lines aligned for the Gregorian
/// calendar, including weeks that start on Monday.
enum TextCalendarGenerator {

    private struct DayCell {
        let day: Int?
        let isSelected: Bool
    }

    private static let monthNames = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    /// Weekday abbreviations in Sunday-first order.
    private static let weekdayNames = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    // MARK: - Public API

    static func daysInMonth(year: Int, month: Int) -> Int {
        let calendar = gregorianCalendar()
        guard let first = firstDay(year: year, month: month, calendar: calendar),
              let range = calendar.range(of: .day, in: .month, for: first)
        else { return 30 }
        return range.count
    }

    struct DateInfo: Sendable {
        let isoWeek: Int
        let dayOfYear: Int
        let daysInYear: Int
        let daysRemaining: Int
    }

    static func dateInfo(year: Int, month: Int, day: Int) -> DateInfo? {
        let calendar = gregorianCalendar()
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        guard let date = calendar.date(from: components) else { return nil }

        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let daysInYear = calendar.range(of: .day, in: .year, for: date)?.count ?? 365
        var isoCalendar = Calendar(identifier: .iso8601)
        isoCalendar.timeZone = calendar.timeZone
        let isoWeek = isoCalendar.component(.weekOfYear, from: date)
        return DateInfo(
            isoWeek: isoWeek,
            dayOfYear: dayOfYear,
            daysInYear: daysInYear,
            daysRemaining: daysInYear - dayOfYear
        )
    }

    static func text(
        year: Int,
        month: Int,
        day: Int,
        style: CalendarTextStyle,
        weekStart: WeekStart
    ) -> String {
        let clampedMonth = min(max(month, 1), 12)
        let monthLength = daysInMonth(year: year, month: clampedMonth)
        let clampedDay = min(max(day, 1), monthLength)
        let monthName = monthNames[clampedMonth - 1]
        let yearString = String(year)
        let labels = weekdayLabels(for: weekStart)
        let weeks = makeWeeks(
            year: year,
            month: clampedMonth,
            day: clampedDay,
            monthLength: monthLength,
            weekStart: weekStart
        )

        switch style {
        case .doubleBox, .singleBox, .rounded, .heavy:
            guard let spec = boxSpec(for: style) else { return "" }
            return boxCalendar(
                monthName: monthName,
                yearString: yearString,
                labels: labels,
                weeks: weeks,
                spec: spec
            )
        case .minimal:
            return minimalCalendar(
                monthName: monthName,
                yearString: yearString,
                labels: labels,
                weeks: weeks
            )
        case .ascii:
            return asciiCalendar(
                monthName: monthName,
                yearString: yearString,
                labels: labels,
                weeks: weeks
            )
        case .typewriter:
            return typewriterCalendar(
                monthName: monthName,
                yearString: yearString,
                labels: labels,
                weeks: weeks
            )
        case .circled:
            return circledCalendar(
                monthName: monthName,
                labels: labels,
                weeks: weeks
            )
        case .sansSerif:
            return sansSerifCalendar(
                monthName: monthName,
                yearString: yearString,
                weeks: weeks
            )
        }
    }

    // MARK: - Calendar grid

    private static func gregorianCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        return calendar
    }

    private static func firstDay(year: Int, month: Int, calendar: Calendar) -> Date? {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = 1
        return calendar.date(from: components)
    }

    private static func weekdayLabels(for weekStart: WeekStart) -> [String] {
        let start = weekStart == .sunday ? 0 : 1
        return (0..<7).map { weekdayNames[(start + $0) % 7] }
    }

    private static func makeWeeks(
        year: Int,
        month: Int,
        day: Int,
        monthLength: Int,
        weekStart: WeekStart
    ) -> [[DayCell]] {
        let calendar = gregorianCalendar()
        let sundayIndex: Int
        if let first = firstDay(year: year, month: month, calendar: calendar) {
            // Calendar's weekday is 1...7 with Sunday = 1.
            sundayIndex = calendar.component(.weekday, from: first) - 1
        } else {
            sundayIndex = 0
        }
        let startIndex = weekStart == .sunday ? 0 : 1
        let leading = (sundayIndex - startIndex + 7) % 7

        var cells: [DayCell] = []
        cells.reserveCapacity(42)
        for _ in 0..<leading {
            cells.append(DayCell(day: nil, isSelected: false))
        }
        for value in 1...monthLength {
            cells.append(DayCell(day: value, isSelected: value == day))
        }
        while cells.count % 7 != 0 {
            cells.append(DayCell(day: nil, isSelected: false))
        }

        return stride(from: 0, to: cells.count, by: 7).map {
            Array(cells[$0..<($0 + 7)])
        }
    }

    private static func selectionPosition(in weeks: [[DayCell]]) -> (week: Int, column: Int)? {
        for (weekIndex, week) in weeks.enumerated() {
            if let column = week.firstIndex(where: { $0.isSelected }) {
                return (weekIndex, column)
            }
        }
        return nil
    }

    // MARK: - Box-drawing styles

    private struct BoxSpec {
        let topLeft: String
        let topRight: String
        let topFill: String
        let bottomLeft: String
        let bottomRight: String
        let bottomHorizontal: String
        let bottomJunction: String
        let weekHorizontal: String
        let outerVertical: String
        let innerVertical: String
        let titleFiller: String
        let blankCell: String
        let headerLeft: String
        let headerJunction: String
        let headerRight: String
        let weekLeft: String
        let weekJunction: String
        let weekRight: String
        let week0Left: String
        let week0Junction: String
        let week0Right: String
        let hasWeekdayHeader: Bool
    }

    private static func boxSpec(for style: CalendarTextStyle) -> BoxSpec? {
        switch style {
        case .doubleBox:
            return BoxSpec(
                topLeft: "╔", topRight: "╗", topFill: "═",
                bottomLeft: "╚", bottomRight: "╝",
                bottomHorizontal: "══", bottomJunction: "╧",
                weekHorizontal: "──", outerVertical: "║", innerVertical: "│",
                titleFiller: "░", blankCell: "░░",
                headerLeft: "", headerJunction: "", headerRight: "",
                weekLeft: "╟", weekJunction: "┼", weekRight: "╢",
                week0Left: "╟", week0Junction: "┬", week0Right: "╢",
                hasWeekdayHeader: false
            )
        case .singleBox:
            return BoxSpec(
                topLeft: "┌", topRight: "┐", topFill: "─",
                bottomLeft: "└", bottomRight: "┘",
                bottomHorizontal: "──", bottomJunction: "┴",
                weekHorizontal: "──", outerVertical: "│", innerVertical: "│",
                titleFiller: "▒", blankCell: "▒▒",
                headerLeft: "├", headerJunction: "┬", headerRight: "┤",
                weekLeft: "├", weekJunction: "┼", weekRight: "┤",
                week0Left: "├", week0Junction: "┼", week0Right: "┤",
                hasWeekdayHeader: true
            )
        case .rounded:
            return BoxSpec(
                topLeft: "╭", topRight: "╮", topFill: "─",
                bottomLeft: "╰", bottomRight: "╯",
                bottomHorizontal: "──", bottomJunction: "┴",
                weekHorizontal: "──", outerVertical: "│", innerVertical: "│",
                titleFiller: "·", blankCell: "··",
                headerLeft: "├", headerJunction: "┬", headerRight: "┤",
                weekLeft: "├", weekJunction: "┼", weekRight: "┤",
                week0Left: "├", week0Junction: "┼", week0Right: "┤",
                hasWeekdayHeader: true
            )
        case .heavy:
            return BoxSpec(
                topLeft: "┏", topRight: "┓", topFill: "━",
                bottomLeft: "┗", bottomRight: "┛",
                bottomHorizontal: "━━", bottomJunction: "┻",
                weekHorizontal: "━━", outerVertical: "┃", innerVertical: "┃",
                titleFiller: "▓", blankCell: "▓▓",
                headerLeft: "┣", headerJunction: "┳", headerRight: "┫",
                weekLeft: "┣", weekJunction: "╋", weekRight: "┫",
                week0Left: "┣", week0Junction: "╋", week0Right: "┫",
                hasWeekdayHeader: true
            )
        default:
            return nil
        }
    }

    private static func boxCalendar(
        monthName: String,
        yearString: String,
        labels: [String],
        weeks: [[DayCell]],
        spec: BoxSpec
    ) -> String {
        let paddingCount = max(0, 16 - monthName.count - yearString.count)

        let topBorder = spec.topLeft
            + String(repeating: spec.topFill, count: 20)
            + spec.topRight
        let titleLine = spec.outerVertical + " " + monthName + " "
            + String(repeating: spec.titleFiller, count: paddingCount) + " "
            + yearString + " " + spec.outerVertical

        func borderLine(left: String, horizontal: String, junction: String, right: String) -> [Character] {
            Array(left + horizontal + String(repeating: junction + horizontal, count: 6) + right)
        }

        var borders: [[Character]] = []
        for weekIndex in 0...weeks.count {
            if weekIndex == weeks.count {
                borders.append(borderLine(
                    left: spec.bottomLeft,
                    horizontal: spec.bottomHorizontal,
                    junction: spec.bottomJunction,
                    right: spec.bottomRight
                ))
            } else if weekIndex == 0 {
                borders.append(borderLine(
                    left: spec.week0Left,
                    horizontal: spec.weekHorizontal,
                    junction: spec.week0Junction,
                    right: spec.week0Right
                ))
            } else {
                borders.append(borderLine(
                    left: spec.weekLeft,
                    horizontal: spec.weekHorizontal,
                    junction: spec.weekJunction,
                    right: spec.weekRight
                ))
            }
        }

        var dayLines: [[Character]] = weeks.map { week in
            let cells = week.map { cell -> String in
                if let value = cell.day {
                    return String(format: "%02d", value)
                }
                return spec.blankCell
            }
            return Array(spec.outerVertical + cells.joined(separator: spec.innerVertical) + spec.outerVertical)
        }

        // Draw the double-line box around the selected day. All characters
        // occupy one monospace cell, so patching column indices is exact.
        if let selection = selectionPosition(in: weeks) {
            let start = 1 + selection.column * 3
            let leftBoundary = start - 1
            let rightBoundary = start + 2

            borders[selection.week][leftBoundary] = "╔"
            borders[selection.week][start] = "═"
            borders[selection.week][start + 1] = "═"
            borders[selection.week][rightBoundary] = "╗"

            dayLines[selection.week][leftBoundary] = "║"
            dayLines[selection.week][rightBoundary] = "║"

            borders[selection.week + 1][leftBoundary] = "╚"
            borders[selection.week + 1][start] = "═"
            borders[selection.week + 1][start + 1] = "═"
            borders[selection.week + 1][rightBoundary] = "╝"
        }

        var lines: [String] = [topBorder, titleLine]
        if spec.hasWeekdayHeader {
            lines.append(String(borderLine(
                left: spec.headerLeft,
                horizontal: spec.weekHorizontal,
                junction: spec.headerJunction,
                right: spec.headerRight
            )))
            lines.append(spec.outerVertical + labels.joined(separator: spec.innerVertical) + spec.outerVertical)
        }
        for weekIndex in weeks.indices {
            lines.append(String(borders[weekIndex]))
            lines.append(String(dayLines[weekIndex]))
        }
        lines.append(String(borders[weeks.count]))
        return lines.joined(separator: "\n")
    }

    // MARK: - Minimal style

    private static func minimalCalendar(
        monthName: String,
        yearString: String,
        labels: [String],
        weeks: [[DayCell]]
    ) -> String {
        let width = 22
        let title = "\(monthName) \(yearString)"
        let leading = max(0, (width - title.count) / 2)
        var lines = [String(repeating: " ", count: leading) + title]
        lines.append(" " + labels.joined(separator: " ") + " ")

        for week in weeks {
            var cells: [String] = []
            var selectedColumn: Int?
            for (column, cell) in week.enumerated() {
                cells.append(cell.day.map { String(format: "%02d", $0) } ?? "  ")
                if cell.isSelected {
                    selectedColumn = column
                }
            }
            // Alternating gaps and cells: gap j is at 2*j, cell i at 2*i + 1.
            var tokens: [String] = [" "]
            tokens.reserveCapacity(15)
            for cell in cells {
                tokens.append(cell)
                tokens.append(" ")
            }
            if let column = selectedColumn {
                tokens[column * 2] = "["
                tokens[column * 2 + 2] = "]"
            }
            lines.append(tokens.joined())
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Pure ASCII style

    private static func asciiCalendar(
        monthName: String,
        yearString: String,
        labels: [String],
        weeks: [[DayCell]]
    ) -> String {
        let innerWidth = 34
        let topBorder = "+" + String(repeating: "-", count: innerWidth) + "+"
        let padding = max(0, innerWidth - 2 - monthName.count - yearString.count)
        let titleLine = "| " + monthName + String(repeating: " ", count: padding) + yearString + " |"
        let cellBorder = "+" + Array(repeating: "----", count: 7).joined(separator: "+") + "+"
        let headerLine = "|"
            + labels.map { " \($0) " }.joined(separator: "|")
            + "|"

        var lines = [topBorder, titleLine, cellBorder, headerLine, cellBorder]
        for week in weeks {
            let cells = week.map { cell -> String in
                guard let value = cell.day else { return "    " }
                if cell.isSelected {
                    return String(format: "[%02d]", value)
                }
                return String(format: " %02d ", value)
            }
            lines.append("|" + cells.joined(separator: "|") + "|")
            lines.append(cellBorder)
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Typewriter style

    private static func typewriterCalendar(
        monthName: String,
        yearString: String,
        labels: [String],
        weeks: [[DayCell]]
    ) -> String {
        let title = stylize("\(monthName.uppercased()) – \(yearString)", with: mathMonospace)
        let header = stylize(labels.map { $0.uppercased() }.joined(separator: "|"), with: mathMonospace)
        var lines = [title, header, String(repeating: "-", count: 20)]

        for week in weeks {
            let cells = week.map { cell -> String in
                guard let value = cell.day else {
                    return stylize("XX", with: mathMonospace)
                }
                let raw = String(format: "%02d", value)
                if cell.isSelected {
                    return stylize(raw, with: sansSerifBold)
                }
                return stylize(raw, with: mathMonospace)
            }
            lines.append(cells.joined(separator: "|"))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Circled style

    private static func circledCalendar(
        monthName: String,
        labels: [String],
        weeks: [[DayCell]]
    ) -> String {
        let title = stylize(monthName.uppercased(), with: negativeSquared)
        let weekdayCells = labels.map { label in
            stylize(String(label.prefix(1)).uppercased(), with: squared)
        }
        let weekdayLine = " " + weekdayCells.joined(separator: " ") + " "
        var lines = [title, weekdayLine]

        for week in weeks {
            var cells: [String] = []
            var selectedColumn: Int?
            for (column, cell) in week.enumerated() {
                if let value = cell.day {
                    cells.append(circledNumber(value))
                } else {
                    // A wide ideographic zero matches the advance width of
                    // the circled numbers so the columns stay aligned.
                    cells.append("〇")
                }
                if cell.isSelected {
                    selectedColumn = column
                }
            }

            // Gaps and cells alternate: gap, cell, gap, cell, ... so the gap
            // before cell i is at 2*i and the gap after it at 2*i + 2.
            var tokens: [String] = []
            tokens.reserveCapacity(15)
            tokens.append(" ")
            for cell in cells {
                tokens.append(cell)
                tokens.append(" ")
            }
            if let column = selectedColumn {
                tokens[column * 2] = "["
                tokens[column * 2 + 2] = "]"
            }
            lines.append(tokens.joined())
        }
        return lines.joined(separator: "\n")
    }

    private static func circledNumber(_ value: Int) -> String {
        if (1...20).contains(value) {
            return String(UnicodeScalar(0x2460 + value - 1)!)
        }
        if (21...31).contains(value) {
            return String(UnicodeScalar(0x3251 + value - 21)!)
        }
        return String(value)
    }

    // MARK: - Sans-serif style

    private static func sansSerifCalendar(
        monthName: String,
        yearString: String,
        weeks: [[DayCell]]
    ) -> String {
        let title = stylize("\(monthName.uppercased()) – \(yearString)", with: sansSerifBold)
        var lines = [title]

        for week in weeks {
            let cells = week.map { cell -> String in
                guard let value = cell.day else {
                    return "🅇"
                }
                let raw = String(format: "%02d", value)
                if cell.isSelected {
                    return stylize(raw, with: sansSerifBold)
                }
                return stylize(raw, with: sansSerif)
            }
            lines.append(cells.joined(separator: "|"))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Unicode glyph maps

    private static func stylize(_ text: String, with map: [Character: String]) -> String {
        text.map { map[$0] ?? String($0) }.joined()
    }

    private static func makeMap(
        digits: UInt32,
        upper: UInt32,
        lower: UInt32? = nil
    ) -> [Character: String] {
        var map: [Character: String] = [:]
        for value in 0..<10 {
            let key = Character(String(value))
            map[key] = String(UnicodeScalar(digits + UInt32(value))!)
        }
        for value in 0..<26 {
            let upperScalar = UnicodeScalar(65 + UInt32(value))!
            let key = Character(String(upperScalar))
            map[key] = String(UnicodeScalar(upper + UInt32(value))!)
        }
        if let lower {
            for value in 0..<26 {
                let lowerScalar = UnicodeScalar(97 + UInt32(value))!
                let key = Character(String(lowerScalar))
                map[key] = String(UnicodeScalar(lower + UInt32(value))!)
            }
        }
        return map
    }

    private static func makeUpperMap(_ base: UInt32) -> [Character: String] {
        var map: [Character: String] = [:]
        for value in 0..<26 {
            let key = Character(String(UnicodeScalar(65 + UInt32(value))!))
            map[key] = String(UnicodeScalar(base + UInt32(value))!)
        }
        return map
    }

    private static let mathMonospace = makeMap(
        digits: 0x1D7F6,
        upper: 0x1D670,
        lower: 0x1D68A
    )

    private static let sansSerif = makeMap(
        digits: 0x1D7E2,
        upper: 0x1D5A0
    )

    private static let sansSerifBold = makeMap(
        digits: 0x1D7EC,
        upper: 0x1D5D4
    )

    private static let negativeSquared = makeUpperMap(0x1F170)
    private static let squared = makeUpperMap(0x1F130)
}
