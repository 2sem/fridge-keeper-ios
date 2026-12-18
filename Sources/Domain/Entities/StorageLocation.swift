import Foundation

/// 보관 위치.
public enum StorageLocation: String, CaseIterable, Codable, Identifiable, Sendable {
    case fridge
    case freezer
    case pantry

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .fridge: "냉장"
        case .freezer: "냉동"
        case .pantry: "실온"
        }
    }
}
