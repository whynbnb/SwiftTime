import Foundation
import SwiftUI

// MARK: - Language

enum AppLanguage: String, CaseIterable, Identifiable {
    case system
    case chinese
    case english

    var id: String { rawValue }

    /// The concrete language used for strings and date formatting.
    var resolved: ResolvedLanguage {
        switch self {
        case .chinese:
            return .chinese
        case .english:
            return .english
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "en"
            return preferred.hasPrefix("zh") ? .chinese : .english
        }
    }

    var locale: Locale {
        switch resolved {
        case .chinese:
            return Locale(identifier: "zh-Hans")
        case .english:
            return Locale(identifier: "en")
        }
    }
}

enum ResolvedLanguage {
    case chinese
    case english
}

// MARK: - Theme

enum AppTheme: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

// MARK: - Life grid view

enum LifeView: String, CaseIterable, Identifiable {
    case years
    case weeks

    var id: String { rawValue }
}

// MARK: - Week start

enum WeekStart: String, CaseIterable, Identifiable {
    case sunday
    case monday

    var id: String { rawValue }

    /// `Calendar.Component.weekday` value: Sunday = 1 ... Saturday = 7.
    var firstWeekday: Int {
        switch self {
        case .sunday: return 1
        case .monday: return 2
        }
    }
}

// MARK: - Strings

enum LocalizedKey: String {
    // Tabs
    case overview
    case life
    case lifeInYears
    case lifeInWeeks
    case milestonesTab
    case forebruary
    case textCalendar
    case curiositiesTab
    case dateRadarTab

    // Overview
    case today
    case thisWeek
    case thisMonth
    case thisYear
    case lifeProgress
    case statistics
    case weeksLived
    case weeksRemaining
    case daysLived
    case daysRemaining
    case settingsHelp

    // Shared
    case livedYears
    case remainingYears
    case livedWeeks
    case remainingWeeks

    // Grid subtitles
    case lifeYearsSubtitle
    case lifeWeeksSubtitle

    // Settings
    case settings
    case settingsNote
    case birthDate
    case expectedLifespan
    case yearsValue
    case done
    case language
    case languageSystem
    case theme
    case themeSystem
    case themeLight
    case themeDark

    // Forebruary
    case forebruarySubtitle
    case dragHint
    case previousMonth
    case nextMonth
    case previousYear
    case nextYear
    case goToToday

    // Text calendar
    case textCalendarSubtitle
    case textClock
    case textClockSubtitle
    case calendarModeCalendar
    case calendarModeClock
    case textClockHint
    case dayLabel
    case monthLabel
    case yearLabel
    case styleLabel
    case calendarStyleDoubleBox
    case calendarStyleSingleBox
    case calendarStyleRounded
    case calendarStyleHeavy
    case calendarStyleMinimal
    case calendarStyleASCII
    case calendarStyleTypewriter
    case calendarStyleCircled
    case calendarStyleSansSerif
    case dateInfoToggle
    case dateInfoMultiline
    case calendarInfoWeek
    case calendarInfoDay
    case calendarInfoRemaining
    case calendarInfoRemainingOne
    case calendarCopy
    case calendarCopied
    case copyMarkdown
    case calendarHint
    case calendarCredit

    // Calendar settings
    case weekStart
    case weekStartSunday
    case weekStartMonday

    // Life milestones
    case lifeMilestones
    case lifeMilestonesNote
    case milestoneLegend
    case milestoneThirty
    case milestoneForty
    case milestoneFifty
    case milestoneSixty
    case milestoneSeventy
    case milestoneEighty
    case milestoneHundred

