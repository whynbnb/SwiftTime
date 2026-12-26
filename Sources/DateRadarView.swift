import SwiftUI
import Combine

/// Upcoming calendar curiosities found by deterministic date rules.
struct DateRadarView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var now = Date()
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
        .onReceive(timer) { now = $0 }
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
        }
        return settings.t(.rareMilestoneInDays, delta)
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
