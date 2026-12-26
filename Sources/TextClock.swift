import Foundation

/// Renders the local HH:MM:SS time as a big, copyable monospaced clock in any
/// of the nine Text Calendar styles. Every style uses the same 5×5 pixel font
/// so the digits stay aligned, but each gets its own glyphs and framing.
enum TextClockGenerator {
    private struct FrameSpec {
        let topLeft: String
        let topRight: String
        let bottomLeft: String
        let bottomRight: String
        let horizontal: String
        let side: String
    }

    private struct StyleSpec {
        let lit: String
        let empty: String
        let frame: FrameSpec?
    }

    // 5 rows × 5 columns for digits, 5 rows × 1 column for the colon.
    private static let glyphs: [Character: [String]] = [
        "0": [
            ".###.",
            "#...#",
            "#...#",
            "#...#",
            ".###."
        ],
        "1": [
            "..#..",
            ".##..",
            "..#..",
            "..#..",
            ".###."
        ],
        "2": [
            ".###.",
            "#...#",
            "...#.",
            "..#..",
            "#####"
        ],
        "3": [
            ".###.",
            "#...#",
            "..##.",
            "#...#",
            ".###."
        ],
        "4": [
            "...#.",
            "..##.",
            ".#.#.",
            "#####",
            "...#."
        ],
        "5": [
            "#####",
            "#....",
            "####.",
            "....#",
            "####."
        ],
        "6": [
            ".###.",
            "#....",
            "####.",
            "#...#",
            ".###."
        ],
        "7": [
            "#####",
            "....#",
            "...#.",
            "..#..",
            "..#.."
        ],
        "8": [
            ".###.",
            "#...#",
            ".###.",
            "#...#",
            ".###."
        ],
        "9": [
            ".###.",
            "#...#",
            ".####",
            "....#",
            ".###."
        ],
        ":": [
            ".",
            "#",
            ".",
            "#",
            "."
        ]
    ]

    static func text(
        date: Date = Date(),
        style: CalendarTextStyle,
        timeZone: TimeZone = .current
    ) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let parts = calendar.dateComponents([.hour, .minute, .second], from: date)
        return text(
            hour: parts.hour ?? 0,
            minute: parts.minute ?? 0,
            second: parts.second ?? 0,
            style: style
        )
    }

    static func text(
        hour: Int,
        minute: Int,
        second: Int,
        style: CalendarTextStyle
    ) -> String {
        let normalizedHour = ((hour % 24) + 24) % 24
        let normalizedMinute = ((minute % 60) + 60) % 60
        let normalizedSecond = ((second % 60) + 60) % 60
        let time = String(format: "%02d:%02d:%02d", normalizedHour, normalizedMinute, normalizedSecond)

        let spec = spec(for: style)
        let timeGlyphs: [[String]] = time.map { character in
            if let rows = glyphs[character] { return rows }
            return glyphs["0"]!
        }

        var lines: [String] = []
        for row in 0..<5 {
            let renderedGlyphs: [String] = timeGlyphs.map { rows in
                rows[row].map { pixel in
                    pixel == "#" ? spec.lit : spec.empty
                }.joined()
            }
            lines.append(renderedGlyphs.joined(separator: " "))
        }

        guard let frame = spec.frame else {
            return lines.joined(separator: "\n")
        }

        let lineWidth = lines.first?.count ?? 0
        let innerWidth = lineWidth + 2
        let top = frame.topLeft + String(repeating: frame.horizontal, count: innerWidth) + frame.topRight
        let bottom = frame.bottomLeft + String(repeating: frame.horizontal, count: innerWidth) + frame.bottomRight
        let body = lines.map { frame.side + " " + $0 + " " + frame.side }
        return ([top] + body + [bottom]).joined(separator: "\n")
    }

    private static func spec(for style: CalendarTextStyle) -> StyleSpec {
        switch style {
        case .doubleBox:
            return StyleSpec(
                lit: "▓▓",
                empty: "  ",
                frame: FrameSpec(
                    topLeft: "╔", topRight: "╗",
                    bottomLeft: "╚", bottomRight: "╝",
                    horizontal: "═", side: "║"
                )
            )
        case .singleBox:
            return StyleSpec(
                lit: "▒▒",
                empty: "  ",
                frame: FrameSpec(
                    topLeft: "┌", topRight: "┐",
                    bottomLeft: "└", bottomRight: "┘",
                    horizontal: "─", side: "│"
                )
            )
        case .rounded:
            return StyleSpec(
                lit: "●●",
                empty: "  ",
                frame: FrameSpec(
                    topLeft: "╭", topRight: "╮",
                    bottomLeft: "╰", bottomRight: "╯",
                    horizontal: "─", side: "│"
                )
            )
        case .heavy:
            return StyleSpec(
                lit: "██",
                empty: "  ",
                frame: FrameSpec(
                    topLeft: "┏", topRight: "┓",
                    bottomLeft: "┗", bottomRight: "┛",
                    horizontal: "━", side: "┃"
                )
            )
        case .minimal:
            return StyleSpec(lit: "██", empty: "  ", frame: nil)
        case .ascii:
            return StyleSpec(
                lit: "##",
                empty: "  ",
                frame: FrameSpec(
                    topLeft: "+", topRight: "+",
                    bottomLeft: "+", bottomRight: "+",
                    horizontal: "-", side: "|"
                )
            )
        case .typewriter:
            return StyleSpec(lit: "@@", empty: "  ", frame: nil)
        case .circled:
            return StyleSpec(lit: "○○", empty: "  ", frame: nil)
        case .sansSerif:
            return StyleSpec(lit: "■■", empty: "  ", frame: nil)
        }
    }
}
