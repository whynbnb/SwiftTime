import SwiftUI
import AppKit

/// A copyable plain-text / Unicode calendar inspired by the Unicode Calendar
/// Generator. Dates can be adjusted with the day, month and year pickers and
/// the text can be shown in five different Unicode styles.
struct TextCalendarView: View {
    @EnvironmentObject private var settings: AppSettings

    @State private var year: Int = TextCalendarView.today.year
    @State private var month: Int = TextCalendarView.today.month
    @State private var day: Int = TextCalendarView.today.day
    @State private var didCopy = false
    @State private var copyResetTask: Task<Void, Never>?

    @AppStorage("swifttime.textCalendar.style")
    private var styleRaw = CalendarTextStyle.doubleBox.rawValue

    private var style: CalendarTextStyle {
        CalendarTextStyle(rawValue: styleRaw) ?? .doubleBox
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
        TextCalendarGenerator.text(
            year: year,
            month: month,
            day: day,
            style: style,
            weekStart: settings.weekStart
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                controls
                stylePicker
                previewCard
                footer
            }
            .padding(40)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .onChange(of: month) { _, _ in clampDay() }
        .onChange(of: year) { _, _ in clampDay() }
        .onDisappear { copyResetTask?.cancel() }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(settings.t(.textCalendar))
                .font(.system(size: 22, weight: .semibold))
                .foregroundColor(.primary)

            Text(settings.t(.textCalendarSubtitle))
                .font(.system(size: 13))
                .foregroundColor(.primary.opacity(0.55))
        }
    }

    // MARK: - Controls

    private var controls: some View {
        HStack(spacing: 14) {
            datePicker(label: settings.t(.dayLabel), width: 76) {
                Picker("", selection: $day) {
                    ForEach(1...daysInMonth, id: \.self) { value in
                        Text(verbatim: String(value)).tag(value)
                    }
                }
            }

            datePicker(label: settings.t(.monthLabel), width: 138) {
                Picker("", selection: $month) {
                    ForEach(1...12, id: \.self) { value in
                        Text(localizedMonthName(value)).tag(value)
                    }
                }
            }

            datePicker(label: settings.t(.yearLabel), width: 96) {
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
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(Color.primary.opacity(0.08), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .help(settings.t(.goToToday))
            .accessibilityLabel(settings.t(.goToToday))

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

            content()
                .labelsHidden()
                .pickerStyle(.menu)
                .frame(width: width)
        }
    }

    private var stylePicker: some View {
        HStack(spacing: 8) {
            Text(settings.t(.styleLabel))
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.primary.opacity(0.55))
                .padding(.trailing, 2)

            ForEach(CalendarTextStyle.allCases) { item in
                let isActive = style == item
                Button {
                    styleRaw = item.rawValue
                } label: {
                    Text(settings.t(item.titleKey))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isActive ? .primary : .primary.opacity(0.55))
                        .padding(.horizontal, 12)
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

            Spacer(minLength: 0)
        }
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
                .font(.custom("Menlo", fixedSize: 18))
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .textSelection(.enabled)
                .padding(.horizontal, 36)
                .padding(.vertical, 56)
                .frame(maxWidth: .infinity, minHeight: 430, alignment: .center)

            copyButton
                .padding(18)
        }
        .frame(maxWidth: .infinity, minHeight: 430)
    }

    private var copyButton: some View {
        Button(action: copyText) {
            HStack(spacing: 6) {
                Image(systemName: didCopy ? "checkmark" : "doc.on.doc")
                Text(settings.t(didCopy ? .calendarCopied : .calendarCopy))
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(didCopy ? .green : .primary.opacity(0.85))
            .padding(.horizontal, 12)
            .frame(height: 30)
            .background(Color.primary.opacity(0.08), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(settings.t(.calendarCopy))
        .accessibilityLabel(settings.t(.calendarCopy))
        .animation(.easeInOut(duration: 0.15), value: didCopy)
    }

    private var footer: some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                Image(systemName: "textformat")
                Text(settings.t(.calendarHint))
            }
            Text(settings.t(.calendarCredit))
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

    private func clampDay() {
        let maximum = TextCalendarGenerator.daysInMonth(year: year, month: month)
        if day > maximum {
            day = maximum
        }
    }

    private func resetToToday() {
        let now = TextCalendarView.today
        year = now.year
        month = now.month
        day = now.day
    }

    private func copyText() {
        let text = generatedText
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)

        withAnimation(.easeInOut(duration: 0.15)) {
            didCopy = true
        }

        copyResetTask?.cancel()
        copyResetTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.15)) {
                didCopy = false
            }
        }
    }
}
