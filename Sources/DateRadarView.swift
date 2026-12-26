import SwiftUI
import Combine

/// Upcoming calendar curiosities found by deterministic date rules.
struct DateRadarView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var now = Date()
    @State private var doomsdayDate = Date()
    private let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    private let columns = [
        GridItem(.adaptive(minimum: 280), spacing: 14)
    ]

    private struct Entry: Identifiable {
        let event: DatePatternEvent
        let delta: Int
        var id: DatePatternKind { event.id }
    }

    var body: some View {
        let entries = makeEntries()

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(entries) { entry in
                        card(entry)
                    }
                }

                doomsdaySection

                Text(settings.t(.dateRadarBasis))
                    .font(.system(size: 11))
                    .foregroundColor(.primary.opacity(0.38))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(36)
            .frame(maxWidth: 1000, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .onAppear { now = Date() }
        .onChange(of: settings.selectedTab) { _, tab in
            if tab == 7 { now = Date() }
        }
        .onReceive(timer) { date in
            if settings.selectedTab == 7 { now = date }
        }
    }

    // MARK: - Data

    private func makeEntries() -> [Entry] {
        DatePatterns.events(startingFrom: now, timeZone: .current).map { event in
            Entry(
                event: event,
                delta: RareMilestones.dayDelta(
                    from: now,
                    to: event.date,
                    timeZone: .current
                )
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(settings.t(.dateRadarTab))
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)

            Text(settings.t(.dateRadarSubtitle))
                .font(.system(size: 13))
                .foregroundColor(.primary.opacity(0.55))
        }
    }

    // MARK: - Doomsday trainer

    private var doomsdaySection: some View {
        let result = DoomsdayCalculator.weekday(for: doomsdayDate, timeZone: .current)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(settings.t(.doomsdayTitle))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)

                    Text(settings.t(.doomsdaySubtitle))
                        .font(.system(size: 12))
                        .foregroundColor(.primary.opacity(0.55))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 12)

                HStack(spacing: 8) {
                    DatePicker(
                        "",
                        selection: $doomsdayDate,
                        in: doomsdayDateRange,
                        displayedComponents: .date
                    )
                    .labelsHidden()
                    .datePickerStyle(.stepperField)
                    .frame(width: 140)
                    .accessibilityLabel(settings.t(.doomsdayDateLabel))

                    Button {
                        doomsdayDate = Date()
                    } label: {
                        Text(settings.t(.today))
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.primary.opacity(0.9))
                            .lineLimit(1)
                            .padding(.horizontal, 12)
                            .frame(height: 30)
                            .background(Color.primary.opacity(0.08), in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .fixedSize()
                    .help(settings.t(.goToToday))
                    .accessibilityLabel(settings.t(.goToToday))
                }
            }

            if let result {
                doomsdayCard(result)
            }
        }
        .environment(\.locale, settings.locale)
    }

    /// Foundation's Gregorian calendar switches from the Julian calendar in
    /// October 1582; start at 1 January 1583 so the picker and the algorithm
    /// agree on every selectable date.
    private var doomsdayDateRange: ClosedRange<Date> {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let lower = calendar.date(from: DateComponents(year: 1583, month: 1, day: 1))
            ?? .distantPast
        let upper = calendar.date(from: DateComponents(year: 9_999, month: 12, day: 31))
            ?? .distantFuture
        return lower...upper
    }

    private func doomsdayCard(_ result: DoomsdayResult) -> some View {
        let centuryStart = (result.year / 100) * 100
        let centuryEnd = centuryStart + 99
        let yearSum = result.yearOfCentury + result.leapYears
        let signedOffset = result.offset == 0
            ? "0"
            : (result.offset > 0 ? "+\(result.offset)" : "\(result.offset)")

        return VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 14) {
                Text(weekdayName(result.weekday))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.indigo)

                Text(doomsdayDate.formatted(
                    Date.FormatStyle.dateTime
                        .year()
                        .month()
                        .day()
                        .locale(settings.locale)
                ))
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.primary.opacity(0.6))

                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 8) {
                stepRow(
                    1,
                    settings.t(
                        .doomsdayStep1,
                        String(centuryStart),
                        String(centuryEnd),
                        weekdayName(result.centuryAnchor)
                    )
                )
                stepRow(
                    2,
                    settings.t(
                        .doomsdayStep2,
                        result.yearOfCentury,
                        result.leapYears,
                        yearSum,
                        weekdayName(result.doomsdayIndex)
                    )
                )
                stepRow(
                    3,
                    settings.t(
                        .doomsdayStep3,
                        result.month,
                        result.anchorDay,
                        weekdayName(result.doomsdayIndex)
                    )
                )
                stepRow(
                    4,
                    settings.t(
                        .doomsdayStep4,
                        result.month,
                        result.anchorDay,
                        signedOffset,
                        weekdayName(result.weekday)
                    )
                )
            }

            Divider()
                .opacity(0.35)

            VStack(alignment: .leading, spacing: 8) {
                Text(settings.t(.doomsdayAnchors, String(result.year)))
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundColor(.primary.opacity(0.55))

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 52), spacing: 6)],
                    spacing: 6
                ) {
                    ForEach(1...12, id: \.self) { month in
                        let anchor = DoomsdayCalculator.anchorDay(forMonth: month, year: result.year)
                        let isSelected = month == result.month
                        Text("\(month)/\(anchor)")
                            .font(.custom("Menlo", fixedSize: 11.5))
                            .foregroundColor(isSelected ? .primary : .primary.opacity(0.55))
                            .padding(.horizontal, 8)
                            .frame(height: 24)
                            .background(
                                Capsule().fill(
                                    Color.primary.opacity(isSelected ? 0.12 : 0.05)
                                )
                            )
                            .overlay(
                                Capsule().strokeBorder(
                                    Color.indigo.opacity(isSelected ? 0.4 : 0),
                                    lineWidth: 1
                                )
                            )
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.indigo.opacity(0.10),
                            Color.primary.opacity(0.025)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.indigo.opacity(0.16), lineWidth: 1)
        )
    }

    private func stepRow(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(number)")
                .font(.system(size: 10.5, weight: .bold))
                .foregroundColor(.indigo)
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.indigo.opacity(0.14)))

            Text(text)
                .font(.system(size: 12))
                .foregroundColor(.primary.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func weekdayName(_ index: Int) -> String {
        switch ((index % 7) + 7) % 7 {
        case 0: return settings.t(.weekdaySunday)
        case 1: return settings.t(.weekdayMonday)
        case 2: return settings.t(.weekdayTuesday)
        case 3: return settings.t(.weekdayWednesday)
        case 4: return settings.t(.weekdayThursday)
        case 5: return settings.t(.weekdayFriday)
        default: return settings.t(.weekdaySaturday)
        }
    }

    // MARK: - Cards

    private func card(_ entry: Entry) -> some View {
        let kind = entry.event.kind
        let tint = tint(for: kind)

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 7) {
                Image(systemName: icon(for: kind))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(tint)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                Text(title(for: kind))
                    .font(.system(size: 14.5, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)

                Spacer(minLength: 6)

                Text(statusText(for: entry.delta))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(tint)
                    .lineLimit(1)
            }

            Text(note(for: kind))
                .font(.system(size: 11.5))
                .foregroundColor(.primary.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)

            if let square = entry.event.squareDay {
                Text(settings.t(
                    .patternSquareDayDetail,
                    square.dayOfYear,
                    square.daysInYear,
                    square.root
                ))
                .font(.system(size: 11.5, weight: .semibold))
                .foregroundColor(tint)
            }

            Spacer(minLength: 0)

            Divider()
                .opacity(0.35)

            Label(formattedDate(entry.event.date), systemImage: "calendar")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary.opacity(0.85))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            tint.opacity(0.10),
                            Color.primary.opacity(0.025)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(tint.opacity(0.16), lineWidth: 1)
        )
    }

    // MARK: - Presentation

    private func icon(for kind: DatePatternKind) -> String {
        switch kind {
        case .friday13: return "calendar"
        case .palindrome: return "arrow.left.arrow.right"
        case .sameTail: return "equal.circle"
        case .twin: return "square.grid.2x2"
        case .squareDay: return "number"
        case .leapDay: return "snowflake"
        }
    }

    private func tint(for kind: DatePatternKind) -> Color {
        switch kind {
        case .friday13: return .orange
        case .palindrome: return .purple
        case .sameTail: return .pink
        case .twin: return .blue
        case .squareDay: return .green
        case .leapDay: return .cyan
        }
    }

    private func title(for kind: DatePatternKind) -> String {
        switch kind {
        case .friday13: return settings.t(.patternFriday13)
        case .palindrome: return settings.t(.patternPalindrome)
        case .sameTail: return settings.t(.patternSameTail)
        case .twin: return settings.t(.patternTwin)
        case .squareDay: return settings.t(.patternSquareDay)
        case .leapDay: return settings.t(.patternLeapDay)
        }
    }

    private func note(for kind: DatePatternKind) -> String {
        switch kind {
        case .friday13: return settings.t(.patternFriday13Note)
        case .palindrome: return settings.t(.patternPalindromeNote)
        case .sameTail: return settings.t(.patternSameTailNote)
        case .twin: return settings.t(.patternTwinNote)
        case .squareDay: return settings.t(.patternSquareDayNote)
        case .leapDay: return settings.t(.patternLeapDayNote)
        }
    }

    private func statusText(for delta: Int) -> String {
        if delta == 0 {
            return settings.t(.rareMilestoneToday)
        } else if delta == 1 {
            return settings.t(.rareMilestoneInOneDay)
        } else if delta > 1 {
            return settings.t(.rareMilestoneInDays, delta)
        } else if delta == -1 {
            return settings.t(.rareMilestoneOneDayAgo)
        }
        return settings.t(.rareMilestoneDaysAgo, -delta)
    }

    private func formattedDate(_ date: Date) -> String {
        date.formatted(
            Date.FormatStyle.dateTime
                .year()
                .month(.abbreviated)
                .day()
                .weekday(.wide)
                .locale(settings.locale)
        )
    }
}