    // Rare life milestones
    case rareMilestonesSubtitle
    case rareMilestoneNext
    case rareMilestoneUpcoming
    case rareMilestoneReached
    case rareMilestoneDay
    case rareMilestoneMinutes
    case rareMilestoneHours
    case rareMilestoneSeconds
    case rareMilestoneMonths
    case rareMilestoneGolden
    case rareMilestoneFullMoon
    case rareMilestoneInOneDay
    case rareMilestoneInDays
    case rareMilestoneToday
    case rareMilestoneOneDayAgo
    case rareMilestoneDaysAgo
    case rareMilestoneBasis
    case lifeConverterTitle
    case lifeUnitFullMoons
    case lifeUnitMarsAge
    case lifeUnitMarsUnit
    case lifeUnitMercuryAge
    case lifeUnitMercuryUnit
    case lifeUnitHeartbeats
    case lifeUnitBreaths
    case lifeUnitBeatsUnit
    case lifeUnitBreathsUnit
    case lifeUnitSleep
    case lifeUnitSleepUnit
    case lifeConverterBasis

    // Curiosities
    case curiositiesSubtitle
    case liveBadge
    case unixTime
    case unixTimeNote
    case julianDay
    case julianDayNote
    case swatchTime
    case swatchTimeNote
    case decimalTime
    case decimalTimeNote
    case mayanLongCount
    case mayanLongCountNote
    case moonPhase
    case moonPhaseIllumination
    case moonPhaseAge
    case nextFullMoon
    case nextNewMoon
    case moonPhaseNew
    case moonPhaseWaxingCrescent
    case moonPhaseFirstQuarter
    case moonPhaseWaxingGibbous
    case moonPhaseFull
    case moonPhaseWaningGibbous
    case moonPhaseLastQuarter
    case moonPhaseWaningCrescent
    case curiositiesBasis

    // Date radar
    case dateRadarSubtitle
    case patternFriday13
    case patternFriday13Note
    case patternPalindrome
    case patternPalindromeNote
    case patternSameTail
    case patternSameTailNote
    case patternTwin
    case patternTwinNote
    case patternSquareDay
    case patternSquareDayNote
    case patternSquareDayDetail
    case patternLeapDay
    case patternLeapDayNote
    case dateRadarBasis
    case doomsdayTitle
    case doomsdaySubtitle
    case doomsdayDateLabel
    case doomsdayStep1
    case doomsdayStep2
    case doomsdayStep3
    case doomsdayStep4
    case doomsdayAnchors
    case weekdaySunday
    case weekdayMonday
    case weekdayTuesday
    case weekdayWednesday
    case weekdayThursday
    case weekdayFriday
    case weekdaySaturday

    // Grid tooltips
    case ageTooltip
    case weekTooltip

    // About
    case aboutApp
    case aboutTagline
    case versionLabel
    case licenseLabel
    case upstreamLabel
    case forebruaryCredit
    case viewOnGitHub
    case close
}

enum L10n {
    static func string(_ key: LocalizedKey, for language: AppLanguage) -> String {
        let table = language.resolved == .chinese ? chinese : english
        return table[key] ?? english[key] ?? key.rawValue
    }

