import Domain
import SwiftUI

extension ExpiryStatus {
    var color: Color {
        switch self {
        case .expired: .red
        case .today: .orange
        case .soon: Color(red: 0.93, green: 0.62, blue: 0.0)
        case .fresh: .green
        }
    }

    var symbol: String {
        switch self {
        case .expired: "exclamationmark.triangle.fill"
        case .today: "alarm.fill"
        case .soon: "hourglass"
        case .fresh: "leaf.fill"
        }
    }
}

extension StorageLocation {
    var symbol: String {
        switch self {
        case .fridge: "refrigerator"
        case .freezer: "snowflake"
        case .pantry: "cabinet"
        }
    }
}

extension Date {
    /// 12월 20일 (일)
    var shortKorean: String {
        formatted(.dateTime.month(.defaultDigits).day().weekday(.abbreviated).locale(Locale(identifier: "ko_KR")))
    }
}

/// D-3 같은 색 배지.
struct DDayBadge: View {
    let daysLeft: Int
    let status: ExpiryStatus

    var body: some View {
        Text(verbatim: Expiry.dDay(daysLeft))
            .font(.subheadline.weight(.bold).monospacedDigit())
            .foregroundStyle(status == .fresh ? status.color : .white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(status == .fresh ? status.color.opacity(0.15) : status.color, in: Capsule())
    }
}
