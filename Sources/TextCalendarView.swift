import SwiftUI
import AppKit
import Combine

private enum TextCalendarMode: String, CaseIterable, Identifiable {
    case calendar
    case clock

    var id: String { rawValue }
}

/// A copyable plain-text / Unicode calendar inspired by the Unicode Calendar
/// Generator, extended with extra styles, date details, Markdown export and a
/// live text clock in the same nine styles.
struct TextCalendarView: View {
    @EnvironmentObject private var settings: AppSettings

    @AppStorage("swifttime.textCalendar.mode")
    private var modeRaw = TextCalendarMode.calendar.rawValue

    @State private var now = Date()
    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    @AppStorage("swifttime.textCalendar.year")
    private var year = TextCalendarView.today.year

    @AppStorage("swifttime.textCalendar.month")
    private var month = TextCalendarView.today.month

    @AppStorage("swifttime.textCalendar.day")
    private var day = TextCalendarView.today.day

    @State private var copiedKind: CopyKind?
    @State private var copyResetTask: Task<Void, Never>?

    @AppStorage("swifttime.textCalendar.style")
    private var styleRaw = CalendarTextStyle.doubleBox.rawValue

    @AppStorage("swifttime.textCalendar.showDateInfo")
    private var showDateInfo = false

    @AppStorage("swifttime.textCalendar.multilineDateInfo")
    private var multilineDateInfo = false

    private enum CopyKind {
        case text
        case markdown
    }

    private var style: CalendarTextStyle {
        CalendarTextStyle(rawValue: styleRaw) ?? .doubleBox
    }

    private var mode: TextCalendarMode {
        TextCalendarMode(rawValue: modeRaw) ?? .calendar
    }

    private var modeBinding: Binding<TextCalendarMode> {
        Binding(
            get: { mode },
            set: { modeRaw = $0.rawValue }
        )
    }