    private static let english: [LocalizedKey: String] = [
        .overview: "Overview",
        .life: "Life",
        .lifeInYears: "Life in Years",
        .lifeInWeeks: "Life in Weeks",
        .milestonesTab: "Milestones",
        .forebruary: "Forebruary",
        .textCalendar: "Text Calendar",
        .curiositiesTab: "Curiosities",
        .dateRadarTab: "Date Radar",

        .today: "Today",
        .thisWeek: "This Week",
        .thisMonth: "This Month",
        .thisYear: "This Year",
        .lifeProgress: "Life (%.1f / %d years)",
        .statistics: "Statistics",
        .weeksLived: "Weeks Lived",
        .weeksRemaining: "Weeks Remaining",
        .daysLived: "Days Lived",
        .daysRemaining: "Days Remaining",
        .settingsHelp: "Settings",

        .livedYears: "Lived: %d years",
        .remainingYears: "Remaining: %d years",
        .livedWeeks: "Lived: %d weeks",
        .remainingWeeks: "Remaining: %d weeks",

        .lifeYearsSubtitle: "Each square represents one year of your life",
        .lifeWeeksSubtitle: "Each square represents one week of your life",

        .settings: "Settings",
        .settingsNote: "Settings are saved on this Mac and applied immediately.",
        .birthDate: "Birth Date",
        .expectedLifespan: "Expected Lifespan",
        .yearsValue: "%d years",
        .done: "Done",
        .language: "Language",
        .languageSystem: "System",
        .theme: "Theme",
        .themeSystem: "System",
        .themeLight: "Light",
        .themeDark: "Dark",
        .weekStart: "Week Starts On",
        .weekStartSunday: "Sunday",
        .weekStartMonday: "Monday",

        .lifeMilestones: "Life Milestones",
        .lifeMilestonesNote: "Show the traditional Chinese age names and their color bands on the life grids.",
        .milestoneLegend: "Traditional age milestones",
        .milestoneThirty: "Standing Firm",
        .milestoneForty: "Beyond Doubt",
        .milestoneFifty: "Knowing Destiny",
        .milestoneSixty: "Receptive Ear",
        .milestoneSeventy: "Rare Longevity",
        .milestoneEighty: "Venerable Age",
        .milestoneHundred: "A Century",

        .rareMilestonesSubtitle: "Landmarks that happen only once in a lifetime",
        .rareMilestoneNext: "Next milestone",
        .rareMilestoneUpcoming: "Upcoming",
        .rareMilestoneReached: "Already reached",
        .rareMilestoneDay: "Day %@",
        .rareMilestoneMinutes: "%@ minutes alive",
        .rareMilestoneHours: "%@ hours alive",
        .rareMilestoneSeconds: "%@ seconds alive",
        .rareMilestoneMonths: "Month %@",
        .rareMilestoneGolden: "Golden birthday · age %@",
        .rareMilestoneFullMoon: "Full moon #%@",
        .rareMilestoneInOneDay: "In 1 day",
        .rareMilestoneInDays: "In %d days",
        .rareMilestoneToday: "Today",
        .rareMilestoneOneDayAgo: "1 day ago",
        .rareMilestoneDaysAgo: "%d days ago",
        .rareMilestoneBasis: "Days and months follow the calendar with your birth day as Day 1; minutes, hours and seconds count exact elapsed time from 00:00 on your birth date.",
        .lifeConverterTitle: "Life in Other Units",
        .lifeUnitFullMoons: "Full moons seen",
        .lifeUnitMarsAge: "Age on Mars",
        .lifeUnitMarsUnit: "Mars years",
        .lifeUnitMercuryAge: "Age on Mercury",
        .lifeUnitMercuryUnit: "Mercury years",
        .lifeUnitHeartbeats: "Heartbeats (est.)",
        .lifeUnitBreaths: "Breaths (est.)",
        .lifeUnitBeatsUnit: "beats",
        .lifeUnitBreathsUnit: "breaths",
        .lifeUnitSleep: "Sleep (est.)",
        .lifeUnitSleepUnit: "years",
        .lifeConverterBasis: "Full moons count true full moons since birth. Mars and Mercury ages use sidereal orbital periods (686.98 and 87.9691 Earth days). Heartbeats (72/min), breaths (16/min) and sleep (8 h/day) are estimates.",

        .curiositiesSubtitle: "The same moment, written in unusual ways",
        .liveBadge: "Live",
        .unixTime: "Unix Time",
        .unixTimeNote: "Seconds since 1970-01-01 00:00 UTC",
        .julianDay: "Julian Day",
        .julianDayNote: "Astronomical day number, noon-based, UTC",
        .swatchTime: "Swatch Internet Time",
        .swatchTimeNote: "Biel Mean Time, UTC+1 · 1000 beats per day",
        .decimalTime: "French Decimal Time",
        .decimalTimeNote: "Local civil time · 10 hours × 100 minutes × 100 seconds",
        .mayanLongCount: "Mayan Long Count",
        .mayanLongCountNote: "GMT correlation 584283 · today's local date",
        .moonPhase: "Moon Phase",
        .moonPhaseIllumination: "%d%% illuminated",
        .moonPhaseAge: "Moon age %@ days",
        .nextFullMoon: "Next full moon",
        .nextNewMoon: "Next new moon",
        .moonPhaseNew: "New Moon",
        .moonPhaseWaxingCrescent: "Waxing Crescent",
        .moonPhaseFirstQuarter: "First Quarter",
        .moonPhaseWaxingGibbous: "Waxing Gibbous",
        .moonPhaseFull: "Full Moon",
        .moonPhaseWaningGibbous: "Waning Gibbous",
        .moonPhaseLastQuarter: "Last Quarter",
        .moonPhaseWaningCrescent: "Waning Crescent",
        .curiositiesBasis: "Computed locally from your system clock in your local time zone; no network or calendar tables are needed.",

        .dateRadarSubtitle: "Upcoming calendar curiosities and pattern dates",
        .patternFriday13: "Friday the 13th",
        .patternFriday13Note: "The 13th of a month falls on a Friday",
        .patternPalindrome: "Palindromic date",
        .patternPalindromeNote: "YYYYMMDD reads the same forwards and backwards",
        .patternSameTail: "Same-tail date",
        .patternSameTailNote: "Last two year digits equal the month and the day (e.g. 2012-12-12)",
        .patternTwin: "Twin month and day",
        .patternTwinNote: "The month number equals the day number",
        .patternSquareDay: "Square day",
        .patternSquareDayNote: "The day of the year is a perfect square",
        .patternSquareDayDetail: "Day %d of %d · %d²",
        .patternLeapDay: "Leap day",
        .patternLeapDayNote: "29 February in a Gregorian leap year",
        .dateRadarBasis: "Calculated from the Gregorian calendar on this Mac; no external data.",
        .doomsdayTitle: "Doomsday Trainer",
        .doomsdaySubtitle: "Work out any date's weekday with Conway's Doomsday algorithm",
        .doomsdayDateLabel: "Date",
        .doomsdayStep1: "Century anchor: %@–%@ → %@",
        .doomsdayStep2: "Year offset: %d + %d = %d, added to the anchor → doomsday is %@",
        .doomsdayStep3: "Month anchor: %d/%d is also %@",
        .doomsdayStep4: "Shift from %d/%d by %@ days → %@",
        .doomsdayAnchors: "Doomsday dates in %@",
        .weekdaySunday: "Sunday",
        .weekdayMonday: "Monday",
        .weekdayTuesday: "Tuesday",
        .weekdayWednesday: "Wednesday",
        .weekdayThursday: "Thursday",
        .weekdayFriday: "Friday",
        .weekdaySaturday: "Saturday",

        .ageTooltip: "Age %d–%d · %@",
        .weekTooltip: "Week %d · %@",

        .aboutApp: "About SwiftTime",
        .aboutTagline: "Life progress and a perpetual calendar, in one place.",
        .versionLabel: "Version",
        .licenseLabel: "License",
        .upstreamLabel: "Upstream",
        .forebruaryCredit: "The Forebruary calendar concept is by Ilya Birman.",
        .viewOnGitHub: "View on GitHub",
        .close: "Close",

        .forebruarySubtitle: "Every month is already here — drag to find it",
        .dragHint: "Drag the window onto a month · Click the months on the card to switch shared positions · Inspired by Ilya Birman's Forebruary",
        .previousMonth: "Previous month",
        .nextMonth: "Next month",
        .previousYear: "Previous year",
        .nextYear: "Next year",
        .goToToday: "Go to today",

        .textCalendarSubtitle: "Plain-text Unicode calendars you can copy anywhere",
        .textClock: "Text Clock",
        .textClockSubtitle: "A live Unicode clock in the same nine styles",
        .calendarModeCalendar: "Calendar",
        .calendarModeClock: "Clock",
        .textClockHint: "Live · updates every second · copy or export as Markdown",
        .dayLabel: "Day",
        .monthLabel: "Month",
        .yearLabel: "Year",
        .styleLabel: "Style",
        .calendarStyleDoubleBox: "Double Box",
        .calendarStyleSingleBox: "Single Box",
        .calendarStyleRounded: "Rounded",
        .calendarStyleHeavy: "Heavy",
        .calendarStyleMinimal: "Minimal",
        .calendarStyleASCII: "ASCII",
        .calendarStyleTypewriter: "Typewriter",
        .calendarStyleCircled: "Circled",
        .calendarStyleSansSerif: "Sans-serif",
        .dateInfoToggle: "Date info",
        .dateInfoMultiline: "Multiline",
        .calendarInfoWeek: "Week %d",
        .calendarInfoDay: "Day %d of %d",
        .calendarInfoRemaining: "%d days to year end",
        .calendarInfoRemainingOne: "1 day to year end",
        .calendarCopy: "Copy",
        .calendarCopied: "Copied",
        .copyMarkdown: "Copy as Markdown code block",
        .calendarHint: "Monospaced plain text · Copy or export as Markdown",
        .calendarCredit: "Inspired by Namecheap's Unicode Calendar Generator",
    ]

