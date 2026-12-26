import SwiftUI
import Combine

/// Live alternate clocks and the current moon phase, all computed locally.
struct CuriositiesView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var now = Date()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let clockColumns = [
        GridItem(.adaptive(minimum: 250), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header

                LazyVGrid(columns: clockColumns, spacing: 14) {
                    unixCard
                    julianCard
                    swatchCard
                    decimalCard
                    mayanCard
                }

                moonCard(MoonPhase.info(at: now))

                Text(settings.t(.curiositiesBasis))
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
            if tab == 6 { now = Date() }
        }
        .onReceive(timer) { date in
            if settings.selectedTab == 6 { now = date }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(settings.t(.curiositiesTab))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text(settings.t(.curiositiesSubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.55))
            }

            Spacer(minLength: 12)

            HStack(spacing: 6) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                Text(settings.t(.liveBadge))
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(.primary.opacity(0.55))
            }
            .padding(.horizontal, 10)
            .frame(height: 24)
            .background(Color.primary.opacity(0.05), in: Capsule())
        }
    }

    // MARK: - Clocks

    private var unixCard: some View {
        clockCard(
            title: settings.t(.unixTime),
            value: String(CuriousClocks.unixSeconds(at: now)),
            detail: CuriousClocks.unixHex(at: now),
            note: settings.t(.unixTimeNote),
            tint: .cyan
        )
    }

    private var julianCard: some View {
        clockCard(
            title: settings.t(.julianDay),
            value: CuriousClocks.julianDayString(at: now),
            detail: nil,
            note: settings.t(.julianDayNote),
            tint: .blue
        )
    }

    private var swatchCard: some View {
        clockCard(
            title: settings.t(.swatchTime),
            value: CuriousClocks.swatchString(at: now),
            detail: nil,
            note: settings.t(.swatchTimeNote),
            tint: .green
        )
    }

    private var decimalCard: some View {
        clockCard(
            title: settings.t(.decimalTime),
            value: CuriousClocks.decimalTime(at: now).formatted,
            detail: nil,
            note: settings.t(.decimalTimeNote),
            tint: .orange
        )
    }

    private var mayanCard: some View {
        clockCard(
            title: settings.t(.mayanLongCount),
            value: CuriousClocks.mayanLongCount(at: now).formatted,
            detail: nil,
            note: settings.t(.mayanLongCountNote),
            tint: .purple
        )
    }

    private func clockCard(
        title: String,
        value: String,
        detail: String?,
        note: String,
        tint: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Circle()
                    .fill(tint)
                    .frame(width: 7, height: 7)
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(.primary.opacity(0.65))
                Spacer(minLength: 0)
            }

            Text(value)
                .font(.custom("Menlo", fixedSize: 23))
                .fontWeight(.semibold)
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .monospacedDigit()

            Text(detail ?? " ")
                .font(.custom("Menlo", fixedSize: 11.5))
                .foregroundColor(.primary.opacity(0.45))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(note)
                .font(.system(size: 11))
                .foregroundColor(.primary.opacity(0.4))
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 154, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primary.opacity(0.06),
                            Color.primary.opacity(0.025)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }

    // MARK: - Moon

    private func moonCard(_ info: MoonPhaseInfo) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 12, weight: .semibold))
                Text(settings.t(.moonPhase))
                    .font(.system(size: 12, weight: .semibold))
                Spacer(minLength: 0)
            }
            .foregroundColor(.indigo)

            HStack(alignment: .center, spacing: 22) {
                Text(info.kind.glyph)
                    .font(.system(size: 72))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 5) {
                    Text(moonPhaseName(info.kind))
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)

                    Text(settings.t(
                        .moonPhaseIllumination,
                        Int((info.illumination * 100).rounded())
                    ))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.primary.opacity(0.7))

                    Text(settings.t(
                        .moonPhaseAge,
                        info.ageDays.formatted(
                            .number
                                .precision(.fractionLength(1))
                                .locale(settings.locale)
                        )
                    ))
                    .font(.system(size: 12))
                    .foregroundColor(.primary.opacity(0.5))
                }

                Spacer(minLength: 0)
            }

            Divider()
                .opacity(0.4)

            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 28) {
                    moonDate(label: settings.t(.nextFullMoon), symbol: "circle.fill", date: info.nextFullMoon)
                    moonDate(label: settings.t(.nextNewMoon), symbol: "circle", date: info.nextNewMoon)
                    Spacer(minLength: 0)
                }

                VStack(alignment: .leading, spacing: 12) {
                    moonDate(label: settings.t(.nextFullMoon), symbol: "circle.fill", date: info.nextFullMoon)
                    moonDate(label: settings.t(.nextNewMoon), symbol: "circle", date: info.nextNewMoon)
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.indigo.opacity(0.16),
                            Color.purple.opacity(0.07)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.indigo.opacity(0.22), lineWidth: 1)
        )
    }

    private func moonDate(label: String, symbol: String, date: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 9, weight: .semibold))
                Text(label)
                    .font(.system(size: 11.5, weight: .semibold))
            }
            .foregroundColor(.primary.opacity(0.55))

            Text(date.formatted(
                Date.FormatStyle.dateTime
                    .year()
                    .month(.abbreviated)
                    .day()
                    .hour()
                    .minute()
                    .locale(settings.locale)
            ))
            .font(.system(size: 13, weight: .medium))
            .monospacedDigit()
            .foregroundColor(.primary.opacity(0.85))
        }
    }

    private func moonPhaseName(_ kind: MoonPhaseKind) -> String {
        switch kind {
        case .newMoon: return settings.t(.moonPhaseNew)
        case .waxingCrescent: return settings.t(.moonPhaseWaxingCrescent)
        case .firstQuarter: return settings.t(.moonPhaseFirstQuarter)
        case .waxingGibbous: return settings.t(.moonPhaseWaxingGibbous)
        case .fullMoon: return settings.t(.moonPhaseFull)
        case .waningGibbous: return settings.t(.moonPhaseWaningGibbous)
        case .lastQuarter: return settings.t(.moonPhaseLastQuarter)
        case .waningCrescent: return settings.t(.moonPhaseWaningCrescent)
        }
    }
}