    private static var today: (year: Int, month: Int, day: Int) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let components = calendar.dateComponents([.year, .month, .day], from: Date())
        return (
            components.year ?? 2026,
            components.month ?? 1,
            components.day ?? 1
        )
    }

    private var daysInMonth: Int {
        TextCalendarGenerator.daysInMonth(year: year, month: month)
    }

    private var generatedText: String {
        switch mode {
        case .clock:
            return TextClockGenerator.text(date: now, style: style, timeZone: .current)
        case .calendar:
            return generatedCalendarText
        }
    }

    private var generatedCalendarText: String {
        let calendarText = TextCalendarGenerator.text(
            year: year,
            month: month,
            day: day,
            style: style,
            weekStart: settings.weekStart
        )
        guard showDateInfo,
              let info = TextCalendarGenerator.dateInfo(year: year, month: month, day: day)
        else { return calendarText }

        let weekText = settings.t(.calendarInfoWeek, info.isoWeek)
        let dayText = settings.t(.calendarInfoDay, info.dayOfYear, info.daysInYear)
        let remainingText = info.daysRemaining == 1
            ? settings.t(.calendarInfoRemainingOne)
            : settings.t(.calendarInfoRemaining, info.daysRemaining)
        let separator = multilineDateInfo ? "\n" : " · "
        let summary = [weekText, dayText, remainingText].joined(separator: separator)
        return calendarText + "\n\n" + summary
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                controls
                styleSection
                previewCard
                footer
            }
            .padding(36)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            clampDate()
            if mode == .clock { now = Date() }
        }
        .onChange(of: month) { _, _ in clampDay() }
        .onChange(of: year) { _, _ in clampDay() }
        .onChange(of: modeRaw) { _, _ in
            copyResetTask?.cancel()
            copiedKind = nil
            if mode == .clock { now = Date() }
        }
        .onChange(of: settings.selectedTab) { _, tab in
            if tab == 4, mode == .clock { now = Date() }
        }
        .onReceive(clockTimer) { date in
            if mode == .clock, settings.selectedTab == 4 { now = date }
        }
        .onDisappear {
            copyResetTask?.cancel()
            copiedKind = nil
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(settings.t(mode == .clock ? .textClock : .textCalendar))
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text(settings.t(mode == .clock ? .textClockSubtitle : .textCalendarSubtitle))
                    .font(.system(size: 13))
                    .foregroundColor(.primary.opacity(0.55))
            }

            Spacer(minLength: 12)

            Picker("", selection: modeBinding) {
                Text(settings.t(.calendarModeCalendar))
                    .tag(TextCalendarMode.calendar)
                Text(settings.t(.calendarModeClock))
                    .tag(TextCalendarMode.clock)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: 190)
            .accessibilityLabel(settings.t(.textCalendar))
        }
    }

    // MARK: - Controls

    @ViewBuilder
    private var controls: some View {
        if mode == .calendar {
            dateControls
        }
    }

    private var dateControls: some View {
        HStack(spacing: 10) {
            datePicker(label: settings.t(.dayLabel), width: 70) {
                Picker("", selection: $day) {
                    ForEach(1...daysInMonth, id: \.self) { value in
                        Text(verbatim: String(value)).tag(value)
                    }
                }
            }

            datePicker(label: settings.t(.monthLabel), width: 130) {
                Picker("", selection: $month) {
                    ForEach(1...12, id: \.self) { value in
                        Text(localizedMonthName(value)).tag(value)
                    }
                }
            }

            datePicker(label: settings.t(.yearLabel), width: 90) {
                Picker("", selection: $year) {
                    ForEach(1900...2100, id: \.self) { value in
                        Text(verbatim: String(value)).tag(value)
                    }
                }
            }

            Button(action: resetToToday) {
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

            Button {
                showDateInfo.toggle()
            } label: {
                Text(settings.t(.dateInfoToggle))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(showDateInfo ? .primary : .primary.opacity(0.65))
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(
                        Capsule().fill(Color.primary.opacity(showDateInfo ? 0.14 : 0.06))
                    )
                    .overlay(
                        Capsule().strokeBorder(
                            Color.primary.opacity(showDateInfo ? 0.18 : 0),
                            lineWidth: 1
                        )
                    )
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .help(settings.t(.dateInfoToggle))
            .accessibilityLabel(settings.t(.dateInfoToggle))

            Button {
                multilineDateInfo.toggle()
            } label: {
                Text(settings.t(.dateInfoMultiline))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(
                        multilineDateInfo ? .primary : .primary.opacity(0.65)
                    )
                    .lineLimit(1)
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(
                        Capsule().fill(
                            Color.primary.opacity(multilineDateInfo ? 0.14 : 0.06)
                        )
                    )
                    .overlay(
                        Capsule().strokeBorder(
                            Color.primary.opacity(multilineDateInfo ? 0.18 : 0),
                            lineWidth: 1
                        )
                    )
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .fixedSize()
            .disabled(!showDateInfo)
            .opacity(showDateInfo ? 1 : 0.4)
            .help(settings.t(.dateInfoMultiline))
            .accessibilityLabel(settings.t(.dateInfoMultiline))

            Spacer(minLength: 0)
        }
    }

    private func datePicker<Content: View>(
        label: String,
        width: CGFloat,
        @ViewBuilder content: () -> Content
    ) -> some View {
        HStack(spacing: 6) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary.opacity(0.55))
                .lineLimit(1)
                .fixedSize()

            content()
                .labelsHidden()
                .pickerStyle(.menu)
                .frame(width: width)
        }
    }

    private var styleSection: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(settings.t(.styleLabel))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary.opacity(0.55))
                .padding(.trailing, 2)
                .frame(height: 30, alignment: .center)

            ChipFlowLayout(spacing: 8) {
                ForEach(CalendarTextStyle.allCases) { item in
                    styleChip(item)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func styleChip(_ item: CalendarTextStyle) -> some View {
        let isActive = style == item
        return Button {
            styleRaw = item.rawValue
        } label: {
            Text(settings.t(item.titleKey))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isActive ? .primary : .primary.opacity(0.55))
                .padding(.horizontal, 11)
                .frame(height: 30)
                .background(
                    Capsule().fill(Color.primary.opacity(isActive ? 0.12 : 0.05))
                )
                .overlay(
                    Capsule().strokeBorder(
                        Color.primary.opacity(isActive ? 0.18 : 0),
                        lineWidth: 1
                    )
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(settings.t(item.titleKey))
    }

    // MARK: - Preview

    private var previewCard: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.primary.opacity(0.055),
                            Color.primary.opacity(0.02)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.primary.opacity(0.12),
                                    Color.primary.opacity(0.03)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )

            Text(verbatim: generatedText)
                .font(.custom("Menlo", fixedSize: mode == .clock ? 13 : 18))
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .textSelection(.enabled)
                .padding(.horizontal, 36)
                .padding(.vertical, 44)
                .frame(maxWidth: .infinity, minHeight: 410, alignment: .center)

            copyActions
                .padding(18)
        }
        .frame(maxWidth: .infinity, minHeight: 410)
    }

    private var copyActions: some View {
        HStack(spacing: 8) {
            Button(action: copyText) {
                HStack(spacing: 6) {
                    Image(systemName: copiedKind == .text ? "checkmark" : "doc.on.doc")
                    Text(settings.t(copiedKind == .text ? .calendarCopied : .calendarCopy))
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(copiedKind == .text ? .green : .primary.opacity(0.85))
                .padding(.horizontal, 12)
                .frame(height: 30)
                .background(Color.primary.opacity(0.08), in: Capsule())
                .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help(settings.t(.calendarCopy))
            .accessibilityLabel(settings.t(.calendarCopy))

            Button(action: copyMarkdown) {
                Image(systemName: copiedKind == .markdown
                    ? "checkmark"
                    : "chevron.left.forwardslash.chevron.right")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(copiedKind == .markdown ? .green : .primary.opacity(0.85))
                    .frame(width: 32, height: 30)
                    .background(Color.primary.opacity(0.08), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help(settings.t(.copyMarkdown))
            .accessibilityLabel(settings.t(.copyMarkdown))
        }
        .animation(.easeInOut(duration: 0.15), value: copiedKind)
    }

    private var footer: some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                Image(systemName: mode == .clock ? "clock" : "textformat")
                Text(settings.t(mode == .clock ? .textClockHint : .calendarHint))
            }
            if mode == .calendar {
                Text(settings.t(.calendarCredit))
            }
        }
        .font(.system(size: 11))
        .foregroundColor(.primary.opacity(0.35))
        .frame(maxWidth: .infinity)
    }

    // MARK: - Actions

    private func localizedMonthName(_ value: Int) -> String {
        var components = DateComponents()
        components.year = 2000
        components.month = value
        components.day = 1
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        guard let date = calendar.date(from: components) else { return String(value) }
        return date.formatted(.dateTime.month(.wide).locale(settings.locale))
    }

    private func clampDate() {
        year = min(max(year, 1900), 2100)
        month = min(max(month, 1), 12)
        clampDay()
    }

    private func clampDay() {
        let maximum = TextCalendarGenerator.daysInMonth(year: year, month: month)
        day = min(max(day, 1), maximum)
    }

    private func resetToToday() {
        let now = TextCalendarView.today
        year = now.year
        month = now.month
        day = now.day
    }

    private func copyText() {
        copyToPasteboard(generatedText, kind: .text)
    }

    private func copyMarkdown() {
        copyToPasteboard("```\n\(generatedText)\n```", kind: .markdown)
    }

    private func copyToPasteboard(_ string: String, kind: CopyKind) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(string, forType: .string)

        withAnimation(.easeInOut(duration: 0.15)) {
            copiedKind = kind
        }

        copyResetTask?.cancel()
        copyResetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.15)) {
                copiedKind = nil
            }
        }
    }
}

/// Wraps style chips onto multiple rows while preserving their intrinsic
/// widths, so a growing list of styles still fits the window.
private struct ChipFlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let arrangement = arrange(subviews: subviews, maxWidth: maxWidth)
        return CGSize(
            width: maxWidth.isFinite ? maxWidth : arrangement.width,
            height: arrangement.height
        )
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let arrangement = arrange(subviews: subviews, maxWidth: bounds.width)
        for (index, subview) in subviews.enumerated() {
            let origin = arrangement.origins[index]
            subview.place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y),
                anchor: .topLeading,
                proposal: .unspecified
            )
        }
    }

    private func arrange(
        subviews: Subviews,
        maxWidth: CGFloat
    ) -> (origins: [CGPoint], height: CGFloat, width: CGFloat) {
        var origins = [CGPoint](repeating: .zero, count: subviews.count)
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxRowWidth: CGFloat = 0

        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins[index] = CGPoint(x: x, y: y)
            x += size.width + spacing
            maxRowWidth = max(maxRowWidth, x - spacing)
            rowHeight = max(rowHeight, size.height)
        }
        return (origins, y + rowHeight, maxRowWidth)
    }
}
