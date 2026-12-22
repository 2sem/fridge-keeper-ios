import Domain
import SwiftUI

/// 냉장고 그림 화면의 색. 다크 모드에서도 냉장고는 밝게 그려요.
enum FridgeTheme {
    static let wall = Color(red: 0.87, green: 0.91, blue: 0.93)
    static let tab = Color(red: 0.79, green: 0.83, blue: 0.86)
    static let shadow = Color(red: 0.12, green: 0.22, blue: 0.30)
    static let door = [
        Color(red: 0.97, green: 0.98, blue: 0.98),
        Color(red: 0.91, green: 0.94, blue: 0.95),
        Color(red: 0.87, green: 0.90, blue: 0.92),
    ]
    static let handle = [
        Color(red: 0.72, green: 0.77, blue: 0.80),
        Color(red: 0.93, green: 0.95, blue: 0.96),
        Color(red: 0.66, green: 0.71, blue: 0.75),
    ]
    static let storedMagnet = MagnetStyle(
        paper: Color(red: 0.85, green: 0.95, blue: 0.92),
        pin: Color(red: 0.10, green: 0.64, blue: 0.48),
        ink: Color(red: 0.05, green: 0.49, blue: 0.40)
    )
    static let soonMagnet = MagnetStyle(
        paper: Color(red: 1.0, green: 0.92, blue: 0.69),
        pin: Color(red: 0.95, green: 0.60, blue: 0.0),
        ink: Color(red: 0.78, green: 0.47, blue: 0.0)
    )
    static let expiredMagnet = MagnetStyle(
        paper: Color(red: 1.0, green: 0.84, blue: 0.82),
        pin: Color(red: 0.90, green: 0.25, blue: 0.23),
        ink: Color(red: 0.78, green: 0.18, blue: 0.15)
    )
}

struct MagnetStyle: Sendable {
    let paper: Color
    let pin: Color
    let ink: Color
}

struct CompartmentTheme: Sendable {
    let top: Color
    let bottom: Color
    let light: Color
    let board: [Color]
    let boardEdge: Color
    let crisper: Color
}

extension StorageLocation {
    var compartmentTitle: String {
        switch self {
        case .fridge: "냉장실"
        case .freezer: "냉동실"
        case .pantry: "실온"
        }
    }

    var theme: CompartmentTheme {
        let glass = [Color.white.opacity(0.95), Color(red: 0.75, green: 0.84, blue: 0.89).opacity(0.8)]
        let crisper = Color(red: 0.80, green: 0.91, blue: 0.85).opacity(0.85)
        switch self {
        case .fridge:
            return CompartmentTheme(
                top: Color(red: 0.96, green: 0.98, blue: 0.99),
                bottom: Color(red: 0.91, green: 0.94, blue: 0.96),
                light: Color(red: 0.75, green: 0.91, blue: 1.0),
                board: glass,
                boardEdge: Color(red: 0.66, green: 0.76, blue: 0.82),
                crisper: crisper
            )
        case .freezer:
            return CompartmentTheme(
                top: Color(red: 0.90, green: 0.95, blue: 1.0),
                bottom: Color(red: 0.80, green: 0.89, blue: 0.97),
                light: Color(red: 0.85, green: 0.95, blue: 1.0),
                board: glass,
                boardEdge: Color(red: 0.60, green: 0.74, blue: 0.86),
                crisper: crisper
            )
        case .pantry:
            return CompartmentTheme(
                top: Color(red: 0.98, green: 0.95, blue: 0.90),
                bottom: Color(red: 0.94, green: 0.89, blue: 0.81),
                light: Color(red: 1.0, green: 0.88, blue: 0.66),
                board: [Color(red: 0.80, green: 0.63, blue: 0.45), Color(red: 0.66, green: 0.48, blue: 0.32)],
                boardEdge: Color(red: 0.52, green: 0.36, blue: 0.23),
                crisper: crisper
            )
        }
    }
}

extension FridgeShelf.Kind {
    var title: String {
        switch self {
        case .expired: "지났어요"
        case .today: "오늘까지"
        case .soon: "곧 끝나요"
        case .fresh: "여유 있어요"
        case .crisper: "채소칸"
        }
    }

    var color: Color {
        switch self {
        case .expired: ExpiryStatus.expired.color
        case .today: ExpiryStatus.today.color
        case .soon: ExpiryStatus.soon.color
        case .fresh: ExpiryStatus.fresh.color
        case .crisper: Color(red: 0.18, green: 0.55, blue: 0.40)
        }
    }
}
