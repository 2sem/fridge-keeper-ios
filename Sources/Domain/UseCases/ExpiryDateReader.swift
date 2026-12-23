import Foundation

/// 포장지에서 읽은 글자에서 소비기한을 골라요.
/// "소비기한·유통기한·까지·EXP" 옆의 날짜를 먼저 고르고, "제조일" 옆의 날짜는 빼요.
public enum ExpiryDateReader {
    public static func read(lines: [String], now: Date, calendar: Calendar = .current) -> Date? {
        let today = calendar.startOfDay(for: now)
        var best: (score: Int, date: Date)?
        var previousKeyword: Keyword?
        for line in lines.map({ $0.uppercased() }) {
            for candidate in candidates(in: line, today: today, calendar: calendar) {
                let before = String(line[..<candidate.range.lowerBound])
                let after = line[candidate.range.upperBound...].trimmingCharacters(in: .whitespaces)
                var score = 0
                switch lastKeyword(in: before) ?? previousKeyword {
                case .expiry: score += 2
                case .made: score -= 3
                case nil: break
                }
                if after.hasPrefix("까지") { score += 2 }
                if candidate.needsKeyword, score <= 0 { continue }
                guard score >= 0 else { continue }
                if best == nil || (score, candidate.date) > (best!.score, best!.date) {
                    best = (score, candidate.date)
                }
            }
            if let keyword = lastKeyword(in: line) { previousKeyword = keyword }
        }
        return best?.date
    }

    // MARK: - 날짜 찾기

    private struct Candidate {
        let date: Date
        let range: Range<String.Index>
        /// 연도가 없거나 숫자만 이어 붙인 날짜는 소비기한 표시가 옆에 있을 때만 믿어요.
        let needsKeyword: Bool
    }

    private enum Format {
        case yearMonthDay(shortYear: Bool)
        case monthDay
    }

    private static let patterns: [(regex: NSRegularExpression, format: Format, needsKeyword: Bool)] = ([
        (#"(?<!\d)(\d{4})\s*[.\-/년]\s*(\d{1,2})\s*[.\-/월]\s*(\d{1,2})(?!\d)\s*일?"#, .yearMonthDay(shortYear: false), false),
        (#"(?<!\d)(\d{4})(\d{2})(\d{2})(?!\d)"#, .yearMonthDay(shortYear: false), false),
        (#"(?<!\d)(\d{2})\s*[.\-/]\s*(\d{1,2})\s*[.\-/]\s*(\d{1,2})(?!\d)"#, .yearMonthDay(shortYear: true), false),
        (#"(?<!\d)(\d{2})(\d{2})(\d{2})(?!\d)"#, .yearMonthDay(shortYear: true), true),
        (#"(?<!\d)(\d{1,2})\s*[.\-/월]\s*(\d{1,2})(?!\d)\s*일?"#, .monthDay, true),
    ] as [(String, Format, Bool)]).map { (try! NSRegularExpression(pattern: $0.0), $0.1, $0.2) }

    private static func candidates(in line: String, today: Date, calendar: Calendar) -> [Candidate] {
        var taken: [Range<String.Index>] = []
        var found: [Candidate] = []
        let whole = NSRange(line.startIndex..., in: line)
        for pattern in patterns {
            for match in pattern.regex.matches(in: line, range: whole) {
                guard let range = Range(match.range, in: line),
                      !taken.contains(where: { $0.overlaps(range) }) else { continue }
                // 틀린 날짜(13월 등)도 자리를 차지해서, 그 안의 숫자를 다시 날짜로 읽지 않게 해요.
                taken.append(range)
                let numbers = (1..<match.numberOfRanges).compactMap { index -> Int? in
                    Range(match.range(at: index), in: line).flatMap { Int(line[$0]) }
                }
                guard let date = date(numbers, format: pattern.format, today: today, calendar: calendar) else { continue }
                found.append(Candidate(date: date, range: range, needsKeyword: pattern.needsKeyword))
            }
        }
        return found
    }

    private static func date(_ numbers: [Int], format: Format, today: Date, calendar: Calendar) -> Date? {
        let thisYear = calendar.component(.year, from: today)
        switch format {
        case let .yearMonthDay(shortYear):
            guard numbers.count == 3 else { return nil }
            let year = shortYear ? 2000 + numbers[0] : numbers[0]
            return plausible(validDate(year: year, month: numbers[1], day: numbers[2], calendar: calendar), today: today, calendar: calendar)
        case .monthDay:
            // 연도가 없으면 오늘에 가장 가까운 해로 봐요(12월에 본 "1.5까지"는 내년).
            guard numbers.count == 2 else { return nil }
            return [thisYear - 1, thisYear, thisYear + 1]
                .compactMap { validDate(year: $0, month: numbers[0], day: numbers[1], calendar: calendar) }
                .min { abs($0.timeIntervalSince(today)) < abs($1.timeIntervalSince(today)) }
        }
    }

    private static func validDate(year: Int, month: Int, day: Int, calendar: Calendar) -> Date? {
        guard (1...12).contains(month), (1...31).contains(day) else { return nil }
        let components = DateComponents(year: year, month: month, day: day)
        guard let date = calendar.date(from: components),
              calendar.component(.day, from: date) == day else { return nil }
        return date
    }

    /// 1년 전부터 10년 뒤까지만 소비기한으로 봐요. 그 밖은 제품 번호일 가능성이 커요.
    private static func plausible(_ date: Date?, today: Date, calendar: Calendar) -> Date? {
        guard let date,
              let earliest = calendar.date(byAdding: .year, value: -1, to: today),
              let latest = calendar.date(byAdding: .year, value: 10, to: today),
              (earliest...latest).contains(date) else { return nil }
        return date
    }

    // MARK: - 표시 글자

    private enum Keyword {
        case expiry
        case made
    }

    private static let keywords: [(String, Keyword)] = [
        ("소비기한", .expiry), ("유통기한", .expiry), ("품질유지기한", .expiry), ("소비", .expiry), ("유통", .expiry),
        ("까지", .expiry), ("EXP", .expiry), ("BEST BEFORE", .expiry), ("USE BY", .expiry), ("BB", .expiry),
        ("제조", .made), ("생산", .made), ("포장일", .made), ("MFD", .made), ("MFG", .made), ("PROD", .made),
    ]

    private static func lastKeyword(in text: String) -> Keyword? {
        keywords
            .compactMap { word, kind in text.range(of: word, options: .backwards).map { ($0.lowerBound, kind) } }
            .max { $0.0 < $1.0 }?.1
    }
}
