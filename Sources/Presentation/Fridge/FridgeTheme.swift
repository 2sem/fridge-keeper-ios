import Domain
import SwiftUI
import UIKit

/// 냉장고 그림 화면의 색. 어두운 모드에서는 불 꺼진 스테인리스 냉장고처럼 그려요.
enum FridgeTheme {
    static let wall = Color(light: .rgb(0.87, 0.91, 0.93), dark: .rgb(0.09, 0.10, 0.12))
    static let tab = Color(light: .rgb(0.79, 0.83, 0.86), dark: .rgb(0.20, 0.22, 0.25))
    static let shadow = Color(light: .rgb(0.12, 0.22, 0.30), dark: .black)
    /// 문 위 동그란 버튼·수량 딱지 바탕.
    static let chip = Color(light: .white, dark: .rgb(0.27, 0.30, 0.33))
    static let door = [
        Color(light: .rgb(0.97, 0.98, 0.98), dark: .rgb(0.27, 0.30, 0.33)),
        Color(light: .rgb(0.91, 0.94, 0.95), dark: .rgb(0.21, 0.24, 0.27)),
        Color(light: .rgb(0.87, 0.90, 0.92), dark: .rgb(0.17, 0.19, 0.22)),
    ]
    static let handle = [
        Color(light: .rgb(0.72, 0.77, 0.80), dark: .rgb(0.36, 0.40, 0.44)),
        Color(light: .rgb(0.93, 0.95, 0.96), dark: .rgb(0.56, 0.60, 0.64)),
        Color(light: .rgb(0.66, 0.71, 0.75), dark: .rgb(0.30, 0.34, 0.38)),
    ]
    static let storedMagnet = MagnetStyle(
        paper: Color(light: .rgb(0.85, 0.95, 0.92), dark: .rgb(0.12, 0.29, 0.25)),
        pin: Color(red: 0.10, green: 0.64, blue: 0.48),
        ink: Color(light: .rgb(0.05, 0.49, 0.40), dark: .rgb(0.55, 0.90, 0.78))
    )
    static let soonMagnet = MagnetStyle(
        paper: Color(light: .rgb(1.0, 0.92, 0.69), dark: .rgb(0.36, 0.27, 0.06)),
        pin: Color(red: 0.95, green: 0.60, blue: 0.0),
        ink: Color(light: .rgb(0.78, 0.47, 0.0), dark: .rgb(1.0, 0.80, 0.36))
    )
    static let expiredMagnet = MagnetStyle(
        paper: Color(light: .rgb(1.0, 0.84, 0.82), dark: .rgb(0.38, 0.14, 0.13)),
        pin: Color(red: 0.90, green: 0.25, blue: 0.23),
        ink: Color(light: .rgb(0.78, 0.18, 0.15), dark: .rgb(1.0, 0.64, 0.60))
    )
}

extension Color {
    static func rgb(_ red: Double, _ green: Double, _ blue: Double) -> Color {
        Color(red: red, green: green, blue: blue)
    }

    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light) })
    }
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
        let glass = [
            Color(light: .white.opacity(0.95), dark: .rgb(0.42, 0.48, 0.52).opacity(0.9)),
            Color(light: .rgb(0.75, 0.84, 0.89).opacity(0.8), dark: .rgb(0.27, 0.32, 0.36).opacity(0.85)),
        ]
        let crisper = Color(light: .rgb(0.80, 0.91, 0.85).opacity(0.85), dark: .rgb(0.13, 0.25, 0.19))
        switch self {
        case .fridge:
            return CompartmentTheme(
                top: Color(light: .rgb(0.96, 0.98, 0.99), dark: .rgb(0.16, 0.18, 0.21)),
                bottom: Color(light: .rgb(0.91, 0.94, 0.96), dark: .rgb(0.12, 0.14, 0.16)),
                light: Color(light: .rgb(0.75, 0.91, 1.0), dark: .rgb(0.33, 0.52, 0.66)),
                board: glass,
                boardEdge: Color(light: .rgb(0.66, 0.76, 0.82), dark: .rgb(0.47, 0.54, 0.59)),
                crisper: crisper
            )
        case .freezer:
            return CompartmentTheme(
                top: Color(light: .rgb(0.90, 0.95, 1.0), dark: .rgb(0.14, 0.19, 0.25)),
                bottom: Color(light: .rgb(0.80, 0.89, 0.97), dark: .rgb(0.10, 0.14, 0.20)),
                light: Color(light: .rgb(0.85, 0.95, 1.0), dark: .rgb(0.40, 0.60, 0.80)),
                board: glass,
                boardEdge: Color(light: .rgb(0.60, 0.74, 0.86), dark: .rgb(0.44, 0.54, 0.64)),
                crisper: crisper
            )
        case .pantry:
            return CompartmentTheme(
                top: Color(light: .rgb(0.98, 0.95, 0.90), dark: .rgb(0.21, 0.18, 0.14)),
                bottom: Color(light: .rgb(0.94, 0.89, 0.81), dark: .rgb(0.16, 0.13, 0.10)),
                light: Color(light: .rgb(1.0, 0.88, 0.66), dark: .rgb(0.66, 0.52, 0.30)),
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
