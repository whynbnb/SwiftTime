import SwiftUI

/// The Life tab combines the year and week grids behind a segmented switch,
/// since both are views of the same life-progress data.
struct LifeTabView: View {
    @EnvironmentObject private var settings: AppSettings

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $settings.lifeView) {
                Text(settings.t(.lifeInYears)).tag(LifeView.years)
                Text(settings.t(.lifeInWeeks)).tag(LifeView.weeks)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .frame(width: 340)
            .padding(.top, 24)
            .padding(.bottom, 4)
            .accessibilityLabel(settings.t(.life))

            switch settings.lifeView {
            case .years:
                let data = settings.timeData
                ScrollView {
                    LifeYearsGridView(
                        totalYears: settings.expectedLifespan,
                        yearsLived: data.yearsLived
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 40)
                    .padding(.top, 16)
                    .padding(.bottom, 40)
                }
            case .weeks:
                let data = settings.timeData
                LifeWeeksGridView(
                    totalWeeks: data.totalWeeksInLife,
                    weeksLived: data.weeksLived
                )
            }
        }
    }
}
