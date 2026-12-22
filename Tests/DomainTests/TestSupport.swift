import Foundation

extension Calendar {
    static let seoul: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Seoul")!
        return calendar
    }()
}

/// `2026-12-16 21:30` 같은 서울 시각.
func date(_ raw: String) -> Date {
    let formatter = DateFormatter()
    formatter.calendar = .seoul
    formatter.timeZone = Calendar.seoul.timeZone
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.dateFormat = raw.count > 10 ? "yyyy-MM-dd HH:mm" : "yyyy-MM-dd"
    return formatter.date(from: raw)!
}
