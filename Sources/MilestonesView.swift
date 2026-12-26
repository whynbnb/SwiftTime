import SwiftUI
import Combine

/// Rare, once-in-a-lifetime milestones derived from the birth date.
struct MilestonesView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var now = Date()
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    private struct Entry: Identifiable {
        let milestone: RareMilestone
        let delta: Int
        var id: RareMilestoneKind { milestone.id }
    }

    var body: some View {
        let entries = makeEntries()
        let upcoming = entries.filter { $0.delta >= 0 }
        let reached = entries.filter { $0.delta < 0 }.reversed()
        let next = upcoming.first
        let units = LifeUnitsCalculator.calculate(birthDate: settings.birthDate, now: now)

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                if let next {
                    nextCard(next)
                }

                let laterUpcoming = Array(upcoming.dropFirst())
                if !laterUpcoming.isEmpty {
                    section(title: settings.t(.rareMilestoneUpcoming), entries: laterUpcoming)
                }

                if !reached.isEmpty {
                    section(title: settings.t(.rareMilestoneReached), entries: Array(reached))
                }

                converterSection(units)

                Text(settings.t(.rareMilestoneBasis))
                    .font(.system(size: 11))
                    .foregroundColor(.primary.opacity(0.38))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 4)
            }
            .padding(36)
            .frame(maxWidth: 940, alignment: .leading)
            .frame(maxWidth: .infinity)
        }
        .onAppear { now = Date() }
        .onChange(of: settings.selectedTab) { _, tab in
            if tab == 5 { now = Date() }
        }
        .onReceive(timer) { date in
            if settings.selectedTab == 5 { now = date }
        }
    }

    // MARK: - Data

    private func makeEntries() -> [Entry] {
        let milestones = RareMilestones.all(
            birthDate: settings.birthDate,
            lifespan: settings.expectedLifespan,
            timeZone: .current
        )
        return milestones.map { milestone in
            Entry(
                milestone: milestone,
                delta: RareMilestones.dayDelta(
                    from: now,
                    to: milestone.date,
                    timeZone: .current
                )
            )
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(settings.t(.milestonesTab))
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)

            Text(settings.t(.rareMilestonesSubtitle))
                .font(.system(size: 13))
                .foregroundColor(.primary.opacity(0.55))
        }
    }

    // MARK: - Next milestone

    private func nextCard(_ entry: Entry) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                Text(settings.t(.rareMilestoneNext))
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundColor(.pink)

            Text(title(for: entry.milestone))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 16) {
                Label(formattedDate(entry.milestone), systemImage: "calendar")
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.7))

                Text(statusText(for: entry))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.pink)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.pink.opacity(0.16),
                            Color.purple.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.pink.opacity(0.22), lineWidth: 1)
        )
    }

    // MARK: - Sections

    private func section(title: String, entries: [Entry]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary.opacity(0.65))

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 240), spacing: 12)],
                spacing: 12
            ) {
                ForEach(entries) { entry in
                    card(entry)
                }
            }
        }
    }

    private func card(_ entry: Entry) -> some View {
        let isReached = entry.delta < 0
        return VStack(alignment: .leading, spacing: 6) {
            Text(title(for: entry.milestone))
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.primary)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 8) {
                Text(formattedDate(entry.milestone))
                    .font(.system(size: 11.5))
                    .foregroundColor(.primary.opacity(0.55))

                Spacer(minLength: 4)

                Text(statusText(for: entry))
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundColor(isReached ? .primary.opacity(0.45) : .pink)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.primary.opacity(isReached ? 0.035 : 0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .opacity(isReached ? 0.8 : 1)
    }

    // MARK: - Life in other units

    private func converterSection(_ units: LifeUnits) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(settings.t(.lifeConverterTitle))
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary.opacity(0.65))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3),
                spacing: 12
            ) {
                converterCard(
                    title: settings.t(.lifeUnitFullMoons),
                    value: formatNumber(units.fullMoonsSeen),
                    unit: nil,
                    tint: .pink
                )
                converterCard(
                    title: settings.t(.lifeUnitMarsAge),
                    value: formatDecimal(units.marsYears),
                    unit: settings.t(.lifeUnitMarsUnit),
                    tint: .orange
                )
                converterCard(
                    title: settings.t(.lifeUnitMercuryAge),
                    value: formatDecimal(units.mercuryYears),
                    unit: settings.t(.lifeUnitMercuryUnit),
                    tint: .blue
                )
                converterCard(
                    title: settings.t(.lifeUnitHeartbeats),
                    value: formatNumber(units.heartbeats),
                    unit: settings.t(.lifeUnitBeatsUnit),
                    tint: .red
                )
                converterCard(
                    title: settings.t(.lifeUnitBreaths),
                    value: formatNumber(units.breaths),
                    unit: settings.t(.lifeUnitBreathsUnit),
                    tint: .green
                )
                converterCard(
                    title: settings.t(.lifeUnitSleep),
                    value: formatDecimal(units.sleepYears),
                    unit: settings.t(.lifeUnitSleepUnit),
                    tint: .purple
                )
            }

            Text(settings.t(.lifeConverterBasis))
                .font(.system(size: 11))
                .foregroundColor(.primary.opacity(0.38))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func converterCard(
        title: String,
        value: String,
        unit: String?,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(.primary.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .layoutPriority(1)

                if let unit {
                    Text(unit)
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(.primary.opacity(0.5))
                        .lineLimit(1)
                        .fixedSize()
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 82, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.primary.opacity(0.045))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 1)
        )
    }

    // MARK: - Formatting

    private func title(for milestone: RareMilestone) -> String {
        switch milestone.kind {
        case .day(let number):
            return settings.t(.rareMilestoneDay, formatNumber(number))
        case .minutes(let number):
            return settings.t(.rareMilestoneMinutes, formatNumber(number))
        case .hours(let number):
            return settings.t(.rareMilestoneHours, formatNumber(number))
        case .seconds(let number):
            return settings.t(.rareMilestoneSeconds, formatNumber(number))
        case .months(let number):
            return settings.t(.rareMilestoneMonths, formatNumber(number))
        case .goldenBirthday(let age):
            return settings.t(.rareMilestoneGolden, formatNumber(age))
        case .fullMoon(let number):
            return settings.t(.rareMilestoneFullMoon, formatNumber(number))
        }
    }

    private func statusText(for entry: Entry) -> String {
        if entry.delta == 0 {
            return settings.t(.rareMilestoneToday)
        } else if entry.delta == 1 {
            return settings.t(.rareMilestoneInOneDay)
        } else if entry.delta > 1 {
            return settings.t(.rareMilestoneInDays, entry.delta)
        } else if entry.delta == -1 {
            return settings.t(.rareMilestoneOneDayAgo)
        }
        return settings.t(.rareMilestoneDaysAgo, -entry.delta)
    }

    private func formattedDate(_ milestone: RareMilestone) -> String {
        var style = Date.FormatStyle.dateTime
            .year()
            .month()
            .day()
            .locale(settings.locale)
        if milestone.includesTime {
            style = style.hour().minute().second()
        }
        return milestone.date.formatted(style)
    }

    private func formatNumber(_ value: Int) -> String {
        value.formatted(.number.locale(settings.locale))
    }

    private func formatNumber(_ value: Int64) -> String {
        value.formatted(.number.locale(settings.locale))
    }

    private func formatDecimal(_ value: Double) -> String {
        value.formatted(
            .number
                .precision(.fractionLength(1))
                .locale(settings.locale)
        )
    }
}
