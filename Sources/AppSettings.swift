import Foundation
import Combine

/// Shared, persisted settings for the main window, menu bar panel and Settings scene.
@MainActor
final class AppSettings: ObservableObject {
    @Published var birthDate: Date {
        didSet {
            let normalized = Self.normalizedBirthDate(birthDate)
            if normalized != birthDate {
                birthDate = normalized
                return
            }
            defaults.set(birthDate.timeIntervalSince1970, forKey: Keys.birthDate)
        }
    }

    @Published var expectedLifespan: Int {
        didSet {
            let clamped = min(max(expectedLifespan, 1), 120)
            if clamped != expectedLifespan {
                expectedLifespan = clamped
                return
            }
            defaults.set(clamped, forKey: Keys.expectedLifespan)
        }
    }

    @Published var language: AppLanguage {
        didSet {
            defaults.set(language.rawValue, forKey: Keys.language)
        }
    }

    @Published var theme: AppTheme {
        didSet {
            defaults.set(theme.rawValue, forKey: Keys.theme)
        }
    }

    @Published var weekStart: WeekStart {
        didSet {
            defaults.set(weekStart.rawValue, forKey: Keys.weekStart)
        }
    }

    /// Show the traditional Chinese age milestones and their color bands on
    /// the Life in Years / Life in Weeks grids.
    @Published var showLifeMilestones: Bool {
        didSet {
            defaults.set(showLifeMilestones, forKey: Keys.showLifeMilestones)
        }
    }

    /// Sub-view of the Life tab (years or weeks), persisted separately.
    @Published var lifeView: LifeView {
        didSet {
            defaults.set(lifeView.rawValue, forKey: Keys.lifeView)
        }
    }

    /// Last selected main tab, restored on the next launch.
    @Published var selectedTab: Int {
        didSet {
            let resolved = Self.allowedTabs.contains(selectedTab) ? selectedTab : 0
            if resolved != selectedTab {
                selectedTab = resolved
                return
            }
            defaults.set(resolved, forKey: Keys.selectedTab)
        }
    }

    private let defaults: UserDefaults

    /// Tab tags in use. Tag 2 belonged to the former standalone Weeks tab and
    /// is migrated to the combined Life tab in `init`.
    private static let allowedTabs: Set<Int> = [0, 1, 3, 4, 5, 6, 7]

    private enum Keys {
        static let birthDate = "swifttime.birthDate"
        static let expectedLifespan = "swifttime.expectedLifespan"
        static let language = "swifttime.language"
        static let theme = "swifttime.theme"
        static let weekStart = "swifttime.weekStart"
        static let showLifeMilestones = "swifttime.showLifeMilestones"
        static let selectedTab = "swifttime.selectedTab"
        static let lifeView = "swifttime.life.view"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        let now = Date()
        let storedBirthDate: Date
        if let stamp = defaults.object(forKey: Keys.birthDate) as? Double {
            storedBirthDate = Self.normalizedBirthDate(Date(timeIntervalSince1970: stamp), now: now)
        } else {
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = .current
            let fallback = calendar.date(byAdding: .year, value: -30, to: now) ?? now
            storedBirthDate = Self.normalizedBirthDate(fallback, now: now)
        }
        birthDate = storedBirthDate
        defaults.set(storedBirthDate.timeIntervalSince1970, forKey: Keys.birthDate)

        let savedLifespan = defaults.object(forKey: Keys.expectedLifespan) as? Int ?? 100
        expectedLifespan = min(max(savedLifespan, 1), 120)

        language = AppLanguage(rawValue: defaults.string(forKey: Keys.language) ?? "") ?? .system
        theme = AppTheme(rawValue: defaults.string(forKey: Keys.theme) ?? "") ?? .system
        weekStart = WeekStart(rawValue: defaults.string(forKey: Keys.weekStart) ?? "") ?? .sunday
        showLifeMilestones = defaults.object(forKey: Keys.showLifeMilestones) as? Bool ?? true

        let savedTab = defaults.object(forKey: Keys.selectedTab) as? Int ?? 0
        if savedTab == 2 {
            // The old standalone "Life in Weeks" tab now lives inside Life.
            selectedTab = 1
            lifeView = .weeks
            defaults.set(1, forKey: Keys.selectedTab)
            defaults.set(LifeView.weeks.rawValue, forKey: Keys.lifeView)
        } else {
            selectedTab = Self.allowedTabs.contains(savedTab) ? savedTab : 0
            lifeView = LifeView(rawValue: defaults.string(forKey: Keys.lifeView) ?? "") ?? .years
        }
    }

    /// Keeps the birth date at the start of a calendar day and never in the future.
    private static func normalizedBirthDate(_ date: Date, now: Date = Date()) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar.startOfDay(for: min(date, now))
    }

    var timeData: TimeData {
        TimeData(
            birthDate: birthDate,
            expectedLifespan: expectedLifespan,
            weekStart: weekStart,
            now: Date()
        )
    }

    /// Locale matching the selected language, used for dates and numbers.
    var locale: Locale {
        language.locale
    }

    /// Localized string for the key in the currently selected language.
    func t(_ key: LocalizedKey) -> String {
        L10n.string(key, for: language)
    }

    /// Localized, formatted string with positional arguments.
    func t(_ key: LocalizedKey, _ arguments: CVarArg...) -> String {
        let template = L10n.string(key, for: language)
        guard !arguments.isEmpty else { return template }
        return String(format: template, locale: language.locale, arguments: arguments)
    }
}