    private static let chinese: [LocalizedKey: String] = [
        .overview: "总览",
        .life: "人生",
        .lifeInYears: "人生年表",
        .lifeInWeeks: "人生周表",
        .milestonesTab: "里程碑",
        .forebruary: "万年历",
        .textCalendar: "字符日历",
        .curiositiesTab: "时间异闻",
        .dateRadarTab: "日期彩蛋",

        .today: "今天",
        .thisWeek: "本周",
        .thisMonth: "本月",
        .thisYear: "今年",
        .lifeProgress: "人生（%.1f / %d 年）",
        .statistics: "统计",
        .weeksLived: "已过周数",
        .weeksRemaining: "剩余周数",
        .daysLived: "已过天数",
        .daysRemaining: "剩余天数",
        .settingsHelp: "设置",

        .livedYears: "已过：%d 年",
        .remainingYears: "剩余：%d 年",
        .livedWeeks: "已过：%d 周",
        .remainingWeeks: "剩余：%d 周",

        .lifeYearsSubtitle: "每个方块代表人生中的一年",
        .lifeWeeksSubtitle: "每个方块代表人生中的一周",

        .settings: "设置",
        .settingsNote: "设置会保存在本机，并立即应用到主窗口。",
        .birthDate: "出生日期",
        .expectedLifespan: "预期寿命",
        .yearsValue: "%d 年",
        .done: "完成",
        .language: "语言",
        .languageSystem: "跟随系统",
        .theme: "主题",
        .themeSystem: "跟随系统",
        .themeLight: "浅色",
        .themeDark: "深色",
        .weekStart: "一周开始",
        .weekStartSunday: "周日",
        .weekStartMonday: "周一",

        .lifeMilestones: "人生阶段里程碑",
        .lifeMilestonesNote: "在人生年表和周表中显示中国古代年龄称谓及对应色带。",
        .milestoneLegend: "古代年龄称谓",
        .milestoneThirty: "而立",
        .milestoneForty: "不惑",
        .milestoneFifty: "知天命",
        .milestoneSixty: "耳顺",
        .milestoneSeventy: "古稀",
        .milestoneEighty: "耄耋",
        .milestoneHundred: "期颐",

        .rareMilestonesSubtitle: "一生只发生一次的稀有节点",
        .rareMilestoneNext: "下一个里程碑",
        .rareMilestoneUpcoming: "即将到来",
        .rareMilestoneReached: "已经历",
        .rareMilestoneDay: "人生第 %@ 天",
        .rareMilestoneMinutes: "活满 %@ 分钟",
        .rareMilestoneHours: "活满 %@ 小时",
        .rareMilestoneSeconds: "活满 %@ 秒",
        .rareMilestoneMonths: "第 %@ 个月",
        .rareMilestoneGolden: "黄金生日 · %@ 岁",
        .rareMilestoneFullMoon: "第 %@ 次满月",
        .rareMilestoneInOneDay: "还有 1 天",
        .rareMilestoneInDays: "还有 %d 天",
        .rareMilestoneToday: "就是今天",
        .rareMilestoneOneDayAgo: "已过 1 天",
        .rareMilestoneDaysAgo: "已过 %d 天",
        .rareMilestoneBasis: "天数与月份按日历计算，出生当天算第 1 天；分钟、小时、秒从出生日期零点起按实际流逝时间计算。",
        .lifeConverterTitle: "人生换算机",
        .lifeUnitFullMoons: "看过的满月",
        .lifeUnitMarsAge: "火星年龄",
        .lifeUnitMarsUnit: "火星年",
        .lifeUnitMercuryAge: "水星年龄",
        .lifeUnitMercuryUnit: "水星年",
        .lifeUnitHeartbeats: "心跳（估算）",
        .lifeUnitBreaths: "呼吸（估算）",
        .lifeUnitBeatsUnit: "次",
        .lifeUnitBreathsUnit: "次",
        .lifeUnitSleep: "睡眠（估算）",
        .lifeUnitSleepUnit: "年",
        .lifeConverterBasis: "满月次数按出生以来的真实满月统计；火星与水星年龄按恒星公转周期（686.98 天与 87.9691 天）换算；心跳（72 次/分）、呼吸（16 次/分）与睡眠（每天 8 小时）为估算值。",

        .curiositiesSubtitle: "同一刻时间，在其他计时体系里的样子",
        .liveBadge: "实时",
        .unixTime: "Unix 时间戳",
        .unixTimeNote: "自 1970-01-01 00:00 UTC 起的秒数",
        .julianDay: "儒略日",
        .julianDayNote: "天文学日数，以 UTC 正午为分界",
        .swatchTime: "Swatch 互联网时间",
        .swatchTimeNote: "比尔平均时间 UTC+1 · 每天 1000 拍",
        .decimalTime: "法国十进制时间",
        .decimalTimeNote: "本地民用时间 · 每天 10 小时 × 100 分钟 × 100 秒",
        .mayanLongCount: "玛雅长纪历",
        .mayanLongCountNote: "GMT 相关系数 584283 · 按本地当日日期",
        .moonPhase: "今夜月相",
        .moonPhaseIllumination: "亮面 %d%%",
        .moonPhaseAge: "月龄 %@ 天",
        .nextFullMoon: "下次满月",
        .nextNewMoon: "下次新月",
        .moonPhaseNew: "新月",
        .moonPhaseWaxingCrescent: "蛾眉月",
        .moonPhaseFirstQuarter: "上弦月",
        .moonPhaseWaxingGibbous: "盈凸月",
        .moonPhaseFull: "满月",
        .moonPhaseWaningGibbous: "亏凸月",
        .moonPhaseLastQuarter: "下弦月",
        .moonPhaseWaningCrescent: "残月",
        .curiositiesBasis: "全部由系统时钟在本地计算，并按本地时区显示；不依赖网络或历法数据表。",

        .dateRadarSubtitle: "即将出现的日历彩蛋与规律日期",
        .patternFriday13: "13 号星期五",
        .patternFriday13Note: "某个月的 13 号恰好是星期五",
        .patternPalindrome: "回文日期",
        .patternPalindromeNote: "YYYYMMDD 正读反读完全一样",
        .patternSameTail: "年月日同尾",
        .patternSameTailNote: "年份末两位 = 月 = 日（例如 2012-12-12）",
        .patternTwin: "月日同数",
        .patternTwinNote: "月份数字与日期数字相同",
        .patternSquareDay: "平方日",
        .patternSquareDayNote: "全年第 N 天恰好是 N 的平方数",
        .patternSquareDayDetail: "全年第 %d / %d 天 · %d²",
        .patternLeapDay: "闰日",
        .patternLeapDayNote: "公历闰年的 2 月 29 日",
        .dateRadarBasis: "由本机公历规则推算，不依赖外部数据。",
        .doomsdayTitle: "Doomsday 心算台",
        .doomsdaySubtitle: "用康威 Doomsday 算法心算任意日期的星期",
        .doomsdayDateLabel: "日期",
        .doomsdayStep1: "世纪锚点：%@–%@ → %@",
        .doomsdayStep2: "年份偏移：%d + %d = %d，加到世纪锚点 → 末日日是 %@",
        .doomsdayStep3: "本月锚点：%d 月 %d 日也是 %@",
        .doomsdayStep4: "从 %d 月 %d 日偏移 %@ 天 → %@",
        .doomsdayAnchors: "%@ 年各月锚点日",
        .weekdaySunday: "星期日",
        .weekdayMonday: "星期一",
        .weekdayTuesday: "星期二",
        .weekdayWednesday: "星期三",
        .weekdayThursday: "星期四",
        .weekdayFriday: "星期五",
        .weekdaySaturday: "星期六",

        .ageTooltip: "%d–%d 岁 · %@",
        .weekTooltip: "第 %d 周 · %@",

        .aboutApp: "关于 SwiftTime",
        .aboutTagline: "人生进度与万年历，一处查看。",
        .versionLabel: "版本",
        .licenseLabel: "开源协议",
        .upstreamLabel: "上游仓库",
        .forebruaryCredit: "万年历（Forebruary）概念来自 Ilya Birman。",
        .viewOnGitHub: "在 GitHub 上查看",
        .close: "关闭",

        .forebruarySubtitle: "每个月份都已在这里 —— 拖动去寻找它",
        .dragHint: "拖动窗口对准月份 · 点击卡片上的月份可切换共享位置 · 灵感来自 Ilya Birman 的 Forebruary",
        .previousMonth: "上个月",
        .nextMonth: "下个月",
        .previousYear: "上一年",
        .nextYear: "下一年",
        .goToToday: "回到今天",

        .textCalendarSubtitle: "可复制到任意位置的 Unicode 纯文本日历",
        .textClock: "字符时钟",
        .textClockSubtitle: "用同样九种样式实时跳动的字符时钟",
        .calendarModeCalendar: "日历",
        .calendarModeClock: "时钟",
        .textClockHint: "实时跳动 · 每秒更新 · 可复制或导出 Markdown",
        .dayLabel: "日",
        .monthLabel: "月",
        .yearLabel: "年",
        .styleLabel: "样式",
        .calendarStyleDoubleBox: "双线方框",
        .calendarStyleSingleBox: "单线方框",
        .calendarStyleRounded: "圆角",
        .calendarStyleHeavy: "粗线",
        .calendarStyleMinimal: "简约",
        .calendarStyleASCII: "ASCII 字符",
        .calendarStyleTypewriter: "打字机",
        .calendarStyleCircled: "带圈数字",
        .calendarStyleSansSerif: "无衬线",
        .dateInfoToggle: "日期信息",
        .dateInfoMultiline: "多行",
        .calendarInfoWeek: "第 %d 周",
        .calendarInfoDay: "全年第 %d / %d 天",
        .calendarInfoRemaining: "距年末 %d 天",
        .calendarInfoRemainingOne: "距年末 1 天",
        .calendarCopy: "复制",
        .calendarCopied: "已复制",
        .copyMarkdown: "复制为 Markdown 代码块",
        .calendarHint: "等宽纯文本 · 可复制或导出 Markdown 代码块",
        .calendarCredit: "灵感来自 Namecheap 的 Unicode Calendar Generator",
    ]
}
