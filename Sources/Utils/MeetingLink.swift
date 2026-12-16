import Foundation

enum MeetingLink {
    private static let regex = try! Regex(Patterns.meetingLink).ignoresCase()

    static func find(in texts: [String?]) -> URL? {
        for text in texts.compactMap({ $0 }) {
            if let match = text.firstMatch(of: regex) {
                return URL(string: String(text[match.range]))
            }
        }
        return nil
    }
}
