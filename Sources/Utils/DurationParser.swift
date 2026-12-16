import Foundation

enum DurationParser {
    private static let fallbackTitle = "Bloque"
    private static let hoursAndMinutes = try! Regex(Patterns.hoursAndMinutes).ignoresCase()
    private static let clock = try! Regex(Patterns.clock)
    private static let minutesOnly = try! Regex(Patterns.minutesOnly).ignoresCase()

    static func parse(_ input: String) -> ParsedBlock? {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return nil }
        guard let (minutes, range) = duration(in: text) else {
            return ParsedBlock(title: text, minutes: Timing.defaultMinutes)
        }
        let title = text[..<range.lowerBound].trimmingCharacters(in: .whitespaces)
        return ParsedBlock(
            title: title.isEmpty ? fallbackTitle : title,
            minutes: min(max(minutes, 1), Timing.maxMinutes)
        )
    }

    private static func duration(in text: String) -> (Int, Range<String.Index>)? {
        if let match = text.firstMatch(of: hoursAndMinutes) ?? text.firstMatch(of: clock) {
            return (number(match, 1) * 60 + number(match, 2), match.range)
        }
        if let match = text.firstMatch(of: minutesOnly) {
            return (number(match, 1), match.range)
        }
        return nil
    }

    private static func number(_ match: Regex<AnyRegexOutput>.Match, _ index: Int) -> Int {
        guard let value = match.output[index].substring else { return 0 }
        return Int(value) ?? 0
    }
}
